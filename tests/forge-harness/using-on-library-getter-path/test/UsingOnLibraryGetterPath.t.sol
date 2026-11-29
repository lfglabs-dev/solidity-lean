// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {GetterPathTarget, Registry} from "../src/UsingOnLibraryGetterPath.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract UsingOnLibraryGetterPathForgeTest {
    GetterPathTarget private t;

    function setUp() public {
        t = new GetterPathTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testGetterPath() public {
        _step(abi.encodeWithSignature("register(uint256)", uint256(5)), true, abi.encode(uint256(1)), "register");
        _step(abi.encodeWithSignature("register(uint256)", uint256(6)), true, abi.encode(uint256(2)), "register 2");
        _step(abi.encodeWithSignature("register(uint256)", uint256(5)), false, abi.encodeWithSelector(Registry.AlreadyRegistered.selector, uint256(5)), "register dup");
        _step(abi.encodeWithSignature("tryRegister(uint256)", uint256(7)), true, abi.encode(true, uint256(2)), "tryRegister");
        _step(abi.encodeWithSignature("tryRegister(uint256)", uint256(7)), true, abi.encode(false, uint256(2)), "tryRegister dup");
    }
}
