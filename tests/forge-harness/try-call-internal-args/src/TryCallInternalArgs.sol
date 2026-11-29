// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// `try` statements whose external call has internal calls in its receiver
/// or arguments: `try IFeed(_feed()).push({who: _who(), amount: _amt(v)})`.
/// solc evaluates the receiver and the arguments before the call; a revert
/// while evaluating them is not caught by the `try`. Named arguments are
/// evaluated in the callee's parameter order, also outside `try`. `trace`
/// records the evaluation order through internal calls with side effects.
interface IFeed {
    function push(address who, uint256 amount) external;
    function quote(uint256 v) external returns (uint256);
}

contract TryHoistTarget {
    address private feedAddr;
    uint256 public trace;
    uint256 public last;
    uint256 public caught;

    function setFeed(address a) external {
        feedAddr = a;
    }

    function _feed() internal returns (address) {
        trace = trace * 10 + 1;
        return feedAddr;
    }

    function _who() internal returns (address) {
        trace = trace * 10 + 2;
        return msg.sender;
    }

    function _amt(uint256 v) internal returns (uint256) {
        trace = trace * 10 + 3;
        if (v == 99) revert("bad arg");
        return v;
    }

    function feed() public view returns (address) {
        return feedAddr;
    }

    function pushNamed(uint256 v) external returns (uint256) {
        trace = 0;
        try IFeed(_feed()).push({who: _who(), amount: _amt(v)}) {
            last = v;
        } catch {
            caught += 1;
        }
        return trace;
    }

    function pushNamedSwapped(uint256 v) external returns (uint256) {
        trace = 0;
        try IFeed(_feed()).push({amount: _amt(v), who: _who()}) {
            last = v;
        } catch {
            caught += 1;
        }
        return trace;
    }

    function pushPositional(uint256 v) external returns (uint256) {
        trace = 0;
        try IFeed(feed()).push(_who(), _amt(v)) {} catch {}
        return trace;
    }

    function quoteReturns(uint256 v) external returns (uint256) {
        trace = 0;
        try IFeed(_feed()).quote(_amt(v)) returns (uint256 r) {
            last = r;
        } catch Error(string memory) {
            caught += 10;
        } catch {
            caught += 1;
        }
        return trace * 1000 + last;
    }

    function stmtSwapped(uint256 v) external returns (uint256) {
        trace = 0;
        IFeed(_feed()).push({amount: _amt(v), who: _who()});
        return trace;
    }

    function localSwapped(uint256 v) external returns (uint256) {
        trace = 0;
        IFeed f = IFeed(feedAddr);
        f.push({amount: _amt(v), who: _who()});
        return trace;
    }

    function selfNamed(uint256 v) external returns (uint256) {
        trace = 0;
        try IFeed(_feed()).push({who: address(this), amount: _amt(v) + 1}) {} catch {}
        return trace;
    }
}
