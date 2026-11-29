// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {TupleCallTarget} from "../src/TupleReturnExternalCall.sol";

contract FeedMock {
    error TooLarge(uint256 x);

    uint256 public pulls;

    function value() external pure returns (uint256) {
        return 5;
    }

    function quote(uint256 x) external pure returns (uint256) {
        if (x >= 100) revert TooLarge(x);
        return x * 10;
    }

    function flag() external pure returns (bool) {
        return true;
    }

    function pull() external returns (uint256) {
        pulls += 1;
        return 70 + pulls;
    }
}

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls made
/// (fail-closed on any other call), and compares the same bytes.
contract TupleReturnExternalCallForgeTest {
    TupleCallTarget private t;
    FeedMock private feed;

    function setUp() public {
        t = new TupleCallTarget();
        feed = new FeedMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testTupleReturnsWithCalls() public {
        address f = address(feed);
        _step(abi.encodeWithSignature("setFeed(address)", f), true, "", "setFeed");
        _step(abi.encodeWithSignature("first()"), true, abi.encode(uint256(5), f), "first");
        _step(abi.encodeWithSignature("withLiteral()"), true, abi.encode(uint256(5), uint256(4)), "withLiteral");
        _step(abi.encodeWithSignature("localReceiver(address)", f), true, abi.encode(uint256(5), f), "localReceiver");
        _step(abi.encodeWithSignature("named()"), true, abi.encode(uint256(30), true), "named");
        _step(abi.encodeWithSignature("stateFirst(uint256)", uint256(7)), true, abi.encode(uint256(0), uint256(70)), "stateFirst");
        _step(abi.encodeWithSignature("viaInternal(uint256)", uint256(9)), true, abi.encode(uint256(90), uint256(9)), "viaInternal");
        _step(abi.encodeWithSignature("viaInternal(uint256)", uint256(100)), false,
            abi.encodeWithSelector(FeedMock.TooLarge.selector, uint256(100)), "viaInternal reverts");
    }

    function testComponentOrder() public {
        address f = address(feed);
        _step(abi.encodeWithSignature("setFeed(address)", f), true, "", "setFeed");
        // a - b is evaluated (and panics) before the call, whose revert would win otherwise
        _step(abi.encodeWithSignature("checkedFirst(uint256,uint256)", uint256(150), uint256(1)), false,
            abi.encodeWithSelector(FeedMock.TooLarge.selector, uint256(150)), "checkedFirst call reverts");
        _step(abi.encodeWithSignature("checkedFirst(uint256,uint256)", uint256(150), uint256(151)), false,
            abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "checkedFirst panics first");
        _step(abi.encodeWithSignature("checkedFirst(uint256,uint256)", uint256(8), uint256(3)), true,
            abi.encode(uint256(5), uint256(80)), "checkedFirst ok");
        // two calls in source order: the first one's revert is the result
        _step(abi.encodeWithSignature("twoCalls(uint256,uint256)", uint256(2), uint256(3)), true,
            abi.encode(uint256(20), uint256(5), uint256(30)), "twoCalls ok");
        _step(abi.encodeWithSignature("twoCalls(uint256,uint256)", uint256(101), uint256(102)), false,
            abi.encodeWithSelector(FeedMock.TooLarge.selector, uint256(101)), "twoCalls first reverts first");
        _step(abi.encodeWithSignature("twoCalls(uint256,uint256)", uint256(1), uint256(type(uint256).max)), false,
            abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "twoCalls middle panics before the second call");
        // internal state write vs external call argument
        _step(abi.encodeWithSignature("bumpThenCall()"), true, abi.encode(uint256(1), uint256(10)), "bumpThenCall");
        _step(abi.encodeWithSignature("callThenBump()"), true, abi.encode(uint256(10), uint256(2)), "callThenBump");
        _step(abi.encodeWithSignature("stateFirst(uint256)", uint256(4)), true, abi.encode(uint256(2), uint256(40)), "stateFirst after bumps");
        _step(abi.encodeWithSignature("stateful()"), true, abi.encode(uint256(71), uint256(2)), "stateful 1");
        _step(abi.encodeWithSignature("stateful()"), true, abi.encode(uint256(72), uint256(2)), "stateful 2");
        require(feed.pulls() == 2, "pull performed once per call");
    }
}
