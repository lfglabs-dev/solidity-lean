// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {SlotRegistry} from "../src/Erc7201SlotVariable.sol";

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. The Lean witness replays the same calldata in the same order and
/// compares the same bytes.
contract Erc7201SlotVariableForgeTest {
    SlotRegistry private t;

    function setUp() public {
        t = new SlotRegistry();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testSteps() public {
        _step(abi.encodeWithSignature("version()"), true, abi.encode(uint256(0)), "version()");
        _step(abi.encodeWithSignature("owner()"), true, abi.encode(uint256(0)), "owner()");
        _step(abi.encodeWithSignature("initialize(address)", address(uint160(659918))), true, "", "initialize(address)");
        _step(abi.encodeWithSignature("initialize(address)", address(uint160(2827))), false, abi.encodeWithSignature("InvalidInitialization()"), "initialize(address)");
        _step(abi.encodeWithSignature("version()"), true, abi.encode(uint256(1)), "version()");
        _step(abi.encodeWithSignature("owner()"), true, abi.encode(uint256(659918)), "owner()");
        _step(abi.encodeWithSignature("plain()"), true, abi.encode(uint256(1)), "plain()");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(108904022758810753673719992590105913556127789646572562039383141376366747609600))), true, abi.encode(uint256(1)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(3143199072492325120442500317897271826370153966839104567881838828047398283366))), true, abi.encode(uint256(659918)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("upgradeTo(uint64)", uint64(3)), true, "", "upgradeTo(uint64)");
        _step(abi.encodeWithSignature("version()"), true, abi.encode(uint256(3)), "version()");
        _step(abi.encodeWithSignature("plain()"), true, abi.encode(uint256(3)), "plain()");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(108904022758810753673719992590105913556127789646572562039383141376366747609600))), true, abi.encode(uint256(3)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("upgradeTo(uint64)", uint64(2)), false, abi.encodeWithSignature("InvalidInitialization()"), "upgradeTo(uint64)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(0))), true, abi.encode(uint256(3)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("bump(bytes32,uint256)", bytes32(uint256(11)), uint256(5)), true, abi.encode(uint256(5)), "bump(bytes32,uint256)");
        _step(abi.encodeWithSignature("bump(bytes32,uint256)", bytes32(uint256(11)), uint256(7)), true, abi.encode(uint256(12)), "bump(bytes32,uint256)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(11))), true, abi.encode(uint256(12)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("bump(bytes32,uint256)", bytes32(uint256(11)), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "bump(bytes32,uint256)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(11))), true, abi.encode(uint256(12)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("flag(bytes32)", bytes32(uint256(1606938044258990275541962092341162602522202993782792835301381))), true, abi.encode(uint256(0)), "flag(bytes32)");
        _step(abi.encodeWithSignature("setFlag(bytes32,bool)", bytes32(uint256(1606938044258990275541962092341162602522202993782792835301381)), true), true, "", "setFlag(bytes32,bool)");
        _step(abi.encodeWithSignature("flag(bytes32)", bytes32(uint256(1606938044258990275541962092341162602522202993782792835301381))), true, abi.encode(uint256(1)), "flag(bytes32)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(1606938044258990275541962092341162602522202993782792835301381))), true, abi.encode(uint256(1)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("setWord(bytes32,bytes32)", bytes32(uint256(115044039587249950010538736001932588404685797116355278882978762416530910711325)), bytes32(uint256(100720434702924942364018397558880508427273416251376888068364465368051161759744))), true, "", "setWord(bytes32,bytes32)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(115044039587249950010538736001932588404685797116355278882978762416530910711325))), true, abi.encode(uint256(100720434702924942364018397558880508427273416251376888068364465368051161759744)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("setSigned(bytes32,int256)", bytes32(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), int256(-5)), true, "", "setSigned(bytes32,int256)");
        _step(abi.encodeWithSignature("signed(bytes32)", bytes32(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935))), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639931)), "signed(bytes32)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935))), true, abi.encode(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639931)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("entrySlot(uint256)", uint256(7)), true, abi.encode(uint256(72821666354658704414449006316026592587134660192175131534484900049607387507398)), "entrySlot(uint256)");
        _step(abi.encodeWithSignature("setEntry(uint256,uint128,uint128,uint256,uint256)", uint256(7), uint128(3), uint128(4), uint256(9), uint256(99)), true, "", "setEntry(uint256,uint128,uint128,uint256,uint256)");
        _step(abi.encodeWithSignature("entry(uint256,uint256)", uint256(7), uint256(9)), true, abi.encode(uint256(3), uint256(4), uint256(99)), "entry(uint256,uint256)");
        _step(abi.encodeWithSignature("entry(uint256,uint256)", uint256(7), uint256(8)), true, abi.encode(uint256(3), uint256(4), uint256(0)), "entry(uint256,uint256)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(72821666354658704414449006316026592587134660192175131534484900049607387507398))), true, abi.encode(uint256(1361129467683753853853498429727072845827)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("readUint(bytes32)", bytes32(uint256(85935694934745025299741017376933775626537141433091289986260612624113907505701))), true, abi.encode(uint256(99)), "readUint(bytes32)");
        _step(abi.encodeWithSignature("entry(uint256,uint256)", uint256(8), uint256(9)), true, abi.encode(uint256(0), uint256(0), uint256(0)), "entry(uint256,uint256)");
    }
}
