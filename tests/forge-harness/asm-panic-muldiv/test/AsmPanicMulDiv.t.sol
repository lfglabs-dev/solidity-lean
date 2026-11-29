// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {RatioTarget} from "../src/AsmPanicMulDiv.sol";

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. The Lean witness replays the same calldata in the same order and
/// compares the same bytes.
contract AsmPanicMulDivForgeTest {
    RatioTarget private t;

    function setUp() public {
        t = new RatioTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testSteps() public {
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(6), uint256(7), uint256(4)), true, abi.encode(uint256(10)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(6), uint256(7), uint256(4)), true, abi.encode(uint256(11)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(2), uint256(3)), true, abi.encode(uint256(77194726158210796949047323339125271902179989777093709359638389338608753093290)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(2), uint256(3)), true, abi.encode(uint256(77194726158210796949047323339125271902179989777093709359638389338608753093290)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(1606938044258990275541962092341162602522202993782792835301376), uint256(1267650600228229401496703205376), uint256(1152921504606846977)), true, abi.encode(uint256(1766847064778384328050801959877029658798364865510225646253752634782515200)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(1606938044258990275541962092341162602522202993782792835301376), uint256(1267650600228229401496703205376), uint256(1152921504606846977)), true, abi.encode(uint256(1766847064778384328050801959877029658798364865510225646253752634782515201)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(12345), uint256(0), uint256(7)), true, abi.encode(uint256(0)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(12345), uint256(0), uint256(7)), true, abi.encode(uint256(0)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(5), uint256(5), uint256(0)), false, abi.encodeWithSignature("Panic(uint256)", uint256(18)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(5), uint256(5), uint256(0)), false, abi.encodeWithSignature("Panic(uint256)", uint256(18)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(1)), false, abi.encodeWithSignature("Panic(uint256)", uint256(17)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(1)), false, abi.encodeWithSignature("Panic(uint256)", uint256(17)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(340282366920938463463374607431768211456), uint256(340282366920938463463374607431768211456), uint256(2)), true, abi.encode(uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(340282366920938463463374607431768211456), uint256(340282366920938463463374607431768211456), uint256(2)), true, abi.encode(uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639934)), false, abi.encodeWithSignature("Panic(uint256)", uint256(17)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639934)), false, abi.encodeWithSignature("Panic(uint256)", uint256(17)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivOf(uint256,uint256,uint256)", uint256(3), uint256(3), uint256(1)), true, abi.encode(uint256(9)), "mulDivOf(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("mulDivUp(uint256,uint256,uint256)", uint256(3), uint256(3), uint256(1)), true, abi.encode(uint256(9)), "mulDivUp(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("panicOf(uint256)", uint256(0)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0)), "panicOf(uint256)");
        _step(abi.encodeWithSignature("panicOf(uint256)", uint256(1)), false, abi.encodeWithSignature("Panic(uint256)", uint256(1)), "panicOf(uint256)");
        _step(abi.encodeWithSignature("panicOf(uint256)", uint256(50)), false, abi.encodeWithSignature("Panic(uint256)", uint256(50)), "panicOf(uint256)");
        _step(abi.encodeWithSignature("panicOf(uint256)", uint256(153)), false, abi.encodeWithSignature("Panic(uint256)", uint256(153)), "panicOf(uint256)");
        _step(abi.encodeWithSignature("panicOf(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), false, abi.encodeWithSignature("Panic(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "panicOf(uint256)");
        _step(abi.encodeWithSignature("guarded(uint256)", uint256(0)), false, abi.encodeWithSignature("Panic(uint256)", uint256(49)), "guarded(uint256)");
        _step(abi.encodeWithSignature("guarded(uint256)", uint256(9)), true, abi.encode(uint256(8)), "guarded(uint256)");
    }
}
