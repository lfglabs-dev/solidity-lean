// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {BaseConversionTarget, IDerived, IMiddle} from "../src/LocalBaseInterfaceConversion.sol";

contract DerivedMock is IDerived {
    uint256 private immutable k;

    constructor(uint256 k_) {
        k = k_;
    }

    function value() external view returns (uint256) {
        return k;
    }

    function middle() external view returns (uint256) {
        return k * 10;
    }

    function derived() external view returns (uint256) {
        return k * 100;
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (kind, callee, calldata; fail-closed on any other
/// call).
contract LocalBaseInterfaceConversionForgeTest {
    BaseConversionTarget private t;
    DerivedMock private d;
    DerivedMock private m;

    function setUp() public {
        t = new BaseConversionTarget();
        d = new DerivedMock(3);
        m = new DerivedMock(5);
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testBaseConversion() public {
        _step(abi.encodeWithSignature("setStored(address,address)", address(d), address(m)), true, "", "set");
        _step(abi.encodeWithSignature("fromState()"), true, abi.encode(uint256(3), address(d)), "fromState");
        _step(abi.encodeWithSignature("fromParam(address)", address(m)), true, abi.encode(uint256(55)), "fromParam");
        _step(abi.encodeWithSignature("fromCall()"), true, abi.encode(address(d)), "fromCall");
        _step(abi.encodeWithSignature("pick(bool)", true), true, abi.encode(address(d)), "pick first");
        _step(abi.encodeWithSignature("pick(bool)", false), true, abi.encode(address(m)), "pick second");
    }
}
