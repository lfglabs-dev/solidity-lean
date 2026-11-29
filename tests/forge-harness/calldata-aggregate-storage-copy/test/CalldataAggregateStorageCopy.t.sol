// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {CalldataCopyTarget} from "../src/CalldataAggregateStorageCopy.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract CalldataAggregateStorageCopyForgeTest {
    CalldataCopyTarget private t;

    function setUp() public {
        t = new CalldataCopyTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testCalldataCopy() public {
        CalldataCopyTarget.Packed memory p = CalldataCopyTarget.Packed(7, address(0x42), 300, true);
        _step(abi.encodeCall(CalldataCopyTarget.setPacked, (5, p)), true, "", "setPacked");
        _step(abi.encodeWithSignature("packedOf(uint256)", uint256(5)), true, abi.encode(uint256(7), address(0x42), uint16(300), true), "packedOf");
        _step(abi.encodeCall(CalldataCopyTarget.setSingle, (CalldataCopyTarget.Packed(9, address(0x43), 301, false))), true, abi.encode(uint256(9), uint16(301)), "setSingle");
        _step(abi.encodeWithSignature("single()"), true, abi.encode(uint256(9), address(0x43), uint16(301), false), "single");
        // dirty uint16 field: the copy validates it and reverts
        bytes memory dirty = abi.encodeCall(CalldataCopyTarget.setPacked, (6, p));
        assembly {
            mstore(add(dirty, add(32, add(4, 96))), 0x10000)
        }
        _step(dirty, false, "", "dirty field");
        _step(abi.encodeWithSignature("packedOf(uint256)", uint256(6)), true, abi.encode(uint256(0), address(0), uint16(0), false), "untouched");
        uint256[] memory xs = new uint256[](3);
        xs[0] = 5; xs[1] = 6; xs[2] = 7;
        _step(abi.encodeCall(CalldataCopyTarget.setList, (xs)), true, abi.encode(uint256(3)), "setList");
        _step(abi.encodeWithSignature("list(uint256)", uint256(2)), true, abi.encode(uint256(7)), "list");
        uint256[] memory two = new uint256[](2);
        two[0] = 1; two[1] = 2;
        _step(abi.encodeCall(CalldataCopyTarget.setList, (two)), true, abi.encode(uint256(2)), "shrink list");
        _step(abi.encodeWithSignature("listAt(uint256)", uint256(2)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x32)), "list tail cleared");
        CalldataCopyTarget.WithArray memory w = CalldataCopyTarget.WithArray(11, xs, CalldataCopyTarget.Inner(3, 4));
        _step(abi.encodeCall(CalldataCopyTarget.setWithArray, (1, w)), true, abi.encode(uint256(11), uint256(3), uint64(4)), "setWithArray");
        _step(abi.encodeWithSignature("withArrayItem(uint256,uint256)", uint256(1), uint256(1)), true, abi.encode(uint256(6)), "withArrayItem");
        _step(abi.encodeCall(CalldataCopyTarget.setInner, (1, CalldataCopyTarget.Inner(8, 9))), true, abi.encode(uint64(8)), "setInner");
        _step(abi.encodeCall(CalldataCopyTarget.setTriple, ([uint32(1), 2, 3])), true, abi.encode(uint32(3)), "setTriple");
        _step(abi.encodeWithSignature("fixedTriple(uint256)", uint256(1)), true, abi.encode(uint32(2)), "fixedTriple");
    }
}
