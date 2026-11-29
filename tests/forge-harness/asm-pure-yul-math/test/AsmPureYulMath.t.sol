// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {WordMathTarget} from "../src/AsmPureYulMath.sol";

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. The Lean witness replays the same calldata in the same order and
/// compares the same bytes.
contract AsmPureYulMathForgeTest {
    WordMathTarget private t;

    function setUp() public {
        t = new WordMathTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testPureYulSteps() public {
        _step(abi.encodeWithSignature("toUintOf(bool)", false), true, abi.encode(uint256(0)), "toUintOf(bool)");
        _step(abi.encodeWithSignature("toUintOf(bool)", true), true, abi.encode(uint256(1)), "toUintOf(bool)");
        _step(abi.encodeWithSignature("minOf(uint256,uint256)", uint256(3), uint256(9)), true, abi.encode(uint256(3)), "minOf(uint256,uint256)");
        _step(abi.encodeWithSignature("maxOf(uint256,uint256)", uint256(3), uint256(9)), true, abi.encode(uint256(9)), "maxOf(uint256,uint256)");
        _step(abi.encodeWithSignature("minOf(uint256,uint256)", uint256(9), uint256(3)), true, abi.encode(uint256(3)), "minOf(uint256,uint256)");
        _step(abi.encodeWithSignature("maxOf(uint256,uint256)", uint256(9), uint256(3)), true, abi.encode(uint256(9)), "maxOf(uint256,uint256)");
        _step(abi.encodeWithSignature("minOf(uint256,uint256)", uint256(5), uint256(5)), true, abi.encode(uint256(5)), "minOf(uint256,uint256)");
        _step(abi.encodeWithSignature("maxOf(uint256,uint256)", uint256(5), uint256(5)), true, abi.encode(uint256(5)), "maxOf(uint256,uint256)");
        _step(abi.encodeWithSignature("minOf(uint256,uint256)", uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(0)), "minOf(uint256,uint256)");
        _step(abi.encodeWithSignature("maxOf(uint256,uint256)", uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "maxOf(uint256,uint256)");
        _step(abi.encodeWithSignature("ternaryOf(bool,uint256,uint256)", true, uint256(11), uint256(22)), true, abi.encode(uint256(11)), "ternaryOf(bool,uint256,uint256)");
        _step(abi.encodeWithSignature("ternaryOf(bool,uint256,uint256)", false, uint256(11), uint256(22)), true, abi.encode(uint256(22)), "ternaryOf(bool,uint256,uint256)");
        _step(abi.encodeWithSignature("ternaryOf(bool,uint256,uint256)", true, uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(0)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "ternaryOf(bool,uint256,uint256)");
        _step(abi.encodeWithSignature("tryMulOf(uint256,uint256)", uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(1), uint256(0)), "tryMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("mul512Of(uint256,uint256)", uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(0), uint256(0)), "mul512Of(uint256,uint256)");
        _step(abi.encodeWithSignature("saturatingMulOf(uint256,uint256)", uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(0)), "saturatingMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("tryMulOf(uint256,uint256)", uint256(7), uint256(6)), true, abi.encode(uint256(1), uint256(42)), "tryMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("mul512Of(uint256,uint256)", uint256(7), uint256(6)), true, abi.encode(uint256(0), uint256(42)), "mul512Of(uint256,uint256)");
        _step(abi.encodeWithSignature("saturatingMulOf(uint256,uint256)", uint256(7), uint256(6)), true, abi.encode(uint256(42)), "saturatingMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("tryMulOf(uint256,uint256)", uint256(340282366920938463463374607431768211456), uint256(340282366920938463463374607431768211456)), true, abi.encode(uint256(0), uint256(0)), "tryMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("mul512Of(uint256,uint256)", uint256(340282366920938463463374607431768211456), uint256(340282366920938463463374607431768211456)), true, abi.encode(uint256(1), uint256(0)), "mul512Of(uint256,uint256)");
        _step(abi.encodeWithSignature("saturatingMulOf(uint256,uint256)", uint256(340282366920938463463374607431768211456), uint256(340282366920938463463374607431768211456)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "saturatingMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("tryMulOf(uint256,uint256)", uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968), uint256(2)), true, abi.encode(uint256(0), uint256(0)), "tryMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("mul512Of(uint256,uint256)", uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968), uint256(2)), true, abi.encode(uint256(1), uint256(0)), "mul512Of(uint256,uint256)");
        _step(abi.encodeWithSignature("saturatingMulOf(uint256,uint256)", uint256(57896044618658097711785492504343953926634992332820282019728792003956564819968), uint256(2)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "saturatingMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("tryMulOf(uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(1)), true, abi.encode(uint256(1), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "tryMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("mul512Of(uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(1)), true, abi.encode(uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "mul512Of(uint256,uint256)");
        _step(abi.encodeWithSignature("saturatingMulOf(uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(1)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "saturatingMulOf(uint256,uint256)");
        _step(abi.encodeWithSignature("ops(uint256,uint256,uint256)", uint256(100), uint256(7), uint256(9)), true, abi.encode(uint256(14), uint256(2), uint256(8), uint256(7), uint256(51296)), "ops(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("ops(uint256,uint256,uint256)", uint256(100), uint256(0), uint256(0)), true, abi.encode(uint256(0), uint256(0), uint256(0), uint256(0), uint256(0)), "ops(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("ops(uint256,uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(255)), true, abi.encode(uint256(1), uint256(0), uint256(0), uint256(0), uint256(57896044618658097711785492504343953926634992332820282019728792003956564819969)), "ops(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("ops(uint256,uint256,uint256)", uint256(5), uint256(3), uint256(256)), true, abi.encode(uint256(1), uint256(2), uint256(8), uint256(15), uint256(4)), "ops(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("ops(uint256,uint256,uint256)", uint256(1606938044258990275541962092341162602522202993782792835301379), uint256(803469022129495137770981046170581301261101496891396417650688), uint256(300)), true, abi.encode(uint256(2), uint256(3), uint256(267), uint256(152), uint256(1606938044258990275541962092341162602522202993782792835301379)), "ops(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("ops(uint256,uint256,uint256)", uint256(1), uint256(2), uint256(0)), true, abi.encode(uint256(0), uint256(1), uint256(0), uint256(0), uint256(2)), "ops(uint256,uint256,uint256)");
        _step(abi.encodeWithSignature("arith(uint256,uint256)", uint256(1), uint256(2)), true, abi.encode(uint256(3), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(2), uint256(1)), "arith(uint256,uint256)");
        _step(abi.encodeWithSignature("arith(uint256,uint256)", uint256(2), uint256(1)), true, abi.encode(uint256(3), uint256(1), uint256(2), uint256(2)), "arith(uint256,uint256)");
        _step(abi.encodeWithSignature("arith(uint256,uint256)", uint256(4), uint256(4)), true, abi.encode(uint256(8), uint256(0), uint256(16), uint256(4)), "arith(uint256,uint256)");
        _step(abi.encodeWithSignature("arith(uint256,uint256)", uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(1), uint256(0), uint256(1)), "arith(uint256,uint256)");
        _step(abi.encodeWithSignature("arith(uint256,uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639934), uint256(0), uint256(1), uint256(4)), "arith(uint256,uint256)");
        _step(abi.encodeWithSignature("branch(uint256)", uint256(0)), true, abi.encode(uint256(0)), "branch(uint256)");
        _step(abi.encodeWithSignature("branch(uint256)", uint256(1)), true, abi.encode(uint256(8)), "branch(uint256)");
        _step(abi.encodeWithSignature("branch(uint256)", uint256(10)), true, abi.encode(uint256(8)), "branch(uint256)");
        _step(abi.encodeWithSignature("branch(uint256)", uint256(11)), true, abi.encode(uint256(30)), "branch(uint256)");
        _step(abi.encodeWithSignature("branch(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(6)), "branch(uint256)");
        _step(abi.encodeWithSignature("views(uint8,int16,address,bytes4,bool)", uint8(0), int16(0), address(uint160(0)), bytes4(uint32(0)), false), true, abi.encode(uint256(0), uint256(0), uint256(0), uint256(0), uint256(0)), "views(uint8,int16,address,bytes4,bool)");
        _step(abi.encodeWithSignature("views(uint8,int16,address,bytes4,bool)", uint8(255), int16(-1), address(uint160(12648430)), bytes4(uint32(305419896)), true), true, abi.encode(uint256(255), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(12648430), uint256(8234104107246695022420661102507966550300666591269321702959126607540084801536), uint256(1)), "views(uint8,int16,address,bytes4,bool)");
        _step(abi.encodeWithSignature("views(uint8,int16,address,bytes4,bool)", uint8(7), int16(-32768), address(uint160(1461501637330902918203684832716283019655932542975)), bytes4(uint32(4294967295)), false), true, abi.encode(uint256(7), uint256(115792089237316195423570985008687907853269984665640564039457584007913129607168), uint256(1461501637330902918203684832716283019655932542975), uint256(115792089210356248756420345214020892766250353992003419616917011526809519390720), uint256(0)), "views(uint8,int16,address,bytes4,bool)");
        _step(abi.encodeWithSignature("views(uint8,int16,address,bytes4,bool)", uint8(1), int16(32767), address(uint160(1)), bytes4(uint32(1)), true), true, abi.encode(uint256(1), uint256(32767), uint256(1), uint256(26959946667150639794667015087019630673637144422540572481103610249216), uint256(1)), "views(uint8,int16,address,bytes4,bool)");
        _step(abi.encodeWithSignature("targets(uint256)", uint256(0)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935), uint256(0), uint256(1), uint256(0)), "targets(uint256)");
        _step(abi.encodeWithSignature("targets(uint256)", uint256(5)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639930), uint256(1280), uint256(0), uint256(0)), "targets(uint256)");
        _step(abi.encodeWithSignature("targets(uint256)", uint256(6)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639929), uint256(1536), uint256(0), uint256(1)), "targets(uint256)");
        _step(abi.encodeWithSignature("targets(uint256)", uint256(99)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639836), uint256(25344), uint256(0), uint256(1)), "targets(uint256)");
        _step(abi.encodeWithSignature("targets(uint256)", uint256(100)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639835), uint256(25600), uint256(0), uint256(0)), "targets(uint256)");
        _step(abi.encodeWithSignature("targets(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(0), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639680), uint256(0), uint256(0)), "targets(uint256)");
        _step(abi.encodeWithSignature("inUnchecked(uint256)", uint256(0)), true, abi.encode(uint256(3)), "inUnchecked(uint256)");
        _step(abi.encodeWithSignature("inUnchecked(uint256)", uint256(4)), true, abi.encode(uint256(15)), "inUnchecked(uint256)");
        _step(abi.encodeWithSignature("inUnchecked(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(0)), "inUnchecked(uint256)");
        _step(abi.encodeWithSignature("letNoInit(uint256)", uint256(0)), true, abi.encode(uint256(0)), "letNoInit(uint256)");
        _step(abi.encodeWithSignature("letNoInit(uint256)", uint256(9)), true, abi.encode(uint256(9)), "letNoInit(uint256)");
        _step(abi.encodeWithSignature("letNoInit(uint256)", uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), "letNoInit(uint256)");
    }
}
