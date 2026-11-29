// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {BatchQueue} from "../src/AsmTransientSlots.sol";

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. The Lean witness replays the same calldata in the same order and
/// compares the same bytes.
contract AsmTransientSlotsForgeTest {
    BatchQueue private t;

    function setUp() public {
        t = new BatchQueue();
    }


    function _arr0() private pure returns (uint256[] memory a) { a = new uint256[](0); }
    function _arr1(uint256 x0) private pure returns (uint256[] memory a) { a = new uint256[](1); a[0] = x0; }
    function _arr2(uint256 x0, uint256 x1) private pure returns (uint256[] memory a) { a = new uint256[](2); a[0] = x0; a[1] = x1; }
    function _arr3(uint256 x0, uint256 x1, uint256 x2) private pure returns (uint256[] memory a) { a = new uint256[](3); a[0] = x0; a[1] = x1; a[2] = x2; }
    function _arr6(uint256 x0, uint256 x1, uint256 x2, uint256 x3, uint256 x4, uint256 x5) private pure returns (uint256[] memory a) {
        a = new uint256[](6); a[0] = x0; a[1] = x1; a[2] = x2; a[3] = x3; a[4] = x4; a[5] = x5;
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testSteps() public {
        _step(abi.encodeWithSignature("entered()"), true, abi.encode(uint256(0)), "entered()");
        _step(abi.encodeWithSignature("run(uint256[])", _arr0()), true, abi.encode(uint256(0), uint256(0)), "run");
        _step(abi.encodeWithSignature("stored()"), true, abi.encode(uint256(0)), "stored()");
        _step(abi.encodeWithSignature("run(uint256[])", _arr1(uint256(5))), true, abi.encode(uint256(5), uint256(1)), "run");
        _step(abi.encodeWithSignature("stored()"), true, abi.encode(uint256(5)), "stored()");
        _step(abi.encodeWithSignature("run(uint256[])", _arr3(uint256(1), uint256(2), uint256(3))), true, abi.encode(uint256(14), uint256(3)), "run");
        _step(abi.encodeWithSignature("stored()"), true, abi.encode(uint256(14)), "stored()");
        _step(abi.encodeWithSignature("run(uint256[])", _arr2(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(2))), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "run");
        _step(abi.encodeWithSignature("stored()"), true, abi.encode(uint256(14)), "stored()");
        _step(abi.encodeWithSignature("run(uint256[])", _arr6(uint256(7), uint256(7), uint256(7), uint256(7), uint256(7), uint256(7))), true, abi.encode(uint256(147), uint256(6)), "run");
        _step(abi.encodeWithSignature("stored()"), true, abi.encode(uint256(147)), "stored()");
        _step(abi.encodeWithSignature("flagRoundTrip(bool)", true), true, abi.encode(uint256(1)), "flagRoundTrip(bool)");
        _step(abi.encodeWithSignature("flagRoundTrip(bool)", false), true, abi.encode(uint256(0)), "flagRoundTrip(bool)");
        _step(abi.encodeWithSignature("ownerRoundTrip(address)", address(uint160(48879))), true, abi.encode(uint256(48879)), "ownerRoundTrip(address)");
        _step(abi.encodeWithSignature("ownerRoundTrip(address)", address(uint160(0))), true, abi.encode(uint256(0)), "ownerRoundTrip(address)");
        _step(abi.encodeWithSignature("ownerRoundTrip(address)", address(uint160(1461501637330902918203684832716283019655932542975))), true, abi.encode(uint256(1461501637330902918203684832716283019655932542975)), "ownerRoundTrip(address)");
        _step(abi.encodeWithSignature("nested()"), false, abi.encodeWithSignature("ReentrancyGuardReentrantCall()"), "nested()");
        _step(abi.encodeWithSignature("guardedInner()"), true, "", "guardedInner()");
        _step(abi.encodeWithSignature("stored()"), true, abi.encode(uint256(148)), "stored()");
        _step(abi.encodeWithSignature("entered()"), true, abi.encode(uint256(0)), "entered()");
    }
}
