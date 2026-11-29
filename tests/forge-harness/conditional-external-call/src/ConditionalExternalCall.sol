// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Conditionals whose branches are high-level external calls, scalar
/// (`c ? q.a() : q.b()`) and tuple-valued (`(p, ok) = c ? q.pa() : q.pb()`).
/// Only the taken branch's call is performed.
interface IQuotes {
    function a() external view returns (uint256);
    function b() external view returns (uint256);
    function pa() external view returns (uint256, bool);
    function pb() external view returns (uint256, bool);
    function bump() external returns (uint256);
}

contract ConditionalCallTarget {
    IQuotes private q;
    address private qAddr;

    function setQuotes(address a) external {
        q = IQuotes(a);
        qAddr = a;
    }

    function pick(bool c) external view returns (uint256) {
        return c ? q.a() : q.b();
    }

    function pickLocal(uint256 v) external view returns (uint256) {
        if (v > 100) {
            IQuotes x = IQuotes(qAddr);
            return v > 200 ? x.a() : x.b();
        }
        return v;
    }

    function pickSum(bool c, uint256 v) external view returns (uint256) {
        return v + (c ? q.a() : q.b());
    }

    function pickAssign(bool c) external view returns (uint256 r) {
        r = c ? q.a() : q.b();
    }

    function pickDecl(bool c) external view returns (uint256) {
        uint256 r = c ? q.a() : q.b();
        return r * 2;
    }

    function pickMixed(bool c, uint256 v) external view returns (uint256) {
        return c ? q.a() : v;
    }

    function pickNested(uint256 v) external view returns (uint256) {
        return v > 10 ? (v > 20 ? q.a() : q.b()) : v;
    }

    function _pair(bool l) internal view returns (uint256 p, bool ok) {
        (p, ok) = l ? q.pa() : q.pb();
    }

    function pickTuple(bool c) external view returns (uint256, bool) {
        return _pair(c);
    }

    function pickTupleDecl(bool c) external view returns (uint256) {
        (uint256 p, bool ok) = c ? q.pa() : q.pb();
        return ok ? p : 0;
    }

    function pickTupleHole(bool c) external view returns (uint256) {
        (uint256 p, ) = c ? q.pa() : q.pb();
        return p;
    }

    function pickState(bool c) external returns (uint256) {
        return c ? q.bump() : 0;
    }
}
