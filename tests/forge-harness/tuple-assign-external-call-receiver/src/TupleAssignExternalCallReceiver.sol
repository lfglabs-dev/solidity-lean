// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Tuple assignment to existing targets (memory struct fields, locals) from a
/// high-level external call whose receiver is an internal or library call:
/// `(r.a, r.b) = Registry.target({id: id}).pair({x: x, o: o});`, and with an
/// internal call in an argument; the receiver is evaluated before the
/// arguments (also for a single-return call and the declaration form).
interface IPair {
    function pair(uint256 x, address o) external view returns (uint256, uint256);
    function one(uint256 x) external view returns (uint256);
}

library Registry {
    struct Layout {
        mapping(uint32 => IPair) targets;
    }

    // keccak256("example.registry.pair")
    bytes32 private constant SLOT = 0x3b8e5a1c2d4f6e7a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f00;

    function layout() internal pure returns (Layout storage $) {
        assembly {
            $.slot := SLOT
        }
    }

    function target(uint32 id) internal view returns (IPair) {
        return layout().targets[id];
    }
}

contract ReceiverCallTarget {
    struct Result {
        uint256 a;
        uint256 b;
        bool set;
    }

    uint256 public trace;

    function register(uint32 id, IPair p) external {
        Registry.layout().targets[id] = p;
    }

    function viaLibrary(uint32 id, uint32 x, address o) external view returns (Result memory r) {
        (r.a, r.b) = Registry.target({id: id}).pair({x: x, o: o});
        r.set = true;
    }

    function _pick(uint32 id) internal returns (IPair) {
        trace = trace * 10 + 1;
        return Registry.target(id);
    }

    function _arg(uint256 x) internal returns (uint256) {
        trace = trace * 10 + 2;
        return x + 1;
    }

    function viaInternal(uint32 id, uint256 x, address o) external returns (uint256 a, uint256 b, uint256 t) {
        trace = 0;
        (a, b) = _pick(id).pair(_arg(x), o);
        t = trace;
    }

    function singleInternal(uint32 id, uint256 x) external returns (uint256 v, uint256 t) {
        trace = 0;
        uint256 u = _pick(id).one(_arg(x));
        v = u;
        t = trace;
    }

    function declInternal(uint32 id, uint256 x, address o) external returns (uint256, uint256, uint256) {
        trace = 0;
        (uint256 a, uint256 b) = _pick(id).pair(_arg(x), o);
        return (a, b, trace);
    }
}
