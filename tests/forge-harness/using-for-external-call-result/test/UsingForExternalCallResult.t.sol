// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {UsingResultTarget, NarrowLib} from "../src/UsingForExternalCallResult.sol";

contract OracleMock {
    function preview(uint256 assets) external pure returns (uint256) {
        return assets == 7 ? type(uint256).max : assets * 3;
    }

    function signed(uint256 v) external pure returns (int256) {
        return int256(v) - 10;
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (fail-closed on any other call).
contract UsingForExternalCallResultForgeTest {
    UsingResultTarget private t;
    OracleMock private oracle;

    function setUp() public {
        t = new UsingResultTarget();
        oracle = new OracleMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testUsingOnResult() public {
        address o = address(oracle);
        _step(abi.encodeWithSignature("setOracle(address)", o), true, "", "setOracle");
        _step(abi.encodeWithSignature("narrowNamed(address,uint256)", o, uint256(5)), true, abi.encode(uint256(15)), "narrowNamed");
        _step(abi.encodeWithSignature("narrowNamed(address,uint256)", o, uint256(7)), false, abi.encodeWithSelector(NarrowLib.TooWide.selector, type(uint256).max), "narrowNamed too wide");
        _step(abi.encodeWithSignature("narrowState(uint256)", uint256(4)), true, abi.encode(uint256(13)), "narrowState");
        _step(abi.encodeWithSignature("halfAt(address,uint256)", o, uint256(8)), true, abi.encode(uint256(6)), "halfAt");
        _step(abi.encodeWithSignature("viaLibrary(address,uint256)", o, uint256(6)), true, abi.encode(uint256(18)), "viaLibrary");
        _step(abi.encodeWithSignature("viaLibrary(address,uint256)", o, uint256(7)), false, abi.encodeWithSelector(NarrowLib.TooWide.selector, type(uint256).max), "viaLibrary too wide");
        _step(abi.encodeWithSignature("negated(uint256)", uint256(3)), true, abi.encode(int256(7)), "negated");
    }
}
