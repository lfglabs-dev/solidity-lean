// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {PointerCallKeyTarget} from "../src/StoragePointerCallKeyPath.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls; sender 0 there, the test contract here, which
/// the outputs do not depend on).
contract StoragePointerCallKeyPathForgeTest {
    PointerCallKeyTarget private t;

    function setUp() public {
        t = new PointerCallKeyTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testPointerCallKey() public {
        _step(abi.encodeCall(t.setA, (7)), true, abi.encode(uint104(7)), "setA");
        _step(abi.encodeCall(t.adjust, (int104(5e27), int104(1e27))), true, abi.encode(uint104(5e27 + 7), uint104(1e27)), "adjust up");
        _step(abi.encodeCall(t.adjust, (int104(-5), int104(3))), true, abi.encode(uint104(5e27 + 2), uint104(1e27 + 3)), "adjust mixed");
        _step(abi.encodeCall(t.adjust, (int104(0), int104(-2e27))), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "adjust underflow");
        _step(abi.encodeCall(t.setInner, (4, 99)), true, abi.encode(uint256(99), uint256(4)), "setInner");
        _step(abi.encodeCall(t.push, (10)), true, abi.encode(uint256(1)), "push");
        _step(abi.encodeCall(t.push, (20)), true, abi.encode(uint256(2)), "push 2");
        _step(abi.encodeCall(t.bumpAt, (1, 5)), true, abi.encode(uint256(25), uint256(1)), "bumpAt");
        _step(abi.encodeCall(t.bumpAt, (2, 5)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x32)), "bumpAt out of range");
        _step(abi.encodeCall(t.read, ()), true, abi.encode(uint104(5e27 + 2), uint104(1e27 + 3)), "read");
    }
}
