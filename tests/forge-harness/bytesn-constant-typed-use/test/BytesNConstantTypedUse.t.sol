// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {BytesConstantTarget} from "../src/BytesNConstantTypedUse.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract BytesNConstantTypedUseForgeTest {
    BytesConstantTarget private t;

    function setUp() public {
        t = new BytesConstantTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testBytesConstant() public {
        _step(abi.encodeCall(t.shl8, (8)), true, abi.encode(bytes8(0x2233445566778800)), "shl8");
        _step(abi.encodeCall(t.castShl, (16)), true, abi.encode(bytes4(0x33445566)), "castShl");
        _step(abi.encodeCall(t.shr4, (4)), true, abi.encode(bytes4(0x0aabbccd)), "shr4");
        _step(abi.encodeCall(t.shiftedOut, (64)), true, abi.encode(true), "shiftedOut 64");
        _step(abi.encodeCall(t.shiftedOut, (56)), true, abi.encode(false), "shiftedOut 56");
        _step(abi.encodeCall(t.widenLocal, (8)), true, abi.encode(bytes32(bytes4(0xbbccdd00))), "widenLocal");
        _step(abi.encodeCall(t.widenCast, ()), true, abi.encode(bytes8(0x0aabbccdd0000000), bytes32(bytes1(0x80))), "widenCast");
        _step(abi.encodeCall(t.mask, (bytes4(0xf0f0f0f0))), true, abi.encode(bytes4(0xa0b0c0d0), false), "mask");
        _step(abi.encodeCall(t.mask, (bytes4(0xaabbccdd))), true, abi.encode(bytes4(0xaabbccdd), true), "mask equal");
        _step(abi.encodeCall(t.fileAndLibrary, (4)), true, abi.encode(bytes4(0xeadbeef0), bytes2(0x0bee), bytes1(0xde)), "fileAndLibrary");
        _step(abi.encodeCall(t.constantOnly, ()), true, abi.encode(bytes4(0xbbccdd00)), "constantOnly");
        _step(abi.encodeCall(t.index, (2)), true, abi.encode(bytes1(0x33)), "index");
        _step(abi.encodeCall(t.index, (8)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x32)), "index out of range");
    }
}
