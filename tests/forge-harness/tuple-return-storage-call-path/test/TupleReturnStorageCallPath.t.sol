// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {TuplePathTarget} from "../src/TupleReturnStorageCallPath.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract TupleReturnStorageCallPathForgeTest {
    TuplePathTarget private t;

    function setUp() public {
        t = new TuplePathTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testTuplePaths() public {
        _step(abi.encodeWithSignature("setMarket(uint256,uint256,uint8,uint104,uint72)", uint256(1), uint256(2), uint8(3), uint104(40), uint72(7)), true, "", "setMarket");
        _step(abi.encodeWithSignature("scaled(uint256,uint256,uint256,bool)", uint256(1), uint256(2), uint256(12345), true), true, abi.encode(uint256(13), true), "scaled");
        _step(abi.encodeWithSignature("scaled(uint256,uint256,uint256,bool)", uint256(9), uint256(9), uint256(5), false), true, abi.encode(uint256(5), false), "scaled empty market");
        _step(abi.encodeWithSignature("mixed(uint256,uint256,uint256)", uint256(1), uint256(2), uint256(1)), true, abi.encode(uint256(81), uint72(7), uint256(4)), "mixed");
        _step(abi.encodeWithSignature("position(uint256,uint256)", uint256(1), uint256(2)), true, abi.encode(uint256(14), uint256(5)), "position");
    }
}
