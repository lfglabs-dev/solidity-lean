// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// `return c ? f(..) : g(..);` where both branches are calls returning several
/// values: external calls with named arguments narrower than the parameters
/// (in a library), internal calls, a nested conditional, and a condition with
/// a side effect (evaluated once, before the chosen branch only).
interface IPricer {
    function high(uint256 x, address o) external view returns (uint256 v, bool ok);
    function low(uint256 x, address o) external view returns (uint256 v, bool ok);
}

library Quote {
    function pick(IPricer p, uint32 x, address o, bool hi) internal view returns (uint256 v, bool ok) {
        return hi ? p.high({x: x, o: o}) : p.low({o: o, x: x});
    }
}

contract ConditionalTupleTarget {
    uint256 public bumps;

    function pick(IPricer p, uint32 x, address o, bool hi) external view returns (uint256, bool) {
        return Quote.pick(p, x, o, hi);
    }

    function _a(uint256 x) internal pure returns (uint256 v, bool ok) {
        return (x + 1, true);
    }

    function _b(uint256 x) internal returns (uint256 v, bool ok) {
        bumps += 10;
        return (x * 3, false);
    }

    function _c(uint256 x) internal pure returns (uint256 v, bool ok) {
        return (x - 1, x % 2 == 0);
    }

    function _bump(uint256 x) internal returns (bool) {
        bumps += 1;
        return x > 5;
    }

    function internalPick(uint256 x, bool first) external returns (uint256, bool) {
        return first ? _a(x) : _b(x);
    }

    function nestedPick(uint256 x, uint8 k) external returns (uint256, bool) {
        return k == 0 ? _a(x) : k == 1 ? _b(x) : _c(x);
    }

    function bumpPick(uint256 x) external returns (uint256, bool, uint256) {
        (uint256 v, bool ok) = _pickByBump(x);
        return (v, ok, bumps);
    }

    function _pickByBump(uint256 x) internal returns (uint256, bool) {
        return _bump(x) ? _b(x) : _a(x);
    }
}
