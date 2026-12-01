// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {AbstractCallback} from "reactive-lib/base/AbstractCallback.sol";
import {IPayable} from "reactive-lib/interfaces/IPayable.sol";

interface IERC20Min {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function approve(address spender, uint256 amount) external returns (bool);
}

interface ISwapper {
    /// @dev must revert if the output would be below `minOut`.
    function swap(address tokenIn, address tokenOut, uint256 amountIn, uint256 minOut) external returns (uint256 out);
}

/// @title TrimVault
/// @notice Per-chain custody and the only place a trim can execute. Holdings are reported as ABSOLUTE
///         balances (HoldingSet) so the reactive contract never has to guess from Transfer deltas.
///         The callback never reverts on a business rule: it emits Skipped(code) so the loop stays observable.
///         Users can always withdraw, and can pause trimming for themselves.
contract TrimVault is AbstractCallback {
    uint8 public constant SKIP_DUPLICATE = 1;
    uint8 public constant SKIP_PAUSED = 2;
    uint8 public constant SKIP_NO_BALANCE = 3;
    uint8 public constant SKIP_BAD_TOKEN = 4;
    uint8 public constant SKIP_SWAP_FAILED = 5;
    uint8 public constant SKIP_ZERO = 6;

    event HoldingSet(address indexed user, address indexed token, uint256 balance, uint64 seq);
    event Trimmed(address indexed user, uint64 indexed nonce, address tokenIn, uint256 amountIn, uint256 parkOut);
    event Skipped(address indexed user, uint64 indexed nonce, uint8 code);
    event Paused(address indexed user, bool paused);

    error NotOwner();
    error TransferFailed_();

    address public immutable owner;
    ISwapper public immutable swapper;

    mapping(address => mapping(address => uint256)) public balanceOf; // user => token => balance
    mapping(address => mapping(address => uint64)) public seqOf; // user => token => report sequence
    mapping(address => uint64) public lastNonce; // user => highest trim nonce seen
    mapping(address => bool) public paused; // user kill switch for trims
    mapping(address => bool) public parkAllowed; // tokens trims may sell INTO

    constructor(IPayable callbackProxy_, address reactive_, ISwapper swapper_)
        AbstractCallback(callbackProxy_, reactive_)
    {
        owner = msg.sender;
        swapper = swapper_;
    }

    function setParkAllowed(address token, bool ok) external {
        if (msg.sender != owner) revert NotOwner();
        parkAllowed[token] = ok;
    }

    // ---------------------------------------------------------------- user side

    function deposit(address token, uint256 amount) external {
        if (!IERC20Min(token).transferFrom(msg.sender, address(this), amount)) revert TransferFailed_();
        balanceOf[msg.sender][token] += amount;
        _report(msg.sender, token);
    }

    /// @notice Always available, even while paused. Withdrawing is never gated by the automation.
    function withdraw(address token, uint256 amount) external {
        balanceOf[msg.sender][token] -= amount;
        if (!IERC20Min(token).transfer(msg.sender, amount)) revert TransferFailed_();
        _report(msg.sender, token);
    }

    function setPaused(bool p) external {
        paused[msg.sender] = p;
        emit Paused(msg.sender, p);
    }

    // ------------------------------------------------------------ callback side

    /// @dev first argument is injected by the callback proxy with the reactive contract's address.
    function trim(
        address rvm,
        address user,
        address tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 minOut,
        uint64 nonce
    ) external onlyServiceProvider onlyCallbackSender(rvm) {
        if (nonce <= lastNonce[user]) return _skip(user, nonce, SKIP_DUPLICATE);
        lastNonce[user] = nonce;
        if (paused[user]) return _skip(user, nonce, SKIP_PAUSED);
        if (tokenIn == tokenOut || !parkAllowed[tokenOut]) return _skip(user, nonce, SKIP_BAD_TOKEN);
        if (amountIn == 0) return _skip(user, nonce, SKIP_ZERO);
        if (balanceOf[user][tokenIn] < amountIn) return _skip(user, nonce, SKIP_NO_BALANCE);

        balanceOf[user][tokenIn] -= amountIn;
        IERC20Min(tokenIn).approve(address(swapper), amountIn);
        uint256 out;
        try swapper.swap(tokenIn, tokenOut, amountIn, minOut) returns (uint256 o) {
            out = o;
        } catch {
            IERC20Min(tokenIn).approve(address(swapper), 0);
            balanceOf[user][tokenIn] += amountIn;
            return _skip(user, nonce, SKIP_SWAP_FAILED);
        }
        balanceOf[user][tokenOut] += out;
        emit Trimmed(user, nonce, tokenIn, amountIn, out);
        _report(user, tokenIn);
        _report(user, tokenOut);
    }

    /// @notice Pays any callback-proxy debt from the contract's own native balance (fee float only; user funds are ERC-20).
    function coverDebt() external {
        _coverDebt();
    }

    function _skip(address user, uint64 nonce, uint8 code) internal {
        emit Skipped(user, nonce, code);
    }

    function _report(address user, address token) internal {
        uint64 s = ++seqOf[user][token];
        emit HoldingSet(user, token, balanceOf[user][token], s);
    }
}
