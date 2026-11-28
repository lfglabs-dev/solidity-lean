// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {LiteralBaseExponentTarget} from "../src/LiteralBaseExponent.sol";

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order and compares the same bytes.
contract LiteralBaseExponentForgeTest {
    LiteralBaseExponentTarget private t = new LiteralBaseExponentTarget();

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _panic(uint256 code) private pure returns (bytes memory) {
        return abi.encodeWithSignature("Panic(uint256)", code);
    }

    function testLiteralBaseExponent() public {
        _step(abi.encodeWithSignature("powU8(uint8)", uint8(0)), true, abi.encode(uint256(1)), "powU8 0");
        _step(abi.encodeWithSignature("powU8(uint8)", uint8(3)), true, abi.encode(uint256(1000)), "powU8 3");
        _step(abi.encodeWithSignature("powU8(uint8)", uint8(18)), true, abi.encode(uint256(1000000000000000000)), "powU8 18");
        _step(abi.encodeWithSignature("powU8(uint8)", uint8(77)), true, abi.encode(uint256(100000000000000000000000000000000000000000000000000000000000000000000000000000)), "powU8 77");
        _step(abi.encodeWithSignature("powU8(uint8)", uint8(78)), false, _panic(0x11), "powU8 78");
        _step(abi.encodeWithSignature("powU8(uint8)", uint8(255)), false, _panic(0x11), "powU8 255");
        _step(abi.encodeWithSignature("powU16(uint16)", uint16(77)), true, abi.encode(uint256(100000000000000000000000000000000000000000000000000000000000000000000000000000)), "powU16 77");
        _step(abi.encodeWithSignature("powU16(uint16)", uint16(300)), false, _panic(0x11), "powU16 300");
        _step(abi.encodeWithSignature("powU64(uint64)", uint64(2)), true, abi.encode(uint256(100)), "powU64 2");
        _step(abi.encodeWithSignature("powLocal(uint256)", uint256(7)), true, abi.encode(uint256(7000000)), "powLocal");
        _step(abi.encodeWithSignature("scale(uint256,uint8)", uint256(7), uint8(2)), true, abi.encode(uint256(700)), "scale 2");
        _step(abi.encodeWithSignature("scale(uint256,uint8)", uint256(5), uint8(18)), true, abi.encode(uint256(5000000000000000000)), "scale 18");
        _step(abi.encodeWithSignature("scale(uint256,uint8)", uint256(1606938044258990275541962092341162602522202993782792835301376), uint8(18)), false, _panic(0x11), "scale overflow");
        _step(abi.encodeWithSignature("scaleBind(uint256,uint8)", uint256(10), uint8(6)), true, abi.encode(uint256(3333333)), "scaleBind");
        _step(abi.encodeWithSignature("setDigits(uint256,uint8)", uint256(1), uint8(6)), true, "", "setDigits");
        _step(abi.encodeWithSignature("scaleStored(uint256,uint256)", uint256(1), uint256(9)), true, abi.encode(uint256(3000000)), "scaleStored 1");
        _step(abi.encodeWithSignature("scaleStored(uint256,uint256)", uint256(2), uint256(9)), true, abi.encode(uint256(3)), "scaleStored 2");
        _step(abi.encodeWithSignature("scaleInternalCall(uint256)", uint256(3)), true, abi.encode(uint256(3000000000000000000)), "scaleInternalCall");
        _step(abi.encodeWithSignature("scalePublicCall(uint256)", uint256(5000000)), true, abi.encode(uint256(5)), "scalePublicCall");
        _step(abi.encodeWithSignature("powUnchecked(uint8)", uint8(3)), true, abi.encode(uint256(1000)), "powUnchecked 3");
        _step(abi.encodeWithSignature("powUnchecked(uint8)", uint8(78)), true, abi.encode(uint256(73663286101470436611432119930496737173840122674875487684339327936694962880512)), "powUnchecked 78");
        _step(abi.encodeWithSignature("scaleUnchecked(uint256,uint8)", uint256(1606938044258990275541962092341162602522202993782792835301376), uint8(18)), true, abi.encode(uint256(101640884173879735035539287228219800429693193129465502788427407897129314680832)), "scaleUnchecked");
        _step(abi.encodeWithSignature("negPow(uint8)", uint8(3)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129638936)), "negPow 3");
        _step(abi.encodeWithSignature("negPow(uint8)", uint8(76)), true, abi.encode(uint256(10000000000000000000000000000000000000000000000000000000000000000000000000000)), "negPow 76");
        _step(abi.encodeWithSignature("negPow(uint8)", uint8(77)), false, _panic(0x11), "negPow 77");
        _step(abi.encodeWithSignature("negScale(int256,uint8)", int256(7), uint8(9)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129636352)), "negScale 9");
        _step(abi.encodeWithSignature("negScale(int256,uint8)", int256(1), uint8(255)), true, abi.encode(uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968)), "negScale min");
        _step(abi.encodeWithSignature("negScale(int256,uint8)", int256(-1), uint8(255)), false, _panic(0x11), "negScale overflow");
        _step(abi.encodeWithSignature("folded()"), true, abi.encode(uint256(1000000000000000000), uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968), uint256(128)), "folded");
    }

    function testLiteralBaseShiftAndModifier() public {
        _step(abi.encodeWithSignature("shl(uint8)", uint8(0)), true, abi.encode(uint256(1)), "shl 0");
        _step(abi.encodeWithSignature("shl(uint8)", uint8(9)), true, abi.encode(uint256(512)), "shl 9");
        _step(abi.encodeWithSignature("shl(uint8)", uint8(255)), true, abi.encode(uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968)), "shl 255");
        _step(abi.encodeWithSignature("shlSum(uint256,uint8)", uint256(7), uint8(9)), true, abi.encode(uint256(519)), "shlSum");
        _step(abi.encodeWithSignature("shlSum(uint256,uint8)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint8(8)), false, _panic(0x11), "shlSum overflow");
        _step(abi.encodeWithSignature("shlNarrowCast(uint8)", uint8(9)), true, abi.encode(uint256(0)), "shlNarrowCast 9");
        _step(abi.encodeWithSignature("shlNarrowCast(uint8)", uint8(7)), true, abi.encode(uint256(128)), "shlNarrowCast 7");
        _step(abi.encodeWithSignature("shrLiteral(uint8)", uint8(1)), true, abi.encode(uint256(127)), "shrLiteral");
        _step(abi.encodeWithSignature("viaModifier(uint8)", uint8(18)), true, abi.encode(uint256(1000000000000000000)), "viaModifier 18");
        _step(abi.encodeWithSignature("viaModifier(uint8)", uint8(78)), false, _panic(0x11), "viaModifier 78");
        _step(abi.encodeWithSignature("lastScale()"), true, abi.encode(uint256(1000000000000000000)), "lastScale");
    }
}
