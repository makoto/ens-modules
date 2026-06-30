// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

// NOTE: Vendored from ens-contracts-v2's `src/hca/interfaces/IHCAFactoryBasic.sol`. The HCA factory
// subsystem was removed from ens-contracts-v2 in PR #332 ("Remove HCA"); this repo now owns it.

/// @notice Basic interface for Hidden Contract Account ownership lookup.
/// @dev Interface selector: `0x442b172c`
interface IHCAFactoryBasic {
    /// @notice Returns the account owner of the given HCA.
    /// @dev Returns zero when the queried address is not a recorded HCA.
    /// @param hca The HCA to get the account owner of.
    /// @return The account owner of the given HCA.
    function getAccountOwner(address hca) external view returns (address);
}
