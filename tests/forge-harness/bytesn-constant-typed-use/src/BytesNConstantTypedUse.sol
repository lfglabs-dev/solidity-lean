// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

// A `bytesN` constant initialised by a number literal keeps its `bytesN` type
// at every use: shifts, comparisons, explicit and implicit conversions,
// bitwise masks, file-level and library constants, and a constant-only
// expression.
bytes4 constant FILE_TAG = 0xdeadbeef;

library Tags {
    bytes2 internal constant LIB_TAG = 0xbeef;
}

contract BytesConstantTarget {
    bytes8 private constant K8 = 0x1122334455667788;
    bytes4 private constant K4 = 0xaabbccdd;
    bytes1 private constant K1 = 0x80;

    function shl8(uint8 k) external pure returns (bytes8) {
        return K8 << k;
    }

    function castShl(uint8 k) external pure returns (bytes4) {
        return bytes4(K8 << k);
    }

    function shr4(uint8 k) external pure returns (bytes4) {
        return K4 >> k;
    }

    function shiftedOut(uint8 k) external pure returns (bool) {
        return (K8 << k) == bytes8(0);
    }

    function widenLocal(uint8 k) external pure returns (bytes32) {
        bytes32 r = K4 << k;
        return r;
    }

    function widenCast() external pure returns (bytes8, bytes32) {
        return (bytes8(K4) >> 4, bytes32(K1));
    }

    function mask(bytes4 x) external pure returns (bytes4, bool) {
        return (x & K4, x == K4);
    }

    function fileAndLibrary(uint8 k) external pure returns (bytes4, bytes2, bytes1) {
        return (FILE_TAG << k, Tags.LIB_TAG >> k, bytes1(FILE_TAG));
    }

    function constantOnly() external pure returns (bytes4) {
        return K4 << 8;
    }

    function index(uint256 i) external pure returns (bytes1) {
        return K8[i];
    }
}
