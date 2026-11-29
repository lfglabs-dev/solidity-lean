// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {CastOfBitOpTarget} from "../src/FixedBytesCastOfBitOp.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract FixedBytesCastOfBitOpForgeTest {
    CastOfBitOpTarget private t;

    function setUp() public {
        t = new CastOfBitOpTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testCastOfBitOp() public {
        bytes8 b = 0x1122334455667788;
        _step(abi.encodeCall(t.narrowShl, (0x1122334455667788, 8)), true, abi.encode(bytes4(0x22334455)), "narrowShl 8");
        _step(abi.encodeCall(t.narrowShl, (0x1122334455667788, 40)), true, abi.encode(bytes4(0x66778800)), "narrowShl 40");
        _step(abi.encodeCall(t.narrowShl, (0x1122334455667788, 64)), true, abi.encode(bytes4(0)), "narrowShl 64");
        _step(abi.encodeCall(t.narrowShr, (b, 12)), true, abi.encode(bytes2(0x0001)), "narrowShr");
        _step(abi.encodeCall(t.narrowNot, (b)), true, abi.encode(bytes2(0xeedd)), "narrowNot");
        _step(abi.encodeCall(t.narrowAnd, (b, bytes8(0x00ff00ff00ff00ff))), true, abi.encode(bytes4(0x00220044)), "narrowAnd");
        _step(abi.encodeCall(t.widenShl, (bytes4(0xaabbccdd), 8)), true, abi.encode(bytes8(0xbbccdd0000000000)), "widenShl");
        _step(abi.encodeCall(t.nested, (b, 8)), true, abi.encode(bytes1(0x23)), "nested");
        _step(abi.encodeCall(t.intoWide, (b, 16)), true, abi.encode(bytes32(bytes4(0x33445566))), "intoWide");
        _step(abi.encodeCall(t.compare, (b, 8, bytes4(0x22334455))), true, abi.encode(true), "compare");
    }
}
