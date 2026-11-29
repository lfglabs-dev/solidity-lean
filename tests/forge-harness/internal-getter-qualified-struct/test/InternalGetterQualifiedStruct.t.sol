// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {QualifiedStructTarget} from "../src/InternalGetterQualifiedStruct.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract InternalGetterQualifiedStructForgeTest {
    QualifiedStructTarget private t;

    function setUp() public {
        t = new QualifiedStructTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testQualifiedStruct() public {
        _step(abi.encodeWithSignature("add(uint32,uint32)", uint32(3), uint32(7)), true, abi.encode(uint256(1), uint256(1), uint256(0)), "add");
        _step(abi.encodeWithSignature("add(uint32,uint32)", uint32(3), uint32(8)), true, abi.encode(uint256(2), uint256(2), uint256(0)), "add 2");
        _step(abi.encodeWithSignature("add(uint32,uint32)", uint32(3), uint32(7)), false, abi.encodeWithSignature("Duplicate(uint32)", uint32(7)), "duplicate");
        _step(abi.encodeWithSignature("add(uint32,uint32)", uint32(5), uint32(7)), true, abi.encode(uint256(1), uint256(1), uint256(0)), "other id");
        _step(abi.encodeWithSignature("setRange(uint32,uint256,uint256)", uint32(3), uint256(4), uint256(10)), true, abi.encode(uint256(2), uint256(2), uint256(6)), "range");
    }
}
