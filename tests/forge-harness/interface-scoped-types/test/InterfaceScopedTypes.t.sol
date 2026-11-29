// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {RegistryTarget} from "../src/InterfaceScopedTypes.sol";

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order and compares the same bytes.
contract InterfaceScopedTypesForgeTest {
    RegistryTarget private t;

    function setUp() public {
        t = new RegistryTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _panic(uint256 code) private pure returns (bytes memory) {
        return abi.encodeWithSignature("Panic(uint256)", code);
    }

    function testInterfaceScopedRegistry() public {
        _step(abi.encodeWithSignature("setMode(uint256,uint8)", uint256(1), uint8(2)), true, "", "setMode");
        _step(abi.encodeWithSignature("modeOf(uint256)", uint256(1)), true, abi.encode(uint256(2)), "modeOf 1");
        _step(abi.encodeWithSignature("isPaused(uint256)", uint256(1)), true, abi.encode(uint256(1)), "isPaused");
        _step(abi.encodeWithSignature("setMode(uint256,uint8)", uint256(1), uint8(3)), false, "", "setMode bad enum");
        _step(abi.encodeWithSignature("put((uint256,uint8,address))", uint256(7), uint8(1), address(uint160(659918))), true, "", "put");
        _step(abi.encodeWithSignature("get(uint256)", uint256(7)), true, abi.encode(uint256(7), uint256(1), uint256(659918)), "get");
        _step(abi.encodeWithSignature("modeOf(uint256)", uint256(7)), true, abi.encode(uint256(1)), "modeOf 7");
        _step(abi.encodeWithSignature("put((uint256,uint8,address))", uint256(8), uint8(5), address(uint160(0))), false, "", "put bad enum");
        _step(abi.encodeWithSignature("get(uint256)", uint256(8)), true, abi.encode(uint256(0), uint256(0), uint256(0)), "get 8");
        _step(abi.encodeWithSignature("rankOf(uint8)", uint8(2)), true, abi.encode(uint256(20)), "rankOf 2");
        _step(abi.encodeWithSignature("rankOf(uint8)", uint8(3)), false, _panic(0x21), "rankOf 3");
    }

    function testInheritedInterfaceLevels() public {
        _step(abi.encodeWithSignature("level()"), true, abi.encode(uint256(0)), "level 0");
        _step(abi.encodeWithSignature("setLevel(uint8)", uint8(2)), true, "", "setLevel 2");
        _step(abi.encodeWithSignature("level()"), true, abi.encode(uint256(2)), "level 2");
        _step(abi.encodeWithSignature("bumpLevel()"), false, _panic(0x21), "bumpLevel overflow");
        _step(abi.encodeWithSignature("setLevel(uint8)", uint8(0)), true, "", "setLevel 0");
        _step(abi.encodeWithSignature("bumpLevel()"), true, abi.encode(uint256(1)), "bumpLevel");
        _step(abi.encodeWithSignature("level()"), true, abi.encode(uint256(1)), "level 1");
        _step(abi.encodeWithSignature("setLevel(uint8)", uint8(3)), false, "", "setLevel bad enum");
    }
}
