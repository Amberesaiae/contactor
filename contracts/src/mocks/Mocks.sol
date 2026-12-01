// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {ISwapper} from "../TrimVault.sol";

/// @notice TESTNET ONLY. Open-mint ERC-20 for demos.
contract MockERC20 {
    string public name;
    string public symbol;
    uint8 public immutable decimals;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(string memory n, string memory s, uint8 d) {
        name = n;
        symbol = s;
        decimals = d;
    }

    function mint(address to, uint256 amount) external {
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 a = allowance[from][msg.sender];
        if (a != type(uint256).max) allowance[from][msg.sender] = a - amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
}

/// @notice TESTNET ONLY. Demo price source: emits PriceUpdated for the reactive contract and exposes the price.
contract MockOracle {
    event PriceUpdated(bytes32 indexed asset, uint256 priceE18);

    mapping(bytes32 => uint256) public priceOf;

    function setPrice(bytes32 asset, uint256 priceE18) external {
        priceOf[asset] = priceE18;
        emit PriceUpdated(asset, priceE18);
    }
}

/// @notice TESTNET ONLY. Swaps at the oracle price with unlimited liquidity (mints the output token).
contract MockSwapper is ISwapper {
    MockOracle public immutable oracle;
    mapping(address => bytes32) public assetOf;
    mapping(address => uint8) public decOf;

    constructor(MockOracle o) {
        oracle = o;
    }

    function setToken(address token, bytes32 asset, uint8 dec) external {
        assetOf[token] = asset;
        decOf[token] = dec;
    }

    function swap(address tokenIn, address tokenOut, uint256 amountIn, uint256 minOut) external returns (uint256 out) {
        uint256 pIn = oracle.priceOf(assetOf[tokenIn]);
        uint256 pOut = oracle.priceOf(assetOf[tokenOut]);
        out = (amountIn * pIn * (10 ** decOf[tokenOut])) / ((10 ** decOf[tokenIn]) * pOut); // reverts on pOut == 0
        require(out >= minOut, "MIN_OUT");
        MockERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);
        MockERC20(tokenOut).mint(msg.sender, out);
    }
}
