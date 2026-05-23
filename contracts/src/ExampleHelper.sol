// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title ExampleHelper
/// @notice Template for a Weiroll-compatible helper contract.
/// @dev Design principles for Vexity plugin contracts:
///      - All functions should be `view` or `pure` (stateless)
///      - Maximum 5 parameters per function (Weiroll limit)
///      - Deploy once per chain, works with any pool/position/account
///      - Use FixedPointMathLib from solady for safe math
contract ExampleHelper {
    // ── Errors ───────────────────────────────────────────────────────

    error InvalidInput();

    // ══════════════════════════════════════════════════════════════════
    //                       PUBLIC VIEW FUNCTIONS
    // ══════════════════════════════════════════════════════════════════

    /// @notice Example view function — replace with your protocol logic.
    /// @param account The account to query
    /// @param amount The amount parameter
    /// @return result The computed result
    function exampleView(
        address account,
        uint256 amount
    ) external pure returns (uint256 result) {
        if (account == address(0)) revert InvalidInput();
        result = amount * 2; // Replace with actual logic
    }

    /// @notice Example action function — replace with your protocol logic.
    /// @param token Token address to operate on
    /// @param amount Amount to process
    /// @param data Additional calldata
    /// @return success Whether the action succeeded
    function exampleAction(
        address token,
        uint256 amount,
        bytes calldata data
    ) external pure returns (bool success) {
        if (token == address(0) || amount == 0) revert InvalidInput();
        // Suppress unused variable warning in template
        data;
        success = true; // Replace with actual logic
    }
}
