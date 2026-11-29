// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {MemberRegistry} from "../src/EnumerableSetValues.sol";

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. The Lean witness replays the same calldata in the same order and
/// compares the same bytes.
contract EnumerableSetValuesForgeTest {
    MemberRegistry private t;

    function setUp() public {
        t = new MemberRegistry();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testSteps() public {
        _step(abi.encodeWithSignature("memberList()"), true, abi.encode(uint256(32), uint256(0)), "memberList()");
        _step(abi.encodeWithSignature("addMember(address)", address(uint160(161))), true, abi.encode(uint256(1)), "addMember(address)");
        _step(abi.encodeWithSignature("addMember(address)", address(uint160(178))), true, abi.encode(uint256(1)), "addMember(address)");
        _step(abi.encodeWithSignature("addMember(address)", address(uint160(161))), true, abi.encode(uint256(0)), "addMember(address)");
        _step(abi.encodeWithSignature("addMember(address)", address(uint160(1461501637330902918203684832716283019655932542975))), true, abi.encode(uint256(1)), "addMember(address)");
        _step(abi.encodeWithSignature("addMember(address)", address(uint160(195))), true, abi.encode(uint256(1)), "addMember(address)");
        _step(abi.encodeWithSignature("memberList()"), true, abi.encode(uint256(32), uint256(4), uint256(161), uint256(178), uint256(1461501637330902918203684832716283019655932542975), uint256(195)), "memberList()");
        _step(abi.encodeWithSignature("memberSum()"), true, abi.encode(uint256(1461501637330902918203684832716283019655932543509)), "memberSum()");
        _step(abi.encodeWithSignature("removeMember(address)", address(uint160(161))), true, abi.encode(uint256(1)), "removeMember(address)");
        _step(abi.encodeWithSignature("memberList()"), true, abi.encode(uint256(32), uint256(3), uint256(195), uint256(178), uint256(1461501637330902918203684832716283019655932542975)), "memberList()");
        _step(abi.encodeWithSignature("removeMember(address)", address(uint160(161))), true, abi.encode(uint256(0)), "removeMember(address)");
        _step(abi.encodeWithSignature("memberList()"), true, abi.encode(uint256(32), uint256(3), uint256(195), uint256(178), uint256(1461501637330902918203684832716283019655932542975)), "memberList()");
        _step(abi.encodeWithSignature("removeMember(address)", address(uint160(195))), true, abi.encode(uint256(1)), "removeMember(address)");
        _step(abi.encodeWithSignature("memberList()"), true, abi.encode(uint256(32), uint256(2), uint256(1461501637330902918203684832716283019655932542975), uint256(178)), "memberList()");
        _step(abi.encodeWithSignature("memberSum()"), true, abi.encode(uint256(1461501637330902918203684832716283019655932543153)), "memberSum()");
        _step(abi.encodeWithSignature("addId(uint256)", uint256(7)), true, abi.encode(uint256(1)), "addId(uint256)");
        _step(abi.encodeWithSignature("addId(uint256)", uint256(0)), true, abi.encode(uint256(1)), "addId(uint256)");
        _step(abi.encodeWithSignature("addId(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(1)), "addId(uint256)");
        _step(abi.encodeWithSignature("addId(uint256)", uint256(7)), true, abi.encode(uint256(0)), "addId(uint256)");
        _step(abi.encodeWithSignature("addId(uint256)", uint256(42)), true, abi.encode(uint256(1)), "addId(uint256)");
        _step(abi.encodeWithSignature("idList()"), true, abi.encode(uint256(32), uint256(4), uint256(7), uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(42)), "idList()");
        _step(abi.encodeWithSignature("removeId(uint256)", uint256(0)), true, abi.encode(uint256(1)), "removeId(uint256)");
        _step(abi.encodeWithSignature("idList()"), true, abi.encode(uint256(32), uint256(3), uint256(7), uint256(42), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "idList()");
        _step(abi.encodeWithSignature("addTag(bytes32)", bytes32(uint256(100719116927691798707895874029850069994745719541394658707722161504685790330880))), true, abi.encode(uint256(1)), "addTag(bytes32)");
        _step(abi.encodeWithSignature("addTag(bytes32)", bytes32(uint256(1))), true, abi.encode(uint256(1)), "addTag(bytes32)");
        _step(abi.encodeWithSignature("addTag(bytes32)", bytes32(uint256(100719116927691798707895874029850069994745719541394658707722161504685790330880))), true, abi.encode(uint256(0)), "addTag(bytes32)");
        _step(abi.encodeWithSignature("tagList()"), true, abi.encode(uint256(32), uint256(2), uint256(100719116927691798707895874029850069994745719541394658707722161504685790330880), uint256(1)), "tagList()");
    }
}
