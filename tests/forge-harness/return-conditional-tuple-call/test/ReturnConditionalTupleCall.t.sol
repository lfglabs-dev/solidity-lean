// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {ConditionalTupleTarget, IPricer} from "../src/ReturnConditionalTupleCall.sol";

contract PricerMock is IPricer {
    error Unpriced(uint256 x);

    function high(uint256 x, address o) external pure returns (uint256 v, bool ok) {
        if (x == 13) revert Unpriced(x);
        return (x * 2 + uint160(o), true);
    }

    function low(uint256 x, address o) external pure returns (uint256 v, bool ok) {
        return (x + 1 + uint160(o), false);
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (kind, callee, calldata; fail-closed on any other
/// call).
contract ReturnConditionalTupleCallForgeTest {
    ConditionalTupleTarget private t;
    PricerMock private pricer;

    function setUp() public {
        t = new ConditionalTupleTarget();
        pricer = new PricerMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testConditionalTuple() public {
        address p = address(pricer);
        address o = address(0x40);
        _step(abi.encodeWithSignature("pick(address,uint32,address,bool)", p, uint32(5), o, true), true, abi.encode(uint256(74), true), "pick high");
        _step(abi.encodeWithSignature("pick(address,uint32,address,bool)", p, uint32(5), o, false), true, abi.encode(uint256(70), false), "pick low");
        _step(abi.encodeWithSignature("pick(address,uint32,address,bool)", p, uint32(13), o, true), false, abi.encodeWithSignature("Unpriced(uint256)", uint256(13)), "pick high reverts");
        _step(abi.encodeWithSignature("pick(address,uint32,address,bool)", p, uint32(13), o, false), true, abi.encode(uint256(78), false), "pick low other branch");
        _step(abi.encodeWithSignature("internalPick(uint256,bool)", uint256(7), true), true, abi.encode(uint256(8), true), "internal first");
        _step(abi.encodeWithSignature("internalPick(uint256,bool)", uint256(7), false), true, abi.encode(uint256(21), false), "internal second");
        _step(abi.encodeWithSignature("bumps()"), true, abi.encode(uint256(10)), "bumps after internal");
        _step(abi.encodeWithSignature("nestedPick(uint256,uint8)", uint256(4), uint8(0)), true, abi.encode(uint256(5), true), "nested 0");
        _step(abi.encodeWithSignature("nestedPick(uint256,uint8)", uint256(4), uint8(1)), true, abi.encode(uint256(12), false), "nested 1");
        _step(abi.encodeWithSignature("nestedPick(uint256,uint8)", uint256(4), uint8(2)), true, abi.encode(uint256(3), true), "nested 2");
        _step(abi.encodeWithSignature("nestedPick(uint256,uint8)", uint256(0), uint8(2)), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "nested 2 underflow");
        _step(abi.encodeWithSignature("bumpPick(uint256)", uint256(9)), true, abi.encode(uint256(27), false, uint256(31)), "bump true");
        _step(abi.encodeWithSignature("bumpPick(uint256)", uint256(2)), true, abi.encode(uint256(3), true, uint256(32)), "bump false");
    }
}
