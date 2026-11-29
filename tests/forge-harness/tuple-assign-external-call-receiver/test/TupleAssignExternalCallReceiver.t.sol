// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {ReceiverCallTarget, IPair} from "../src/TupleAssignExternalCallReceiver.sol";

contract PairMock is IPair {
    error Refused(uint256 x);

    function pair(uint256 x, address o) external pure returns (uint256, uint256) {
        if (x == 99) revert Refused(x);
        return (x * 3, uint160(o) + x);
    }

    function one(uint256 x) external pure returns (uint256) {
        return x * 5;
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (kind, callee, calldata; fail-closed on any other
/// call).
contract TupleAssignExternalCallReceiverForgeTest {
    ReceiverCallTarget private t;
    PairMock private p;

    function setUp() public {
        t = new ReceiverCallTarget();
        p = new PairMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testReceiverCall() public {
        address o = address(0x50);
        _step(abi.encodeWithSignature("register(uint32,address)", uint32(7), address(p)), true, "", "register");
        _step(abi.encodeWithSignature("viaLibrary(uint32,uint32,address)", uint32(7), uint32(4), o), true, abi.encode(uint256(12), uint256(84), true), "viaLibrary");
        _step(abi.encodeWithSignature("viaLibrary(uint32,uint32,address)", uint32(7), uint32(99), o), false, abi.encodeWithSignature("Refused(uint256)", uint256(99)), "viaLibrary refused");
        _step(abi.encodeWithSignature("viaInternal(uint32,uint256,address)", uint32(7), uint256(5), o), true, abi.encode(uint256(18), uint256(86), uint256(12)), "viaInternal");
        _step(abi.encodeWithSignature("trace()"), true, abi.encode(uint256(12)), "trace");
        _step(abi.encodeWithSignature("singleInternal(uint32,uint256)", uint32(7), uint256(2)), true, abi.encode(uint256(15), uint256(12)), "singleInternal");
        _step(abi.encodeWithSignature("declInternal(uint32,uint256,address)", uint32(7), uint256(1), o), true, abi.encode(uint256(6), uint256(82), uint256(12)), "declInternal");
    }
}
