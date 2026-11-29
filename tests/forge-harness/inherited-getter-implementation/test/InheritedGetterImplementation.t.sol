// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {FeedsTarget} from "../src/InheritedGetterImplementation.sol";

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order and compares the same bytes.
contract InheritedGetterImplementationForgeTest {
    FeedsTarget private t;

    function setUp() public {
        t = new FeedsTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _panic(uint256 code) private pure returns (bytes memory) {
        return abi.encodeWithSignature("Panic(uint256)", code);
    }

    function testInheritedGetters() public {
        _step(abi.encodeWithSignature("RATE()"), true, abi.encode(uint256(5)), "RATE");
        _step(abi.encodeWithSignature("LIMIT()"), true, abi.encode(uint256(9)), "LIMIT");
        _step(abi.encodeWithSignature("cap()"), true, abi.encode(uint256(77)), "cap");
        _step(abi.encodeWithSignature("floor()"), true, abi.encode(uint256(3)), "floor");
        _step(abi.encodeWithSignature("owner()"), true, abi.encode(uint256(659918)), "owner");
        _step(abi.encodeWithSignature("total()"), true, abi.encode(uint256(0)), "total 0");
        _step(abi.encodeWithSignature("summary()"), true, abi.encode(uint256(5), uint256(9), uint256(77), uint256(3), uint256(0)), "summary 0");
        _step(abi.encodeWithSignature("setOwner(address)", address(uint160(2827))), true, "", "setOwner");
        _step(abi.encodeWithSignature("owner()"), true, abi.encode(uint256(2827)), "owner 2");
    }

    function testGetterValuesInUse() public {
        _step(abi.encodeWithSignature("scaled(uint256)", uint256(4)), true, abi.encode(uint256(20)), "scaled");
        _step(abi.encodeWithSignature("bump(uint256)", uint256(4)), true, abi.encode(uint256(20)), "bump");
        _step(abi.encodeWithSignature("bump(uint256)", uint256(3)), true, abi.encode(uint256(35)), "bump 2");
        _step(abi.encodeWithSignature("total()"), true, abi.encode(uint256(35)), "total");
        _step(abi.encodeWithSignature("bump(uint256)", uint256(23158417847463239084714197001737581570653996933128112807891516801582625927987)), false, _panic(0x11), "bump overflow");
        _step(abi.encodeWithSignature("summary()"), true, abi.encode(uint256(5), uint256(9), uint256(77), uint256(3), uint256(35)), "summary");
        _step(abi.encodeWithSignature("clamp(uint256)", uint256(1000000)), true, abi.encode(uint256(693)), "clamp high");
        _step(abi.encodeWithSignature("clamp(uint256)", uint256(1)), true, abi.encode(uint256(3)), "clamp low");
        _step(abi.encodeWithSignature("clamp(uint256)", uint256(100)), true, abi.encode(uint256(100)), "clamp mid");
    }
}
