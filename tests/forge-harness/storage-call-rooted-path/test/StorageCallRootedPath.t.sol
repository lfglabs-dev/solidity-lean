// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {StorageCallRootedPathTarget} from "../src/StorageCallRootedPath.sol";

/// One ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order and compares the same bytes.
contract StorageCallRootedPathForgeTest {
    StorageCallRootedPathTarget private t = new StorageCallRootedPathTarget();
    address private constant K1 = address(0xA1);
    address private constant K2 = address(0xB2);

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _w(uint256 v) private pure returns (bytes memory) {
        return abi.encode(v);
    }

    function _w3(uint256 a, uint256 b, uint256 c) private pure returns (bytes memory) {
        return abi.encode(a, b, c);
    }

    function _panic(uint256 code) private pure returns (bytes memory) {
        return abi.encodeWithSignature("Panic(uint256)", code);
    }

    function testMappingElementPaths() public {
        _step(abi.encodeCall(t.setA, (K1, 42)), true, "", "setA");
        _step(abi.encodeCall(t.getA, (K1)), true, _w(42), "getA");
        _step(abi.encodeCall(t.bindA, (K1)), true, _w(42), "bindA");
        _step(abi.encodeCall(t.bindWriteB, (K1, 7)), true, "", "bindWriteB");
        _step(abi.encodeCall(t.getAll, (K1)), true, _w3(42, 7, 0), "getAll1");
        _step(abi.encodeCall(t.setC, (K1, 9)), true, "", "setC");
        _step(abi.encodeCall(t.getAll, (K1)), true, _w3(42, 7, 9), "getAll2");
        _step(abi.encodeCall(t.rebindA, (K2, K1)), true, _w(42), "rebind1");
        _step(abi.encodeCall(t.rebindA, (K1, K2)), true, _w(0), "rebind2");
        _step(abi.encodeCall(t.addA, (K1, 8)), true, "", "addA");
        _step(abi.encodeCall(t.getA, (K1)), true, _w(50), "getA2");
        _step(abi.encodeCall(t.addA, (K1, type(uint128).max)), false, _panic(0x11), "addA overflow");
        _step(abi.encodeCall(t.incC, (K1)), true, _w(10), "incC");
        _step(abi.encodeCall(t.setC, (K1, type(uint24).max)), true, "", "setC max");
        _step(abi.encodeCall(t.incC, (K1)), false, _panic(0x11), "incC overflow");
        _step(abi.encodeCall(t.deleteB, (K1)), true, "", "deleteB");
        _step(abi.encodeCall(t.getAll, (K1)), true, _w3(50, 0, type(uint24).max), "getAll3");
        _step(abi.encodeCall(t.deleteEntry, (K1)), true, "", "deleteEntry");
        _step(abi.encodeCall(t.getAll, (K1)), true, _w3(0, 0, 0), "getAll4");
    }

    function testArrayNestedAndTwoCallPaths() public {
        _step(abi.encodeCall(t.getListA, (0)), false, _panic(0x32), "getListA oob");
        _step(abi.encodeCall(t.bindListA, (0)), false, _panic(0x32), "bindListA oob");
        _step(abi.encodeCall(t.setListA, (0, 1)), false, _panic(0x32), "setListA oob");
        _step(abi.encodeCall(t.pushEntry, ()), true, "", "pushEntry");
        _step(abi.encodeCall(t.setListA, (0, 33)), true, "", "setListA");
        _step(abi.encodeCall(t.getListA, (0)), true, _w(33), "getListA");
        _step(abi.encodeCall(t.bindListA, (0)), true, _w(33), "bindListA");
        _step(abi.encodeCall(t.setInnerY, (5)), true, "", "setInnerY");
        _step(abi.encodeCall(t.getInnerY, ()), true, _w(5), "getInnerY");
        _step(abi.encodeCall(t.setNestedX, (3, 11)), true, "", "setNestedX");
        _step(abi.encodeCall(t.getNestedX, (3)), true, _w(11), "getNestedX");
        _step(abi.encodeCall(t.setA, (K2, 77)), true, "", "setA K2");
        _step(abi.encodeCall(t.viaTwoCallsA, (K2)), true, _w(77), "viaTwoCallsA");
        _step(abi.encodeCall(t.viaSameA, (K2)), true, _w(77), "viaSameA");
        _step(abi.encodeCall(t.setViaTwoCallsB, (K2, 6)), true, "", "setViaTwoCallsB");
        _step(abi.encodeCall(t.getAll, (K2)), true, _w3(77, 6, 0), "getAll K2");
        _step(abi.encodeCall(t.addTotal, (5)), true, _w(5), "addTotal1");
        _step(abi.encodeCall(t.addTotal, (6)), true, _w(11), "addTotal2");
    }
}
