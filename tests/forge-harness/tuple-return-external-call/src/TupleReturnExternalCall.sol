// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Tuple returns with a high-level external call as a component. solc
/// evaluates the components left to right, then converts them to the return
/// types; a component before a call is evaluated (including a checked
/// operation's revert) before that call runs.
interface IFeed {
    function value() external view returns (uint256);
    function quote(uint256 x) external view returns (uint256);
    function flag() external view returns (bool);
    function pull() external returns (uint256);
}

contract TupleCallTarget {
    IFeed private feed;
    uint256 private counter;

    function setFeed(address a) external {
        feed = IFeed(a);
    }

    function first() external view returns (uint256, address) {
        return (feed.value(), address(feed));
    }

    function withLiteral() external view returns (uint256, uint256) {
        return (feed.value(), 4);
    }

    function localReceiver(IFeed g) external view returns (uint256, address) {
        IFeed h = g;
        return (h.value(), address(h));
    }

    function named() external view returns (uint256 v, bool f) {
        return (feed.quote(3), feed.flag());
    }

    function stateFirst(uint256 x) external view returns (uint256, uint256) {
        return (counter, feed.quote(x));
    }

    function checkedFirst(uint256 a, uint256 b) external view returns (uint256, uint256) {
        return (a - b, feed.quote(a));
    }

    function twoCalls(uint256 a, uint256 b) external view returns (uint256, uint256, uint256) {
        return (feed.quote(a), a + b, feed.quote(b));
    }

    function _bump() internal returns (uint256) {
        counter += 1;
        return counter;
    }

    function bumpThenCall() external returns (uint256, uint256) {
        return (_bump(), feed.quote(counter));
    }

    function callThenBump() external returns (uint256, uint256) {
        return (feed.quote(counter), _bump());
    }

    function stateful() external returns (uint256, uint256) {
        return (feed.pull(), counter);
    }

    function _inner(uint256 x) internal view returns (uint256, uint256) {
        return (feed.quote(x), x);
    }

    function viaInternal(uint256 x) external view returns (uint256 a, uint256 b) {
        (a, b) = _inner(x);
    }
}
