// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Import-inlined OpenZeppelin Contracts v5.7.0 IAuthority and AuthorityUtils,
// verbatim apart from removed SPDX/pragma/import lines. The lane target at the
// end of the file is not OpenZeppelin code. AuthorityUtils.canCallWithDelay's
// block is the `staticcallBoolUint32` idiom of docs/assembly-idioms.md.

// ---- access/manager/IAuthority.sol (openzeppelin-contracts v5.7.0) ----
// OpenZeppelin Contracts (last updated v5.4.0) (access/manager/IAuthority.sol)


/**
 * @dev Standard interface for permissioning originally defined in Dappsys.
 */
interface IAuthority {
    /**
     * @dev Returns true if the caller can invoke on a target the function identified by a function selector.
     */
    function canCall(address caller, address target, bytes4 selector) external view returns (bool allowed);
}

// ---- access/manager/AuthorityUtils.sol (openzeppelin-contracts v5.7.0) ----
// OpenZeppelin Contracts (last updated v5.3.0) (access/manager/AuthorityUtils.sol)



library AuthorityUtils {
    /**
     * @dev Since `AccessManager` implements an extended IAuthority interface, invoking `canCall` with backwards compatibility
     * for the preexisting `IAuthority` interface requires special care to avoid reverting on insufficient return data.
     * This helper function takes care of invoking `canCall` in a backwards compatible way without reverting.
     */
    function canCallWithDelay(
        address authority,
        address caller,
        address target,
        bytes4 selector
    ) internal view returns (bool immediate, uint32 delay) {
        bytes memory data = abi.encodeCall(IAuthority.canCall, (caller, target, selector));

        assembly ("memory-safe") {
            mstore(0x00, 0x00)
            mstore(0x20, 0x00)

            if staticcall(gas(), authority, add(data, 0x20), mload(data), 0x00, 0x40) {
                immediate := mload(0x00)
                delay := mload(0x20)

                // If delay does not fit in a uint32, return 0 (no delay)
                // equivalent to: if gt(delay, 0xFFFFFFFF) { delay := 0 }
                delay := mul(delay, iszero(shr(32, delay)))
            }
        }
    }
}

// ---- lane target ----

contract GateKeeper {
    error Denied(uint32 delay);

    function query(address authority, address caller, address target, bytes4 selector)
        external
        view
        returns (bool immediate, uint32 delay)
    {
        return AuthorityUtils.canCallWithDelay(authority, caller, target, selector);
    }

    function gate(address authority, address caller, address target, bytes4 selector)
        external
        view
        returns (uint256)
    {
        (bool immediate, uint32 delay) = AuthorityUtils.canCallWithDelay(authority, caller, target, selector);
        if (!immediate) {
            if (delay == 0) revert Denied(delay);
            return uint256(delay) + 1000;
        }
        return immediate ? 1 : 2;
    }
}
