// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {FieldScopeTarget} from "../src/LibraryStructFieldScope.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract LibraryStructFieldScopeForgeTest {
    FieldScopeTarget private t;

    function setUp() public {
        t = new FieldScopeTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testFieldScope() public {
        _step(abi.encodeWithSignature("setRange(uint256,uint256)", uint256(3), uint256(10)), true, abi.encode(uint256(7)), "setRange");
        _step(abi.encodeWithSignature("enable(address)", address(0xA1)), true, abi.encode(true), "enable");
        _step(abi.encodeWithSignature("enable(address)", address(0xB2)), true, abi.encode(true), "enable 2");
        _step(abi.encodeWithSignature("enable(address)", address(0xA1)), true, abi.encode(false), "enable dup");
        _step(abi.encodeWithSignature("stats()"), true, abi.encode(uint256(2), uint256(2), address(0xA1)), "stats");
    }
}
