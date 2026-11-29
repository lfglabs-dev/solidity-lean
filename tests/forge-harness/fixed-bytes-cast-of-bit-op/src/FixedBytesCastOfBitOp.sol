// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// An explicit `bytesN` conversion of a shift or bitwise expression of ANOTHER
/// `bytes` width: the operation runs at its own width, then the result is
/// converted (`bytes4(bytes8(x) << k)` shifts the 8 bytes, then keeps the
/// high 4).
contract CastOfBitOpTarget {
    function narrowShl(uint64 x, uint8 k) external pure returns (bytes4) {
        return bytes4(bytes8(x) << k);
    }

    function narrowShr(bytes8 b, uint8 k) external pure returns (bytes2) {
        return bytes2(b >> k);
    }

    function narrowNot(bytes8 b) external pure returns (bytes2) {
        return bytes2(~b);
    }

    function narrowAnd(bytes8 b, bytes8 m) external pure returns (bytes4) {
        return bytes4(b & m);
    }

    function widenShl(bytes4 b, uint8 k) external pure returns (bytes8) {
        return bytes8(b << k);
    }

    function nested(bytes8 b, uint8 k) external pure returns (bytes1) {
        return bytes1(bytes4(b << k) << 4);
    }

    function intoWide(bytes8 b, uint8 k) external pure returns (bytes32) {
        bytes32 r = bytes4(b << k);
        return r;
    }

    function compare(bytes8 b, uint8 k, bytes4 expected) external pure returns (bool) {
        return bytes4(b << k) == expected;
    }
}
