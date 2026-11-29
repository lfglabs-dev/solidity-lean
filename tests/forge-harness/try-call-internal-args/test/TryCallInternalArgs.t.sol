// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {TryHoistTarget} from "../src/TryCallInternalArgs.sol";

contract FeedMock {
    uint256 public pushes;
    address public lastWho;
    uint256 public lastAmount;

    function push(address who, uint256 amount) external {
        if (amount == 13) revert("no");
        pushes += 1;
        lastWho = who;
        lastAmount = amount;
    }

    function quote(uint256 v) external pure returns (uint256) {
        if (v == 13) revert("no");
        if (v == 14) revert();
        return v + 7;
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (fail-closed on any other call).
contract TryCallInternalArgsForgeTest {
    TryHoistTarget private t;
    FeedMock private feed;

    function setUp() public {
        t = new TryHoistTarget();
        feed = new FeedMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testTryHoist() public {
        _step(abi.encodeWithSignature("setFeed(address)", address(feed)), true, "", "setFeed");
        _step(abi.encodeWithSignature("pushNamed(uint256)", uint256(5)), true, abi.encode(uint256(123)), "pushNamed");
        _step(abi.encodeWithSignature("pushNamedSwapped(uint256)", uint256(6)), true, abi.encode(uint256(123)), "pushNamedSwapped");
        _step(abi.encodeWithSignature("pushNamed(uint256)", uint256(13)), true, abi.encode(uint256(123)), "pushNamed caught");
        _step(abi.encodeWithSignature("pushNamed(uint256)", uint256(99)), false, abi.encodeWithSignature("Error(string)", "bad arg"), "pushNamed arg revert");
        _step(abi.encodeWithSignature("pushPositional(uint256)", uint256(8)), true, abi.encode(uint256(23)), "pushPositional");
        _step(abi.encodeWithSignature("quoteReturns(uint256)", uint256(9)), true, abi.encode(uint256(13016)), "quoteReturns");
        _step(abi.encodeWithSignature("quoteReturns(uint256)", uint256(13)), true, abi.encode(uint256(13016)), "quoteReturns Error");
        _step(abi.encodeWithSignature("quoteReturns(uint256)", uint256(14)), true, abi.encode(uint256(13016)), "quoteReturns bare");
        _step(abi.encodeWithSignature("stmtSwapped(uint256)", uint256(10)), true, abi.encode(uint256(123)), "stmtSwapped");
        _step(abi.encodeWithSignature("localSwapped(uint256)", uint256(11)), true, abi.encode(uint256(23)), "localSwapped");
        _step(abi.encodeWithSignature("selfNamed(uint256)", uint256(3)), true, abi.encode(uint256(13)), "selfNamed");
        _step(abi.encodeWithSignature("caught()"), true, abi.encode(uint256(12)), "caught");
        _step(abi.encodeWithSignature("last()"), true, abi.encode(uint256(16)), "last");
        require(feed.pushes() == 6, "pushes");
        require(feed.lastWho() == address(t) && feed.lastAmount() == 4, "last push");
    }
}
