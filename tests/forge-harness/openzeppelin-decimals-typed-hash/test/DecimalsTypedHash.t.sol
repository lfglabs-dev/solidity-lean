// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {MetadataReader} from "../src/DecimalsTypedHash.sol";

interface Vm {
    function etch(address target, bytes calldata code) external;
}

/// A token whose `decimals()` answers by `mode`: 0 the word 18, 1 the word
/// 255, 2 the word 256, 3 nothing, 4 31 zero bytes, 5 a revert with the word
/// 18, 6 two words (6, 7), 7 the word 0.
contract ModeDecimals {
    uint256 public mode;

    function setMode(uint256 m) external {
        mode = m;
    }

    fallback() external {
        uint256 m = mode;
        if (m == 0) assembly { mstore(0, 18) return(0, 32) }
        if (m == 1) assembly { mstore(0, 255) return(0, 32) }
        if (m == 2) assembly { mstore(0, 256) return(0, 32) }
        if (m == 3) assembly { return(0, 0) }
        if (m == 4) assembly { mstore(0, 0) return(0, 31) }
        if (m == 5) assembly { mstore(0, 18) revert(0, 32) }
        if (m == 6) assembly { mstore(0, 6) mstore(32, 7) return(0, 64) }
        if (m == 7) assembly { mstore(0, 0) return(0, 32) }
    }
}

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. Mode tokens live at 0x4000 + mode; 0x2002 has no code. The Lean
/// witness replays the same calldata in the same order under scripted
/// responders answering exactly the decimals() staticcall each step makes (fail-closed
/// on any other call), and compares the same bytes.
contract DecimalsTypedHashForgeTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    MetadataReader private t;

    function setUp() public {
        t = new MetadataReader();
        for (uint256 m = 0; m < 8; m++) {
            address at = address(uint160(0x4000 + m));
            vm.etch(at, type(ModeDecimals).runtimeCode);
            ModeDecimals(at).setMode(m);
        }
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testDecimalsTypedHashSteps() public {
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16384))), true, abi.encode(uint256(1), uint256(18)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16384)), uint256(3)), true, abi.encode(uint256(3000000000000000000)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16385))), true, abi.encode(uint256(1), uint256(255)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16385)), uint256(3)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16386))), true, abi.encode(uint256(0), uint256(0)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16386)), uint256(3)), true, abi.encode(uint256(3)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16387))), true, abi.encode(uint256(0), uint256(0)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16387)), uint256(3)), true, abi.encode(uint256(3)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16388))), true, abi.encode(uint256(0), uint256(0)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16388)), uint256(3)), true, abi.encode(uint256(3)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16389))), true, abi.encode(uint256(0), uint256(0)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16389)), uint256(3)), true, abi.encode(uint256(3)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16390))), true, abi.encode(uint256(1), uint256(6)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16390)), uint256(3)), true, abi.encode(uint256(3000000)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(16391))), true, abi.encode(uint256(1), uint256(0)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(16391)), uint256(3)), true, abi.encode(uint256(3)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("decimalsOf(address)", address(uint160(8194))), true, abi.encode(uint256(0), uint256(0)), "decimalsOf(address)");
        _step(abi.encodeWithSignature("scaled(address,uint256)", address(uint160(8194)), uint256(3)), true, abi.encode(uint256(3)), "scaled(address,uint256)");
        _step(abi.encodeWithSignature("digest(bytes32,bytes32)", bytes32(uint256(0)), bytes32(uint256(0))), true, abi.encode(uint256(5012663179788774674242634715020422839762968816791583209322355659003944577232)), "digest(bytes32,bytes32)");
        _step(abi.encodeWithSignature("digest(bytes32,bytes32)", bytes32(uint256(1)), bytes32(uint256(2))), true, abi.encode(uint256(108969428564323735274620787104747584902591494045760586067238048222146870263518)), "digest(bytes32,bytes32)");
        _step(abi.encodeWithSignature("digest(bytes32,bytes32)", bytes32(uint256(89479720942761481168941971879089104630289866623799044501175884070252272313117)), bytes32(uint256(75297813855247550488443810285563372895806266994887235314725939209854158764450))), true, abi.encode(uint256(34599258556503105186323863973741361177195689228620830253918736029732620968277)), "digest(bytes32,bytes32)");
        _step(abi.encodeWithSignature("digest(bytes32,bytes32)", bytes32(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935)), bytes32(uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935))), true, abi.encode(uint256(92962757152805032794476519555203644842571939921070711703009782902725632290181)), "digest(bytes32,bytes32)");
    }
}
