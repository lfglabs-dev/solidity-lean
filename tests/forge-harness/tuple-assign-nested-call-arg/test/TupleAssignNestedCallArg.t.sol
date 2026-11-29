// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {TupleAssignTarget} from "../src/TupleAssignNestedCallArg.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract TupleAssignNestedCallArgForgeTest {
    TupleAssignTarget private t;

    function setUp() public {
        t = new TupleAssignTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testTupleAssign() public {
        _step(abi.encodeWithSignature("total(uint32,bool)", uint32(1), true), true, abi.encode(uint256(0), true, uint256(0)), "empty");
        _step(abi.encodeWithSignature("push(uint32)", uint32(4)), true, "", "push 4");
        _step(abi.encodeWithSignature("push(uint32)", uint32(7)), true, "", "push 7");
        _step(abi.encodeWithSignature("push(uint32)", uint32(10)), true, "", "push 10");
        _step(abi.encodeWithSignature("total(uint32,bool)", uint32(1), true), true, abi.encode(uint256(45), false, uint256(3)), "high");
        _step(abi.encodeWithSignature("total(uint32,bool)", uint32(2), false), true, abi.encode(uint256(27), false, uint256(3)), "low");
        _step(abi.encodeWithSignature("ordered()"), true, abi.encode(uint256(102), uint256(12)), "ordered");
        _step(abi.encodeWithSignature("nested(uint256)", uint256(3)), true, abi.encode(uint256(407), uint256(34)), "nested");
        _step(abi.encodeWithSignature("checked(uint8)", uint8(50)), true, abi.encode(uint256(25000), uint256(34)), "checked");
        _step(abi.encodeWithSignature("checked(uint8)", uint8(56)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "checked overflow");
        _step(abi.encodeWithSignature("trace()"), true, abi.encode(uint256(34)), "trace");
    }
}
