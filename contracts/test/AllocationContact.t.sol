// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Test, Vm} from "forge-std/Test.sol";
import {IReactive} from "reactive-lib/interfaces/IReactive.sol";
import {ISystemContract} from "reactive-lib/interfaces/ISystemContract.sol";
import {IPayable} from "reactive-lib/interfaces/IPayable.sol";
import {AllocationContact} from "../src/AllocationContact.sol";
import {RuleRegistry} from "../src/RuleRegistry.sol";
import {TrimVault, ISwapper} from "../src/TrimVault.sol";
import {MockERC20, MockOracle, MockSwapper} from "../src/mocks/Mocks.sol";

/// @dev Stands in for the Reactive system contract at 0x8888..8888 (etched).
contract MockSystem {
    uint256 public subCount;
    uint256 public cbCount;
    uint256 public lastChain;
    address public lastRecipient;
    uint64 public lastGas;
    bytes public lastPayload;
    bool public rejectCallbacks;
    mapping(address => uint256) public debt;

    function subscribe(uint256, address, uint256, uint256, uint256, uint256) external {
        subCount++;
    }

    function unsubscribe(uint256, address, uint256, uint256, uint256, uint256) external {}

    function requestCallbackV_1_0(ISystemContract.CallbackConfiguration_V_1_0 calldata c) external {
        require(!rejectCallbacks, "rejected");
        cbCount++;
        lastChain = c.chainId;
        lastRecipient = c.recipient;
        lastGas = c.gasLimit;
        lastPayload = c.payload;
    }

    function setReject(bool b) external {
        rejectCallbacks = b;
    }

    receive() external payable {}
}

