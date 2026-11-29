// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {StructScopeTarget} from "../src/LibraryStructNameScope.sol";

interface Vm {
    function load(address, bytes32) external view returns (bytes32);
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes, and the final storage words of the packed set are read
/// back (slots 2..5: `packed.data`). The Lean witness replays the same
/// calldata and checks the same slots.
contract LibraryStructNameScopeForgeTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    StructScopeTarget private t;

    function setUp() public {
        t = new StructScopeTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testStructScope() public {
        _step(abi.encodeWithSignature("put(uint256,uint256)", uint256(3), uint256(30)), true, abi.encode(uint256(1)), "put");
        _step(abi.encodeWithSignature("put(uint256,uint256)", uint256(3), uint256(31)), true, abi.encode(uint256(1)), "put again");
        _step(abi.encodeWithSignature("get(uint256)", uint256(3)), true, abi.encode(uint256(31)), "get");
        _step(abi.encodeWithSignature("add(uint32)", uint32(7)), true, abi.encode(true), "add");
        _step(abi.encodeWithSignature("add(uint32)", uint32(9)), true, abi.encode(true), "add 2");
        _step(abi.encodeWithSignature("add(uint32)", uint32(7)), true, abi.encode(false), "add dup");
        _step(abi.encodeWithSignature("at(uint256)", uint256(0)), true, abi.encode(uint256(2)), "at 0");
        _step(abi.encodeWithSignature("at(uint256)", uint256(2)), true, abi.encode(uint256(9)), "at 2");
        _step(abi.encodeWithSignature("contains(uint32)", uint32(9)), true, abi.encode(true), "contains");
        _step(abi.encodeWithSignature("contains(uint32)", uint32(8)), true, abi.encode(false), "contains no");
        require(uint256(vm.load(address(t), bytes32(uint256(2)))) == 2, "slot 2");
        require(uint256(vm.load(address(t), bytes32(uint256(3)))) == 7, "slot 3");
        require(uint256(vm.load(address(t), bytes32(uint256(4)))) == 9, "slot 4");
        require(uint256(vm.load(address(t), bytes32(uint256(1)))) == 1, "hashed.size slot 1");
    }
}
