// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {NamespacedStorageTarget} from "../src/Erc7201NamespacedStorage.sol";

interface Vm {
    function record() external;
    function accesses(address target) external returns (bytes32[] memory reads, bytes32[] memory writes);
    function load(address target, bytes32 slot) external view returns (bytes32);
}

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes, and each sequence ends by comparing the COMPLETE final
/// storage map (every slot ever written, via `vm.accesses`) against the
/// expected non-zero `(slot, value)` set. The Lean witness replays the same
/// calldata and compares the same bytes and the same storage set.
contract Erc7201NamespacedStorageForgeTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    NamespacedStorageTarget private t = new NamespacedStorageTarget();
    address private constant K1 = address(0xA1);
    address private constant K2 = address(0xB2);
    address private constant K3 = address(0xC3);
    string private constant LONG = "a label that is longer than thirty-one bytes";

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _w(uint256 v) private pure returns (bytes memory) {
        return abi.encode(v);
    }

    function _panic(uint256 code) private pure returns (bytes memory) {
        return abi.encodeWithSignature("Panic(uint256)", code);
    }

    /// Every written slot holding a non-zero word must appear in `expected`
    /// with that word, and every `expected` entry must be such a slot.
    function _checkStorage(bytes32[2][] memory expected) private {
        (, bytes32[] memory writes) = vm.accesses(address(t));
        uint256 nonzero = 0;
        for (uint256 i = 0; i < writes.length; i++) {
            bool seen = false;
            for (uint256 j = 0; j < i; j++) {
                if (writes[j] == writes[i]) seen = true;
            }
            if (seen) continue;
            bytes32 value = vm.load(address(t), writes[i]);
            if (value == bytes32(0)) continue;
            nonzero++;
            bool found = false;
            for (uint256 k = 0; k < expected.length; k++) {
                if (expected[k][0] == writes[i]) {
                    require(expected[k][1] == value, "storage value");
                    found = true;
                }
            }
            require(found, "unexpected storage slot");
        }
        require(nonzero == expected.length, "storage slot count");
    }

    /// Final non-zero storage after `testMainNamespace` (all under erc7201:example.main).
    function _mainExpected() private pure returns (bytes32[2][] memory e) {
        e = new bytes32[2][](13);
        e[0] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab500), bytes32(0x000000000000000000000000000000000000000000000000000000000000000c)];
        e[1] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab501), bytes32(0x000000000000000000000000000000000000000000000000c3deadbeeffffdff)];
        e[2] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab502), bytes32(0x0000000000000000000000000000000000000000000000040000000000000003)];
        e[3] = [bytes32(0xc073dbb8204603677eaa4d3c770f75e57e5e875a1dab880f2ebfa458f16a6fdc), bytes32(0x0000000000000001000000000000000900000000000000000000000000000069)];
        e[4] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab504), bytes32(0x0000000000000000000000000000000000000000000000000000000000000002)];
        e[5] = [bytes32(0x584fc993980b1510997d7f4fb8a4aa25474929b9cf5d3f01cfd50f1e8248d36b), bytes32(0x000000000000000000000000000000000000000000000000000000000000000b)];
        e[6] = [bytes32(0x584fc993980b1510997d7f4fb8a4aa25474929b9cf5d3f01cfd50f1e8248d36c), bytes32(0x0000000000000000000000000000000000000000000000000000000000000016)];
        e[7] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab505), bytes32(0x00000000000000000000000000000000000000000000004d0000000000000000)];
        e[8] = [bytes32(0xd340443284350d5ac05f0bf5a95a0827ca3b1132530be0c43d28642859532639), bytes32(0x0000000000000000000000000000000000000000000000000000000000000001)];
        e[9] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab507), bytes32(0x000000000000000000000000000000020000000000000000000000000000000f)];
        e[10] = [bytes32(0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab508), bytes32(0x0000000000000000000000000000000000000000000000000000000000000059)];
        e[11] = [bytes32(0x00d62e98da69c98ef8e43b4c365bd71af5c5dfebfd87d7d18c32a305dc75d02b), bytes32(0x61206c6162656c2074686174206973206c6f6e676572207468616e2074686972)];
        e[12] = [bytes32(0x00d62e98da69c98ef8e43b4c365bd71af5c5dfebfd87d7d18c32a305dc75d02c), bytes32(0x74792d6f6e652062797465730000000000000000000000000000000000000000)];
    }

    /// Final non-zero storage after `testAuxBaseAndClears`: `plain` at slot 0, the aux and base namespaces; the deleted list and the cleared long label leave nothing behind.
    function _auxExpected() private pure returns (bytes32[2][] memory e) {
        e = new bytes32[2][](7);
        e[0] = [bytes32(0x0000000000000000000000000000000000000000000000000000000000000000), bytes32(0x0000000000000000000000000000000000000000000000000000000000000009)];
        e[1] = [bytes32(0x5d90cace8407d6ad029316b012b3dd74d13178a65d28fac8b05b0a323703b900), bytes32(0x0000000000000000000000000000000000000000000000000000000000000029)];
        e[2] = [bytes32(0x41d965762f3338e180962ab80ef3f2dc10cd55d61e9f12ffd21afddf2f931203), bytes32(0x0000000000000000000000000000000000000000000000000000000000000002)];
        e[3] = [bytes32(0xbca96539ea1f6df589bec57a41eff5046ab34c2dfebb4fe1bc753859878bdb50), bytes32(0x0000000000000000000000000000000000000000000000000000000000000001)];
        e[4] = [bytes32(0xbca96539ea1f6df589bec57a41eff5046ab34c2dfebb4fe1bc753859878bdb51), bytes32(0x0000000000000000000000000000000000000000000000000000000000000002)];
        e[5] = [bytes32(0x2660457b0956f021f4bdfced65d68d57be691404dbfc3e57e1a5a4192a415200), bytes32(0x00000000000000010000000200000000000000000000000000000000000000b2)];
        e[6] = [bytes32(0x07ae91f37e949d6ba6698a943478a890b1b5e272433ab5e84477a3696ad364b2), bytes32(0x000000000000000000000000000000000000000000000000000000000000000f)];
    }

    function testMainNamespace() public {
        vm.record();
        _step(abi.encodeCall(t.total, ()), true, _w(0), "total0");
        _step(abi.encodeCall(t.addTotal, (5)), true, _w(5), "addTotal5");
        _step(abi.encodeCall(t.addTotal, (7)), true, _w(12), "addTotal7");
        _step(abi.encodeCall(t.addTotal, (type(uint256).max)), false, _panic(0x11), "addTotal overflow");
        _step(abi.encodeCall(t.total, ()), true, _w(12), "total12");
        _step(abi.encodeCall(t.setPacked, (200, -3, bytes4(0xdeadbeef), K3)), true, "", "setPacked");
        _step(abi.encodeCall(t.packed, ()), true, abi.encode(uint8(200), int16(-3), bytes4(0xdeadbeef), K3), "packed1");
        _step(abi.encodeCall(t.tinyAdd, (55)), true, "", "tinyAdd55");
        _step(abi.encodeCall(t.tinyAdd, (1)), false, _panic(0x11), "tinyAdd overflow");
        _step(abi.encodeCall(t.packed, ()), true, abi.encode(uint8(255), int16(-3), bytes4(0xdeadbeef), K3), "packed2");
        _step(abi.encodeCall(t.setPair, (3, 4)), true, "", "setPair");
        _step(abi.encodeCall(t.pairSum, ()), true, _w(7), "pairSum");
        _step(abi.encodeCall(t.setRecord, (1, 100, 9)), true, "", "setRecord1");
        _step(abi.encodeCall(t.record, (1)), true, abi.encode(uint128(100), uint64(9), true, uint64(1)), "record1");
        _step(abi.encodeCall(t.setRecord, (2, 200, 8)), true, "", "setRecord2");
        _step(abi.encodeCall(t.recordAmountAdd, (1, 5)), true, "", "recordAmountAdd");
        _step(abi.encodeCall(t.record, (1)), true, abi.encode(uint128(105), uint64(9), true, uint64(1)), "record1b");
        _step(abi.encodeCall(t.recordAmountAdd, (1, type(uint128).max)), false, _panic(0x11), "recordAmountAdd overflow");
        _step(abi.encodeCall(t.pickAmount, (1, 2, false)), true, _w(105), "pickAmount1");
        _step(abi.encodeCall(t.pickAmount, (1, 2, true)), true, _w(200), "pickAmount2");
        _step(abi.encodeCall(t.deleteRecordPair, (1)), true, "", "deleteRecordPair");
        _step(abi.encodeCall(t.record, (1)), true, abi.encode(uint128(105), uint64(9), true, uint64(0)), "record1c");
        _step(abi.encodeCall(t.deleteRecord, (2)), true, "", "deleteRecord");
        _step(abi.encodeCall(t.record, (2)), true, abi.encode(uint128(0), uint64(0), false, uint64(0)), "record2");
        _step(abi.encodeCall(t.listAt, (0)), false, _panic(0x32), "listAt oob0");
        _step(abi.encodeCall(t.push, (11)), true, "", "push11");
        _step(abi.encodeCall(t.push, (22)), true, "", "push22");
        _step(abi.encodeCall(t.push, (33)), true, "", "push33");
        _step(abi.encodeCall(t.listLength, ()), true, _w(3), "listLength3");
        _step(abi.encodeCall(t.listAt, (1)), true, _w(22), "listAt1");
        _step(abi.encodeCall(t.pop, ()), true, "", "pop");
        _step(abi.encodeCall(t.listLength, ()), true, _w(2), "listLength2");
        _step(abi.encodeCall(t.listAt, (2)), false, _panic(0x32), "listAt oob2");
        _step(abi.encodeCall(t.setFixed, (2, 77)), true, "", "setFixed");
        _step(abi.encodeCall(t.fixedAt, (2)), true, _w(77), "fixedAt");
        _step(abi.encodeCall(t.setFixed, (3, 1)), false, _panic(0x32), "setFixed oob");
        _step(abi.encodeCall(t.setFlag, (K1, 5, true)), true, "", "setFlag");
        _step(abi.encodeCall(t.flag, (K1, 5)), true, abi.encode(true), "flag5");
        _step(abi.encodeCall(t.flag, (K1, 6)), true, abi.encode(false), "flag6");
        _step(abi.encodeCall(t.bumpCounter, (10)), true, _w(10), "bump10");
        _step(abi.encodeCall(t.bumpCounter, (5)), true, _w(15), "bump5");
        _step(abi.encodeCall(t.counterInfo, ()), true, abi.encode(uint128(15), uint128(2)), "counterInfo");
        _step(abi.encodeCall(t.setLabel, ("short")), true, "", "setLabel short");
        _step(abi.encodeCall(t.label, ()), true, abi.encode("short"), "label short");
        _step(abi.encodeCall(t.setLabel, (LONG)), true, "", "setLabel long");
        _step(abi.encodeCall(t.label, ()), true, abi.encode(LONG), "label long");
        _checkStorage(_mainExpected());
    }

    function testAuxBaseAndClears() public {
        vm.record();
        _step(abi.encodeCall(t.setPlain, (9)), true, "", "setPlain");
        _step(abi.encodeCall(t.plain, ()), true, _w(9), "plain");
        _step(abi.encodeCall(t.auxSet, (41)), true, "", "auxSet");
        _step(abi.encodeCall(t.auxGet, ()), true, _w(41), "auxGet");
        _step(abi.encodeCall(t.auxPush, (7, 1)), true, "", "auxPush1");
        _step(abi.encodeCall(t.auxPush, (7, 2)), true, "", "auxPush2");
        _step(abi.encodeCall(t.auxLength, (7)), true, _w(2), "auxLength");
        _step(abi.encodeCall(t.auxAt, (7, 1)), true, _w(2), "auxAt");
        _step(abi.encodeCall(t.auxAt, (7, 2)), false, _panic(0x32), "auxAt oob");
        _step(abi.encodeCall(t.auxAt, (8, 0)), false, _panic(0x32), "auxAt other");
        _step(abi.encodeCall(t.setOwner, (K2)), true, "", "setOwner1");
        _step(abi.encodeCall(t.setOwner, (K2)), true, "", "setOwner2");
        _step(abi.encodeCall(t.baseInfo, ()), true, abi.encode(K2, uint32(2), false), "baseInfo1");
        _step(abi.encodeCall(t.pause, (true)), true, "", "pause");
        _step(abi.encodeCall(t.baseInfo, ()), true, abi.encode(K2, uint32(2), true), "baseInfo2");
        _step(abi.encodeCall(t.credit, (K1, 10)), true, "", "credit10");
        _step(abi.encodeCall(t.credit, (K1, 5)), true, "", "credit5");
        _step(abi.encodeCall(t.creditOf, (K1)), true, _w(15), "creditOf");
        _step(abi.encodeCall(t.push, (1)), true, "", "push1");
        _step(abi.encodeCall(t.push, (2)), true, "", "push2");
        _step(abi.encodeCall(t.deleteList, ()), true, "", "deleteList");
        _step(abi.encodeCall(t.listLength, ()), true, _w(0), "listLength0");
        _step(abi.encodeCall(t.setLabel, (LONG)), true, "", "setLabel long");
        _step(abi.encodeCall(t.setLabel, ("")), true, "", "setLabel empty");
        _step(abi.encodeCall(t.label, ()), true, abi.encode(""), "label empty");
        _checkStorage(_auxExpected());
    }
}
