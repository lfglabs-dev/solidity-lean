// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {StorageArgTarget} from "../src/InternalCallStorageArgCapture.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract InternalCallStorageArgCaptureForgeTest {
    StorageArgTarget private t;

    function setUp() public {
        t = new StorageArgTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testStorageArgs() public {
        _step(abi.encodeWithSignature("setup()"), true, "", "setup");
        _step(abi.encodeWithSignature("has(uint256,uint256)", uint256(0x102), uint256(9)), true, abi.encode(true), "has");
        _step(abi.encodeWithSignature("has(uint256,uint256)", uint256(0x101), uint256(9)), true, abi.encode(false), "has short");
        _step(abi.encodeWithSignature("bumpState()"), true, abi.encode(uint256(3), uint256(1)), "bumpState");
        _step(abi.encodeWithSignature("bumpIndexed()"), true, abi.encode(uint256(14), uint256(1), uint256(12)), "bumpIndexed");
        _step(abi.encodeWithSignature("bumpLocal()"), true, abi.encode(uint256(16)), "bumpLocal");
        _step(abi.encodeWithSignature("putMapping()"), true, abi.encode(uint256(2)), "putMapping");
        _step(abi.encodeWithSignature("putMapping()"), true, abi.encode(uint256(4)), "putMapping again");
    }
}
