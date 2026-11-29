// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {PathScopeTarget} from "../src/GetterPathStructScope.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract GetterPathStructScopeForgeTest {
    PathScopeTarget private t;

    function setUp() public {
        t = new PathScopeTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testPathScope() public {
        _step(abi.encodeWithSignature("mark(uint32,uint32,uint8,bool)", uint32(2), uint32(9), uint8(3), true), true, abi.encode(uint256(8), uint256(1)), "mark");
        _step(abi.encodeWithSignature("mark(uint32,uint32,uint8,bool)", uint32(2), uint32(9), uint8(0), true), true, abi.encode(uint256(9), uint256(2)), "mark 2");
        _step(abi.encodeWithSignature("mark(uint32,uint32,uint8,bool)", uint32(2), uint32(9), uint8(3), false), true, abi.encode(uint256(1), uint256(3)), "unmark");
        _step(abi.encodeWithSignature("mark(uint32,uint32,uint8,bool)", uint32(4), uint32(9), uint8(1), true), true, abi.encode(uint256(2), uint256(1)), "other set");
        _step(abi.encodeWithSignature("setRange(uint256,uint256)", uint256(5), uint256(12)), true, abi.encode(uint256(7)), "setRange");
    }
}
