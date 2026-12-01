// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @title RuleRegistry
/// @notice Origin-chain home of a user's allocation rule. The user signs `setRule` once; the
///         reactive contract mirrors the rule from the emitted event. Nothing here moves funds.
contract RuleRegistry {
    event RuleSet(
        address indexed user,
        bytes32 heavy,
        bytes32 park,
        uint16 maxBps,
        uint16 midBps,
        uint32 cooldown,
        uint16 slippageBps,
        uint64 ruleSeq
    );
    event RuleCleared(address indexed user, uint64 ruleSeq);

    error BadRule();

    mapping(address => uint64) public ruleSeq;

    /// @param heavy asset id that must not exceed `maxBps` of the whole portfolio value
    /// @param park asset id the excess is sold into
    /// @param maxBps trigger: heavy share above this (basis points of total value) fires a trim
    /// @param midBps target: a trim sells down to this share (hysteresis band middle)
    /// @param cooldown seconds between trim attempts
    /// @param slippageBps maximum tolerated slippage on the sale
    function setRule(bytes32 heavy, bytes32 park, uint16 maxBps, uint16 midBps, uint32 cooldown, uint16 slippageBps)
        external
    {
        if (heavy == bytes32(0) || park == bytes32(0) || heavy == park) revert BadRule();
        if (maxBps > 10_000 || midBps == 0 || midBps >= maxBps) revert BadRule();
        if (slippageBps > 1_000) revert BadRule();
        uint64 seq = ++ruleSeq[msg.sender];
        emit RuleSet(msg.sender, heavy, park, maxBps, midBps, cooldown, slippageBps, seq);
    }

    function clearRule() external {
        uint64 seq = ++ruleSeq[msg.sender];
        emit RuleCleared(msg.sender, seq);
    }
}
