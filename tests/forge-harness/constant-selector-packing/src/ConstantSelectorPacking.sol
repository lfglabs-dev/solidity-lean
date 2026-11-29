// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// `.selector` of a function member, event or error inside a CONSTANT
/// initializer is a compile-time constant (`I.f.selector`, `this.f.selector`,
/// `E.selector`), alone or under conversions, shifts and bitwise operators,
/// including several selectors packed into one `bytes16` / `bytes32` table.
interface IVault {
    function deposit(uint256 amount) external;
    function withdraw(uint256 amount) external;
    function sweep() external;
}

contract SelectorTableTarget {
    event Moved(address indexed from, uint256 amount);
    error Denied(address who);

    bytes4 internal constant DEPOSIT = IVault.deposit.selector;
    bytes8 internal constant PAIR =
        bytes8(uint64(uint32(IVault.deposit.selector)) << 32 | uint64(uint32(IVault.withdraw.selector)));
    bytes16 internal constant TABLE =
        bytes16(IVault.deposit.selector) | (bytes16(IVault.withdraw.selector) >> 32) |
        (bytes16(IVault.sweep.selector) >> 64) | (bytes16(this.lookup.selector) >> 96);
    bytes32 internal constant MIXED =
        bytes32(IVault.sweep.selector) | bytes32(uint256(uint32(Denied.selector)));
    bytes32 internal constant TOPIC = Moved.selector;
    uint256 internal constant SHIFTED = uint256(uint32(IVault.withdraw.selector)) << 8;

    function lookup(uint256 i) external pure returns (bytes4) {
        if (i > 3) return bytes4(0);
        return bytes4(uint32(uint128(TABLE) >> (96 - 32 * i)));
    }

    function pair() external pure returns (bytes8, bytes4, bytes4) {
        return (PAIR, bytes4(PAIR), bytes4(uint32(uint64(PAIR))));
    }

    function isKnown(bytes4 s) external pure returns (bool) {
        for (uint256 i = 0; i < 4; i++) {
            if (bytes4(uint32(uint128(TABLE) >> (96 - 32 * i))) == s) return true;
        }
        return false;
    }

    function constants() external pure returns (bytes4, bytes16, bytes32, bytes32, uint256) {
        return (DEPOSIT, TABLE, MIXED, TOPIC, SHIFTED);
    }

    function denyIfDeposit(bytes4 s) external pure returns (uint256) {
        if (s == DEPOSIT) revert Denied(address(0xD0));
        return uint256(uint32(s));
    }
}
