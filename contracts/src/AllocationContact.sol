// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {AbstractReactive} from "reactive-lib/base/AbstractReactive.sol";
import {ISystemContract} from "reactive-lib/interfaces/ISystemContract.sol";

/// @title AllocationContact (reactive contract, Reactive Lasna)
/// @notice Keeps each user's holdings across chains (from absolute HoldingSet reports), values them in USD
///         from oracle events, and when ONE asset exceeds the user's `maxBps` share of the WHOLE portfolio it
///         asks the chain holding the most of that asset to sell down to the band middle (`midBps`).
///         No single chain can see the whole portfolio, which is why this lives on Reactive.
///
///         Design rules taken from the field study (research/05):
///         - never revert in react(): malformed or foreign logs are ignored with an event
///         - dedupe by (chainId, txHash, logIndex); per-(user,chain,token) report sequence rejects stale/out-of-order
///         - one trim in flight per user; cleared by the vault's Trimmed/Skipped, or by timeout
///         - bounded work per reaction (MAX_POS, MAX_USERS, MAX_SCAN)
contract AllocationContact is AbstractReactive {
    // ---------------------------------------------------------------- topics
    uint256 internal constant T_HOLDING = uint256(keccak256("HoldingSet(address,address,uint256,uint64)"));
    uint256 internal constant T_TRIMMED = uint256(keccak256("Trimmed(address,uint64,address,uint256,uint256)"));
    uint256 internal constant T_SKIPPED = uint256(keccak256("Skipped(address,uint64,uint8)"));
    uint256 internal constant T_PRICE = uint256(keccak256("PriceUpdated(bytes32,uint256)"));
    uint256 internal constant T_RULESET =
        uint256(keccak256("RuleSet(address,bytes32,bytes32,uint16,uint16,uint32,uint16,uint64)"));
    uint256 internal constant T_RULECLEARED = uint256(keccak256("RuleCleared(address,uint64)"));

    // ---------------------------------------------------------------- limits
    uint256 public constant MAX_POS = 12;
    uint256 public constant MAX_USERS = 64;
    uint256 public constant MAX_SCAN = 8;
    uint256 public constant PENDING_TIMEOUT = 120;
    uint64 public constant MIN_CALLBACK_GAS = 500_000;

    // ---------------------------------------------------------------- types
    struct Rule {
        bytes32 heavy;
        bytes32 park;
        uint16 maxBps;
        uint16 midBps;
        uint32 cooldown;
        uint16 slippageBps;
        bool active;
    }

    struct TokenInfo {
        bytes32 asset;
        uint8 decimals;
        bool ok;
    }

    struct Pos {
        uint256 chainId;
        address token;
        uint256 balance;
        uint64 seq;
    }

    struct Tally {
        bool ok;
        uint256 total;
        uint256 heavy;
        uint256 bestVal;
        uint256 bestIdx;
    }

    // ---------------------------------------------------------------- state
    address public immutable owner;
    uint64 public callbackGas = 1_000_000;
    uint256 public maxPriceAge = 1 days;

    mapping(uint256 => address) public vaultOf; // chainId => TrimVault
    uint256 public registryChain;
    address public registry;
    uint256 public oracleChain;
    address public oracle;

    mapping(uint256 => mapping(address => TokenInfo)) public tokenInfo;
    mapping(uint256 => mapping(bytes32 => address)) public assetToken; // park route per chain

    mapping(bytes32 => uint256) public price; // asset => USD per whole token, 1e18
    mapping(bytes32 => uint256) public priceTs;

    mapping(address => Rule) public rules;
    mapping(address => uint64) public ruleSeq;
    mapping(address => Pos[]) internal positions;
    mapping(address => mapping(uint256 => mapping(address => uint256))) internal posIdx; // idx+1

    address[] public users;
    mapping(address => bool) public isUser;
    uint256 public cursor;

    mapping(bytes32 => bool) public seen;
    mapping(address => uint64) public nonceCounter;
    mapping(address => uint64) public pendingNonce;
    mapping(address => uint256) public pendingSince;
    mapping(address => uint256) public lastAttempt;

    // ---------------------------------------------------------------- events
    event Malformed(uint256 indexed chainId, uint256 txHash, uint8 code);
    event Checked(address indexed user, uint256 heavyBps, uint256 maxBps);
    event TrimRequested(address indexed user, uint256 chainId, uint64 nonce, uint256 amountIn, uint256 minOut);
    event TrimSettled(address indexed user, uint64 nonce, bool trimmed, uint256 detail);
    event CallbackRejected(address indexed user, uint64 nonce);
    event NoParkRoute(address indexed user, uint256 chainId);
    event PendingExpired(address indexed user, uint64 nonce);

    error NotOwner();
    error BadConfig();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    /// @dev payable: send REACT with the deploy so the contract is funded before the first event arrives.
    constructor() payable {
        owner = msg.sender;
    }

    // ------------------------------------------------------------ configuration

    function setVault(uint256 chainId, address vault) external onlyOwner {
        if (vault == address(0)) revert BadConfig();
        vaultOf[chainId] = vault;
        SYSTEM.subscribe(chainId, vault, T_HOLDING, REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
        SYSTEM.subscribe(chainId, vault, T_TRIMMED, REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
        SYSTEM.subscribe(chainId, vault, T_SKIPPED, REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
    }

    function setRegistry(uint256 chainId, address reg) external onlyOwner {
        if (reg == address(0)) revert BadConfig();
        registryChain = chainId;
        registry = reg;
        SYSTEM.subscribe(chainId, reg, T_RULESET, REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
        SYSTEM.subscribe(chainId, reg, T_RULECLEARED, REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
    }

    function setOracle(uint256 chainId, address o) external onlyOwner {
        if (o == address(0)) revert BadConfig();
        oracleChain = chainId;
        oracle = o;
        SYSTEM.subscribe(chainId, o, T_PRICE, REACTIVE_IGNORE, REACTIVE_IGNORE, REACTIVE_IGNORE);
    }

    function addToken(uint256 chainId, address token, bytes32 asset, uint8 decimals_) external onlyOwner {
        if (token == address(0) || asset == bytes32(0) || decimals_ > 24) revert BadConfig();
        tokenInfo[chainId][token] = TokenInfo(asset, decimals_, true);
        if (assetToken[chainId][asset] == address(0)) assetToken[chainId][asset] = token;
    }

    function setCallbackGas(uint64 gas_) external onlyOwner {
        if (gas_ < MIN_CALLBACK_GAS) revert BadConfig();
        callbackGas = gas_;
    }

    function setMaxPriceAge(uint256 age) external onlyOwner {
        maxPriceAge = age;
    }

    /// @notice Anyone may top up; anyone may settle debt. A plain transfer does NOT clear debt, this does.
    function coverDebt() external {
        _coverDebt();
    }

    function debt() external view returns (uint256) {
        return SYSTEM.debt(address(this));
    }

    // ------------------------------------------------------------------- react

    function react(LogRecord calldata log) external onlySystem {
        bytes32 key = keccak256(abi.encode(log.chainId, log.txHash, log.logIndex));
        if (seen[key]) return;
        seen[key] = true;

        uint256 t0 = log.topic0;
        if (t0 == T_HOLDING) _onHolding(log);
        else if (t0 == T_PRICE) _onPrice(log);
        else if (t0 == T_TRIMMED || t0 == T_SKIPPED) _onResult(log, t0 == T_TRIMMED);
        else if (t0 == T_RULESET) _onRuleSet(log);
        else if (t0 == T_RULECLEARED) _onRuleCleared(log);
    }

    function _onHolding(LogRecord calldata log) internal {
        address v = vaultOf[log.chainId];
        if (v == address(0) || log.contractAddress != v || log.opCode != 3 || log.data.length < 64) {
            emit Malformed(log.chainId, log.txHash, 1);
            return;
        }
        if (log.topic1 > type(uint160).max || log.topic2 > type(uint160).max) {
            emit Malformed(log.chainId, log.txHash, 2);
            return;
        }
        address user = address(uint160(log.topic1));
        address token = address(uint160(log.topic2));
        (uint256 bal, uint256 seq) = abi.decode(log.data, (uint256, uint256));
        if (seq == 0 || seq > type(uint64).max) {
            emit Malformed(log.chainId, log.txHash, 3);
            return;
        }
        if (!tokenInfo[log.chainId][token].ok) return; // untracked token: ignore, not an error

        uint256 idx = posIdx[user][log.chainId][token];
        if (idx == 0) {
            if (positions[user].length >= MAX_POS || !_registerUser(user)) {
                emit Malformed(log.chainId, log.txHash, 4);
                return;
            }
            positions[user].push(Pos(log.chainId, token, bal, uint64(seq)));
            posIdx[user][log.chainId][token] = positions[user].length;
        } else {
            Pos storage p = positions[user][idx - 1];
            if (seq <= p.seq) return; // stale or out of order
            p.balance = bal;
            p.seq = uint64(seq);
        }
        _evaluate(user, true);
    }

    function _onPrice(LogRecord calldata log) internal {
        if (oracle == address(0) || log.chainId != oracleChain || log.contractAddress != oracle || log.opCode != 2
            || log.data.length < 32) {
            emit Malformed(log.chainId, log.txHash, 5);
            return;
        }
        uint256 p = abi.decode(log.data, (uint256));
        if (p == 0) {
            emit Malformed(log.chainId, log.txHash, 6);
            return;
        }
        bytes32 asset = bytes32(log.topic1);
        price[asset] = p;
        priceTs[asset] = block.timestamp;

        // A price move can push any user over their line: re-check a bounded, rotating slice of users.
        uint256 n = users.length;
        uint256 scan = n < MAX_SCAN ? n : MAX_SCAN;
        for (uint256 i = 0; i < scan; i++) {
            _evaluate(users[(cursor + i) % n], false);
        }
        if (n > 0) cursor = (cursor + scan) % n;
    }

    function _onResult(LogRecord calldata log, bool trimmed) internal {
        address v = vaultOf[log.chainId];
        if (v == address(0) || log.contractAddress != v || log.opCode != 3 || log.data.length < 32
            || log.topic1 > type(uint160).max || log.topic2 > type(uint64).max) {
            emit Malformed(log.chainId, log.txHash, 7);
            return;
        }
        address user = address(uint160(log.topic1));
        uint64 nonce = uint64(log.topic2);
        if (pendingNonce[user] == nonce && nonce != 0) {
            pendingNonce[user] = 0;
            emit TrimSettled(user, nonce, trimmed, trimmed ? 0 : uint256(bytes32(log.data[0:32])));
        }
    }

    function _onRuleSet(LogRecord calldata log) internal {
        if (registry == address(0) || log.chainId != registryChain || log.contractAddress != registry
            || log.opCode != 2 || log.data.length < 224 || log.topic1 > type(uint160).max) {
            emit Malformed(log.chainId, log.txHash, 8);
            return;
        }
        address user = address(uint160(log.topic1));
        (bytes32 heavy, bytes32 park, uint256 maxBps, uint256 midBps, uint256 cooldown, uint256 slip, uint256 seq) =
            abi.decode(log.data, (bytes32, bytes32, uint256, uint256, uint256, uint256, uint256));
        if (seq <= ruleSeq[user] || seq > type(uint64).max) return; // stale
        if (heavy == 0 || park == 0 || heavy == park || maxBps > 10_000 || midBps == 0 || midBps >= maxBps
            || cooldown > type(uint32).max || slip > 1_000) {
            emit Malformed(log.chainId, log.txHash, 9);
            return;
        }
        if (!_registerUser(user)) {
            emit Malformed(log.chainId, log.txHash, 4);
            return;
        }
        ruleSeq[user] = uint64(seq);
        rules[user] = Rule(heavy, park, uint16(maxBps), uint16(midBps), uint32(cooldown), uint16(slip), true);
        _evaluate(user, true);
    }

    function _onRuleCleared(LogRecord calldata log) internal {
        if (registry == address(0) || log.chainId != registryChain || log.contractAddress != registry
            || log.opCode != 2 || log.data.length < 32 || log.topic1 > type(uint160).max) {
            emit Malformed(log.chainId, log.txHash, 8);
            return;
        }
        address user = address(uint160(log.topic1));
        uint256 seq = abi.decode(log.data, (uint256));
        if (seq <= ruleSeq[user] || seq > type(uint64).max) return;
        ruleSeq[user] = uint64(seq);
        rules[user].active = false;
    }

    // -------------------------------------------------------------- evaluation

    function _evaluate(address user, bool announce) internal {
        Rule storage r = rules[user];
        if (!r.active) return;

        uint64 pn = pendingNonce[user];
        if (pn != 0) {
            if (block.timestamp < pendingSince[user] + PENDING_TIMEOUT) return;
            pendingNonce[user] = 0;
            emit PendingExpired(user, pn);
        }
        if (block.timestamp < lastAttempt[user] + r.cooldown) return;

        Tally memory t = _tally(user, r.heavy);
        if (!t.ok || t.total == 0) return; // refuse to act on missing/stale prices
        uint256 share = (t.heavy * 10_000) / t.total;
        if (announce) emit Checked(user, share, r.maxBps);
        if (share <= r.maxBps) return;

        // sell down to the band middle: (heavy - sell) / total == mid
        uint256 sellVal = t.heavy - (t.total * r.midBps) / 10_000;
        if (sellVal > t.bestVal) sellVal = t.bestVal; // trim only on the chain holding most of the heavy asset
        _requestTrim(user, r, positions[user][t.bestIdx], sellVal);
    }

    function _tally(address user, bytes32 heavyAsset) internal view returns (Tally memory t) {
        Pos[] storage ps = positions[user];
        t.ok = true;
        for (uint256 i = 0; i < ps.length; i++) {
            TokenInfo memory ti = tokenInfo[ps[i].chainId][ps[i].token];
            uint256 px = _fresh(ti.asset);
            if (px == 0) return Tally(false, 0, 0, 0, 0);
            uint256 val = (ps[i].balance * px) / (10 ** ti.decimals);
            t.total += val;
            if (ti.asset == heavyAsset) {
                t.heavy += val;
                if (val > t.bestVal) {
                    t.bestVal = val;
                    t.bestIdx = i;
                }
            }
        }
    }

    function _requestTrim(address user, Rule storage r, Pos storage p, uint256 sellVal) internal {
        uint256 heavyPx = _fresh(r.heavy);
        uint256 parkPx = _fresh(r.park);
        address parkTok = assetToken[p.chainId][r.park];
        if (heavyPx == 0 || parkPx == 0 || parkTok == address(0)) {
            emit NoParkRoute(user, p.chainId);
            return;
        }
        uint256 amountIn = (sellVal * (10 ** tokenInfo[p.chainId][p.token].decimals)) / heavyPx;
        if (amountIn > p.balance) amountIn = p.balance;
        if (amountIn == 0) return;
        uint256 minOut = (((sellVal * (10_000 - r.slippageBps)) / 10_000) * (10 ** tokenInfo[p.chainId][parkTok].decimals))
            / parkPx;

        uint64 nonce = ++nonceCounter[user];
        lastAttempt[user] = block.timestamp;
        // first argument is overwritten with this contract's address by the network
        bytes memory payload = abi.encodeWithSignature(
            "trim(address,address,address,address,uint256,uint256,uint64)",
            address(0),
            user,
            p.token,
            parkTok,
            amountIn,
            minOut,
            nonce
        );
        try SYSTEM.requestCallbackV_1_0(
            ISystemContract.CallbackConfiguration_V_1_0({
                chainId: p.chainId, recipient: vaultOf[p.chainId], gasLimit: callbackGas, payload: payload
            })
        ) {
            pendingNonce[user] = nonce;
            pendingSince[user] = block.timestamp;
            emit TrimRequested(user, p.chainId, nonce, amountIn, minOut);
        } catch {
            emit CallbackRejected(user, nonce);
        }
    }

    function _fresh(bytes32 asset) internal view returns (uint256) {
        uint256 p = price[asset];
        if (p == 0 || block.timestamp > priceTs[asset] + maxPriceAge) return 0;
        return p;
    }

    function _registerUser(address user) internal returns (bool) {
        if (!isUser[user]) {
            if (users.length >= MAX_USERS) return false;
            users.push(user);
            isUser[user] = true;
        }
        return true;
    }

    // ------------------------------------------------------------------- views

    /// @notice What would my switchboard do? Value and heavy share right now, from the mirrored state.
    function previewAllocation(address user) external view returns (bool ok, uint256 totalUsd, uint256 heavyBps) {
        Rule storage r = rules[user];
        Tally memory t = _tally(user, r.heavy);
        ok = t.ok && r.active;
        totalUsd = t.total;
        heavyBps = t.total == 0 ? 0 : (t.heavy * 10_000) / t.total;
    }

    function positionOf(address user, uint256 chainId, address token) external view returns (uint256 bal, uint64 seq) {
        uint256 idx = posIdx[user][chainId][token];
        if (idx == 0) return (0, 0);
        Pos storage p = positions[user][idx - 1];
        return (p.balance, p.seq);
    }

    function usersLength() external view returns (uint256) {
        return users.length;
    }
}
