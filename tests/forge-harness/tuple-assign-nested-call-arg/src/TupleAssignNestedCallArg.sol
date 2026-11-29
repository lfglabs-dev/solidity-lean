// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Tuple assignment to existing variables from an internal (or library) call
/// whose argument is itself an internal call: `(v, ok) = f(g(x));`, including
/// a using-for call on a storage pointer that advances a memory walker, inside
/// a loop, with named arguments, and argument calls with side effects whose
/// left-to-right order is observable.
library Ring {
    struct List {
        uint32[] items;
    }

    struct Walk {
        uint256 i;
    }

    function start(List storage) internal pure returns (Walk memory c) {
        c.i = 0;
    }

    function more(List storage l, Walk memory c) internal view returns (bool) {
        return c.i < l.items.length;
    }

    function take(List storage l, Walk memory c) internal view returns (uint32 v) {
        v = l.items[c.i];
        c.i += 1;
    }
}

library Score {
    function score(uint32 id, uint32 x, bool high) internal pure returns (uint256 v, bool ok) {
        v = high ? uint256(x) * 2 + id : uint256(x) + id;
        ok = x % 2 == 0;
    }
}

contract TupleAssignTarget {
    using Ring for Ring.List;

    Ring.List private list;
    uint256 public trace;

    function push(uint32 v) external {
        list.items.push(v);
    }

    function total(uint32 id, bool high) external view returns (uint256 t, bool allOk, uint256 n) {
        allOk = true;
        uint256 v;
        bool ok;
        Ring.List storage l = list;
        Ring.Walk memory c = l.start();
        while (l.more(c)) {
            (v, ok) = Score.score({id: id, x: l.take(c), high: high});
            t += v;
            n += 1;
            if (!ok) allOk = false;
        }
    }

    function _tick(uint256 digit) internal returns (uint256) {
        trace = trace * 10 + digit;
        return digit;
    }

    function _pair(uint256 a, uint256 b) internal view returns (uint256, uint256) {
        return (a * 100 + b, trace);
    }

    function ordered() external returns (uint256 x, uint256 y) {
        trace = 0;
        (x, y) = _pair(_tick(1), _tick(2));
    }

    function nested(uint256 a) external returns (uint256 x, uint256 y) {
        trace = 0;
        (x, y) = _pair(_tick(_tick(a) + 1), 7);
    }

    function checked(uint8 a) external returns (uint256 x, uint256 y) {
        (x, y) = _pair(_narrow(a), 0);
    }

    function _narrow(uint8 a) internal pure returns (uint8) {
        return a + 200;
    }
}