contract AllocationContactTest is Test {
    address internal constant SYS = 0x8888888888888888888888888888888888888888;
    address internal constant PROXY = address(0xCA11);
    uint256 internal constant CHAIN_A = 84532; // Base Sepolia
    uint256 internal constant CHAIN_B = 1301; // Unichain Sepolia
    bytes32 internal constant ETH = keccak256("ETH");
    bytes32 internal constant USD = keccak256("USD");

    AllocationContact internal rc;
    RuleRegistry internal registry;
    MockOracle internal oracle;
    MockSwapper internal swapper;
    TrimVault internal vaultA;
    TrimVault internal vaultB;
    MockERC20 internal ethA;
    MockERC20 internal ethB;
    MockERC20 internal usdA;
    MockERC20 internal usdB;
    address internal alice = address(0xA11CE);

    mapping(address => uint256) internal chainOf; // emitter => chainId (registry + oracle live on chain A)
    uint256 internal nextTx = 1;

    function setUp() public {
        vm.etch(SYS, address(new MockSystem()).code);
        vm.warp(1_000_000);
        rc = new AllocationContact{value: 1 ether}();
        registry = new RuleRegistry();
        oracle = new MockOracle();
        swapper = new MockSwapper(oracle);
        vaultA = new TrimVault(IPayable(payable(PROXY)), address(rc), ISwapper(address(swapper)));
        vaultB = new TrimVault(IPayable(payable(PROXY)), address(rc), ISwapper(address(swapper)));
        ethA = new MockERC20("ETH", "ETH", 18);
        ethB = new MockERC20("ETH", "ETH", 18);
        usdA = new MockERC20("USD", "USD", 6);
        usdB = new MockERC20("USD", "USD", 6);

        swapper.setToken(address(ethA), ETH, 18);
        swapper.setToken(address(ethB), ETH, 18);
        swapper.setToken(address(usdA), USD, 6);
        swapper.setToken(address(usdB), USD, 6);
        vaultA.setParkAllowed(address(usdA), true);
        vaultB.setParkAllowed(address(usdB), true);

        rc.setVault(CHAIN_A, address(vaultA));
        rc.setVault(CHAIN_B, address(vaultB));
        rc.setRegistry(CHAIN_A, address(registry));
        rc.setOracle(CHAIN_A, address(oracle));
        rc.addToken(CHAIN_A, address(ethA), ETH, 18);
        rc.addToken(CHAIN_A, address(usdA), USD, 6);
        rc.addToken(CHAIN_B, address(ethB), ETH, 18);
        rc.addToken(CHAIN_B, address(usdB), USD, 6);

        chainOf[address(vaultA)] = CHAIN_A;
        chainOf[address(vaultB)] = CHAIN_B;
        chainOf[address(registry)] = CHAIN_A;
        chainOf[address(oracle)] = CHAIN_A;

        vm.recordLogs();
        oracle.setPrice(ETH, 2000e18);
        oracle.setPrice(USD, 1e18);
        deliver();

        ethA.mint(alice, 100e18);
        ethB.mint(alice, 100e18);
        usdA.mint(alice, 1_000_000e6);
        usdB.mint(alice, 1_000_000e6);
        vm.startPrank(alice);
        ethA.approve(address(vaultA), type(uint256).max);
        ethB.approve(address(vaultB), type(uint256).max);
        usdA.approve(address(vaultA), type(uint256).max);
        usdB.approve(address(vaultB), type(uint256).max);
        vm.stopPrank();
    }

    // ------------------------------------------------------------------ harness

    function _sys() internal view returns (MockSystem) {
        return MockSystem(payable(SYS));
    }

    /// @dev Converts recorded logs into the LogRecords the network would deliver, and reacts to each.
    function deliver() internal returns (uint256 delivered) {
        Vm.Log[] memory logs = vm.getRecordedLogs();
        uint256 txh = nextTx++;
        for (uint256 i = 0; i < logs.length; i++) {
            uint256 cid = chainOf[logs[i].emitter];
            if (cid == 0) continue;
            _react(_record(logs[i], cid, txh, i));
            delivered++;
        }
    }

    function _record(Vm.Log memory l, uint256 cid, uint256 txh, uint256 idx)
        internal
        pure
        returns (IReactive.LogRecord memory r)
    {
        r.chainId = cid;
        r.contractAddress = l.emitter;
        r.topic0 = uint256(l.topics[0]);
        if (l.topics.length > 1) r.topic1 = uint256(l.topics[1]);
        if (l.topics.length > 2) r.topic2 = uint256(l.topics[2]);
        if (l.topics.length > 3) r.topic3 = uint256(l.topics[3]);
        r.data = l.data;
        r.opCode = l.topics.length;
        r.txHash = txh;
        r.logIndex = idx;
    }

    function _react(IReactive.LogRecord memory r) internal {
        vm.prank(SYS);
        rc.react(r);
    }

    function _dep(TrimVault v, address token, uint256 amt) internal {
        vm.prank(alice);
        v.deposit(token, amt);
        deliver();
    }

    function _setRule() internal {
        vm.prank(alice);
        registry.setRule(ETH, USD, 6000, 5000, 30, 100);
        deliver();
    }

    /// @dev Runs the pending callback exactly as the proxy would: first argument overwritten with the RC address.
    function _runCallback() internal returns (address vault) {
        MockSystem s = _sys();
        vault = s.lastRecipient();
        bytes memory p = s.lastPayload();
        (address first, address user, address tIn, address tOut, uint256 amt, uint256 minOut, uint64 nonce) =
            this.decodeTrim(p);
        assertEq(first, address(0), "payload first arg must be address(0)");
        vm.prank(PROXY);
        TrimVault(payable(vault)).trim(address(rc), user, tIn, tOut, amt, minOut, nonce);
        deliver();
    }

    function decodeTrim(bytes calldata p)
        external
        pure
        returns (address, address, address, address, uint256, uint256, uint64)
    {
        return abi.decode(p[4:], (address, address, address, address, uint256, uint256, uint64));
    }

    /// @dev 30k USD on A, 10 ETH on A (20k), 5 ETH on B (10k) = 50% ETH of 60k.
    function _portfolio() internal {
        _setRule();
        _dep(vaultA, address(usdA), 30_000e6);
        _dep(vaultA, address(ethA), 10e18);
        _dep(vaultB, address(ethB), 5e18);
    }

    // -------------------------------------------------------------------- tests

    function test_subscriptionsAreFiltered() public view {
        // 3 per vault x2 + 2 registry + 1 oracle
        assertEq(_sys().subCount(), 9);
    }

    function test_noTrimWhileWithinLimit() public {
        _portfolio();
        (bool ok, uint256 total, uint256 bps) = rc.previewAllocation(alice);
        assertTrue(ok);
        assertEq(total, 60_000e18);
        assertEq(bps, 5000);
        assertEq(_sys().cbCount(), 0);
    }

    function test_fullLoop_trimsHeaviestChainToBandMiddle() public {
        _portfolio();
        oracle.setPrice(ETH, 3500e18); // ETH 52.5k of 82.5k = 63.6% > 60%
        deliver();

        assertEq(_sys().cbCount(), 1, "one trim requested");
        assertEq(_sys().lastRecipient(), address(vaultA), "heaviest chain (A holds 10 of 15 ETH)");
        assertEq(_sys().lastChain(), CHAIN_A);
        assertGe(_sys().lastGas(), 500_000);

        // target 50%: total 82.5k, heavy must fall to 41.25k, so sell 11.25k USD of ETH
        (,,,, uint256 amt, uint256 minOut,) = this.decodeTrim(_sys().lastPayload());
        assertApproxEqRel(amt, 3.2142857e18, 1e12);
        assertApproxEqRel(minOut, 11_137.5e6, 1e12); // 1% slippage allowed

        _runCallback();

        (, uint256 total, uint256 bps) = rc.previewAllocation(alice);
        assertApproxEqAbs(bps, 5000, 1, "back at the band middle");
        assertApproxEqRel(total, 82_500e18, 1e12);
        assertEq(rc.pendingNonce(alice), 0, "settled by the vault's Trimmed event");
        // tally equals the vault's own balances
        (uint256 balA,) = rc.positionOf(alice, CHAIN_A, address(ethA));
        assertEq(balA, vaultA.balanceOf(alice, address(ethA)));
        (uint256 usdBal,) = rc.positionOf(alice, CHAIN_A, address(usdA));
        assertEq(usdBal, vaultA.balanceOf(alice, address(usdA)));
    }

    function test_oneTrimInFlight_thenCooldownAndTimeout() public {
        _portfolio();
        oracle.setPrice(ETH, 3500e18);
        deliver();
        assertEq(_sys().cbCount(), 1);

        oracle.setPrice(ETH, 4000e18); // still pending, nothing answered yet
        deliver();
        assertEq(_sys().cbCount(), 1, "no second trim while one is in flight");

        vm.warp(block.timestamp + 121);
        oracle.setPrice(ETH, 4100e18);
        deliver();
        assertEq(_sys().cbCount(), 2, "pending expired, retried");
    }

    function test_replayedLogsAreDeduped() public {
        _portfolio();
        vm.recordLogs();
        oracle.setPrice(ETH, 3500e18);
        Vm.Log[] memory logs = vm.getRecordedLogs();
        IReactive.LogRecord memory r = _record(logs[0], CHAIN_A, 999, 0);
        _react(r);
        assertEq(_sys().cbCount(), 1);
        vm.warp(block.timestamp + 500);
        _react(r); // same (chainId, txHash, logIndex)
        assertEq(_sys().cbCount(), 1, "duplicate delivery ignored");
    }

    function test_staleReportIsIgnored() public {
        _portfolio();
        (uint256 balBefore, uint64 seq) = rc.positionOf(alice, CHAIN_A, address(ethA));
        IReactive.LogRecord memory r;
        r.chainId = CHAIN_A;
        r.contractAddress = address(vaultA);
        r.topic0 = uint256(keccak256("HoldingSet(address,address,uint256,uint64)"));
        r.topic1 = uint256(uint160(alice));
        r.topic2 = uint256(uint160(address(ethA)));
        r.data = abi.encode(uint256(1e18), uint256(seq)); // same seq: already applied
        r.opCode = 3;
        r.txHash = 12345;
        _react(r);
        (uint256 balAfter,) = rc.positionOf(alice, CHAIN_A, address(ethA));
        assertEq(balAfter, balBefore, "out-of-order report did not overwrite newer state");
    }

    function test_malformedAndForeignLogsNeverRevert() public {
        IReactive.LogRecord memory r;
        r.chainId = CHAIN_A;
        r.contractAddress = address(0xBAD); // not our vault
        r.topic0 = uint256(keccak256("HoldingSet(address,address,uint256,uint64)"));
        r.opCode = 3;
        r.txHash = 1;
        r.data = hex"01";
        _react(r); // wrong source + short data: must not revert
        r.contractAddress = address(vaultA);
        r.txHash = 2;
        _react(r); // short data: must not revert
        r.txHash = 3;
        r.topic1 = type(uint256).max; // not an address
        r.data = new bytes(64);
        _react(r);
        r.topic0 = 0xdead; // unknown topic
        r.txHash = 4;
        _react(r);
    }

    function test_reactOnlyBySystem() public {
        IReactive.LogRecord memory r;
        vm.expectRevert();
        rc.react(r);
    }

    function test_missingOrStalePriceMeansNoAction() public {
        _portfolio();
        vm.warp(block.timestamp + 2 days); // every price now stale
        vm.prank(alice);
        vaultB.deposit(address(usdB), 1e6);
        deliver();
        assertEq(_sys().cbCount(), 0, "refuses to act on stale prices");
        (bool ok,,) = rc.previewAllocation(alice);
        assertFalse(ok);
    }

    function test_rejectedCallbackIsNotPending() public {
        _portfolio();
        _sys().setReject(true);
        oracle.setPrice(ETH, 3500e18);
        deliver();
        assertEq(rc.pendingNonce(alice), 0);
        assertEq(_sys().cbCount(), 0);
    }

    function test_ruleClearedStopsTrimming() public {
        _portfolio();
        vm.prank(alice);
        registry.clearRule();
        deliver();
        oracle.setPrice(ETH, 3500e18);
        deliver();
        assertEq(_sys().cbCount(), 0);
    }

    // ------------------------------------------------------------------ vault

    function test_vault_authIsBothProxyAndReactiveSender() public {
        vm.expectRevert(); // not the callback proxy
        vaultA.trim(address(rc), alice, address(ethA), address(usdA), 1, 0, 1);
        vm.prank(PROXY);
        vm.expectRevert(); // proxy, but the injected sender is not our reactive contract
        vaultA.trim(address(0xBEEF), alice, address(ethA), address(usdA), 1, 0, 1);
    }

    function test_vault_businessRulesSkipInsteadOfReverting() public {
        _portfolio();
        vm.startPrank(PROXY);
        vm.expectEmit(true, true, false, true, address(vaultA));
        emit TrimVault.Skipped(alice, 1, 3);
        vaultA.trim(address(rc), alice, address(ethA), address(usdA), 999e18, 0, 1);

        vm.expectEmit(true, true, false, true, address(vaultA));
        emit TrimVault.Skipped(alice, 1, 1); // nonce already used
        vaultA.trim(address(rc), alice, address(ethA), address(usdA), 1e18, 0, 1);

        vm.expectEmit(true, true, false, true, address(vaultA));
        emit TrimVault.Skipped(alice, 2, 4);
        vaultA.trim(address(rc), alice, address(ethA), address(ethA), 1e18, 0, 2);
        vm.stopPrank();

        vm.prank(alice);
        vaultA.setPaused(true);
        vm.prank(PROXY);
        vm.expectEmit(true, true, false, true, address(vaultA));
        emit TrimVault.Skipped(alice, 3, 2);
        vaultA.trim(address(rc), alice, address(ethA), address(usdA), 1e18, 0, 3);
    }

    function test_vault_failedSwapRestoresBalance() public {
        _portfolio();
        uint256 before = vaultA.balanceOf(alice, address(ethA));
        vm.prank(PROXY);
        // minOut impossible: the swap reverts inside the swapper, the vault must skip and restore
        vaultA.trim(address(rc), alice, address(ethA), address(usdA), 1e18, type(uint256).max, 1);
        assertEq(vaultA.balanceOf(alice, address(ethA)), before);
        assertEq(ethA.allowance(address(vaultA), address(swapper)), 0);
    }

    function test_vault_withdrawAlwaysWorksEvenWhenPaused() public {
        _portfolio();
        vm.startPrank(alice);
        vaultA.setPaused(true);
        vaultA.withdraw(address(ethA), 10e18);
        vm.stopPrank();
        deliver();
        (uint256 bal,) = rc.positionOf(alice, CHAIN_A, address(ethA));
        assertEq(bal, 0);
    }

    // --------------------------------------------------------------------- fuzz

    /// @dev The mirrored tally must always equal the vaults' own balances, whatever the order of operations.
    function testFuzz_tallyEqualsVaultBalances(uint256[8] memory amts, uint8[8] memory ops) public {
        _setRule();
        for (uint256 i = 0; i < 8; i++) {
            uint256 a = bound(amts[i], 1, 5e18);
            uint8 op = ops[i] % 4;
            vm.startPrank(alice);
            if (op == 0) vaultA.deposit(address(ethA), a);
            else if (op == 1) vaultB.deposit(address(ethB), a);
            else if (op == 2) vaultA.deposit(address(usdA), a / 1e12 + 1);
            else {
                uint256 bal = vaultA.balanceOf(alice, address(ethA));
                if (bal > 0) vaultA.withdraw(address(ethA), a > bal ? bal : a);
            }
            vm.stopPrank();
            deliver();
        }
        (uint256 a1,) = rc.positionOf(alice, CHAIN_A, address(ethA));
        (uint256 b1,) = rc.positionOf(alice, CHAIN_B, address(ethB));
        (uint256 c1,) = rc.positionOf(alice, CHAIN_A, address(usdA));
        assertEq(a1, vaultA.balanceOf(alice, address(ethA)));
        assertEq(b1, vaultB.balanceOf(alice, address(ethB)));
        assertEq(c1, vaultA.balanceOf(alice, address(usdA)));
    }
}
