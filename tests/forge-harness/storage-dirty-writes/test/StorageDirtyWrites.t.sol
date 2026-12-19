// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {StorageDirtyWritesTarget, DirtyToken} from "../src/StorageDirtyWrites.sol";

interface VmStorage {
    function store(address target, bytes32 slot, bytes32 value) external;
    function load(address target, bytes32 slot) external returns (bytes32);
}

contract StorageDirtyWritesForgeTest {
    VmStorage internal constant vm = VmStorage(address(uint160(uint256(keccak256("hevm cheat code")))));

    uint256 internal constant DIRT = 0x8182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9fa0;
    StorageDirtyWritesTarget internal target;

    function valueSlot(uint256 key, uint256 slot) internal pure returns (uint256) {
        return uint256(keccak256(abi.encode(key, slot)));
    }

    function dataSlot(uint256 slot) internal pure returns (uint256) {
        return uint256(keccak256(abi.encode(slot)));
    }

    function plant(uint256 slot, uint256 word) internal {
        vm.store(address(target), bytes32(slot), bytes32(word));
    }

    function low(uint256 bits, uint256 value) internal pure returns (uint256) {
        return (DIRT >> bits << bits) | value;
    }

    function check(bytes memory call_, uint256 slot, uint256 expected) internal {
        (bool ok,) = address(target).call(call_);
        require(ok, "unexpected revert");
        require(uint256(vm.load(address(target), bytes32(slot))) == expected, "stored word");
    }

    function check(bytes memory call_, uint256 slot, uint256 old, uint256 expected) internal {
        plant(slot, old);
        check(call_, slot, expected);
    }

    function checkPanic22(bytes memory call_, uint256 slot, uint256 old) internal {
        plant(slot, old);
        (bool ok, bytes memory ret) = address(target).call(call_);
        require(!ok, "expected revert");
        require(keccak256(ret) == keccak256(abi.encodeWithSignature("Panic(uint256)", 0x22)), "panic 0x22");
    }

    function testMappingValues() public {
        target = new StorageDirtyWritesTarget();
        check(abi.encodeCall(target.setFlag, (7, true)), valueSlot(7, 0), 256, 257);
        check(abi.encodeCall(target.setFlag, (7, false)), valueSlot(7, 0), DIRT, low(8, 0));
        check(abi.encodeCall(target.clearFlag, (7)), valueSlot(7, 0), 257, 256);
        check(abi.encodeCall(target.setSmall, (7, 5)), valueSlot(7, 1), DIRT, low(8, 5));
        check(abi.encodeCall(target.addSmall, (7, 5)), valueSlot(7, 1), 256 + 9, 256 + 14);
        check(abi.encodeCall(target.setOwner, (7, address(0xabcd))), valueSlot(7, 2), DIRT, low(160, 0xabcd));
        check(abi.encodeCall(target.setTag, (7, 0x11223344)), valueSlot(7, 3), DIRT, low(32, 0x11223344));
        check(abi.encodeCall(target.setMode, (7, StorageDirtyWritesTarget.Mode.Fast)), valueSlot(7, 4), DIRT, low(8, 2));
        check(abi.encodeCall(target.setToken, (7, DirtyToken(address(0xabcd)))), valueSlot(7, 5), DIRT, low(160, 0xabcd));
    }

    function testArrayElements() public {
        target = new StorageDirtyWritesTarget();
        plant(6, 2);
        check(abi.encodeCall(target.setAccount, (1, address(0xabcd))), dataSlot(6) + 1, DIRT, low(160, 0xabcd));
        check(abi.encodeCall(target.pushAccount, (address(0xabcd))), dataSlot(6) + 2, DIRT, low(160, 0xabcd));
        check(abi.encodeCall(target.popAccount, ()), dataSlot(6) + 2, DIRT, low(160, 0));
        check(abi.encodeCall(target.clearAccounts, ()), dataSlot(6) + 1, DIRT, 0);
        plant(7, 2);
        check(abi.encodeCall(target.setId, (1, 5)), dataSlot(7) + 1, DIRT, low(160, 5));
        check(abi.encodeCall(target.setTripleAt, (0, 5)), 8, DIRT, low(8, 5));
    }

    function testWholeArrays() public {
        target = new StorageDirtyWritesTarget();
        check(abi.encodeCall(target.setTriple, ([uint8(1), 2, 3])), 8, DIRT, 0x030201);
        check(abi.encodeCall(target.clearTriple, ()), 8, DIRT, 0);
        plant(10, 1);
        plant(9, 2);
        check(abi.encodeCall(target.shrinkFlagged, ()), dataSlot(9) + 2, DIRT, 0);
        plant(9, 2);
        // Legacy codegen, the pin here, clears only the member's lane; the IR
        // pipeline zeroes this slot.
        check(abi.encodeCall(target.popFlagged, ()), dataSlot(9) + 2, DIRT, low(8, 0));
    }

    function testByteArrayHeaders() public {
        target = new StorageDirtyWritesTarget();
        uint256 abc = (uint256(0x616263) << 232) | 6;
        checkPanic22(abi.encodeCall(target.setText, ("abc")), 11, 11);
        checkPanic22(abi.encodeCall(target.setText, ("abc")), 11, 64);
        checkPanic22(abi.encodeCall(target.setText, ("")), 11, 63);
        checkPanic22(abi.encodeCall(target.setTexts, (7, "abc")), valueSlot(7, 12), 11);
        checkPanic22(abi.encodeCall(target.setNamed, ("abc")), 13, 11);
        plant(15, 1);
        checkPanic22(abi.encodeCall(target.setName, (0, "abc")), dataSlot(15), 11);
        checkPanic22(abi.encodeCall(target.pushName, ("abc")), dataSlot(15) + 1, 11);
        // Valid old headers, short and long, are overwritten.
        check(abi.encodeCall(target.setText, ("abc")), 11, low(8, 10), abc);
        plant(dataSlot(11), DIRT);
        plant(11, 65);
        check(abi.encodeCall(target.setText, ("abc")), dataSlot(11), 0);
        check(abi.encodeCall(target.setText, ("abc")), 11, abc);
        // `push()` raises the length and leaves the new byte as it was.
        check(abi.encodeCall(target.pushEmpty, ()), 16, low(8, 10), low(8, 12));
    }
}
