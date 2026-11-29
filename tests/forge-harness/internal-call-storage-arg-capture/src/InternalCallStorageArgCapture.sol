// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// An internal call whose storage-pointer argument is followed by an argument
/// that is itself an internal call: `_find(set, _count(w))`. The later call
/// runs after the earlier argument is evaluated, but the callee must receive
/// the storage POINTER (writes go through it; a struct holding a mapping
/// cannot be copied at all).
library SetLib {
    struct Set {
        mapping(uint256 => uint256) data;
        uint256 size;
    }

    function _count(uint256 header) private pure returns (uint256) {
        return header & 0xff;
    }

    function _find(Set storage self, uint256 to, uint256 id) private view returns (uint256) {
        for (uint256 i = 0; i < to; ++i) {
            if (self.data[i] == id) return i;
        }
        return type(uint256).max;
    }

    function contains(Set storage self, uint256 header, uint256 id) internal view returns (bool) {
        return _find({self: self, to: _count({header: header}), id: id}) != type(uint256).max;
    }

    function add(Set storage self, uint256 id) internal {
        self.data[self.size] = id;
        self.size += 1;
    }
}

contract StorageArgTarget {
    using SetLib for SetLib.Set;

    struct Item {
        uint256 amount;
        uint256 hits;
    }

    SetLib.Set internal set;
    Item[] internal items;
    mapping(address => uint256) internal balances;
    uint256 public trace;

    function _next() internal returns (uint256) {
        trace = trace * 10 + 2;
        return trace;
    }

    function _idx() internal returns (uint256) {
        trace = trace * 10 + 1;
        return 1;
    }

    function _bump(Item storage it, uint256 v) internal {
        it.amount += v;
        it.hits += 1;
    }

    function _put(mapping(address => uint256) storage m, address k, uint256 v) internal {
        m[k] += v;
    }

    function setup() external {
        set.add(5);
        set.add(9);
        items.push(Item(1, 0));
        items.push(Item(2, 0));
    }

    function has(uint256 header, uint256 id) external view returns (bool) {
        return set.contains(header, id);
    }

    function bumpState() external returns (uint256, uint256) {
        trace = 0;
        _bump(items[0], _next());
        return (items[0].amount, items[0].hits);
    }

    function bumpIndexed() external returns (uint256, uint256, uint256) {
        trace = 0;
        _bump(items[_idx()], _next());
        return (items[1].amount, items[1].hits, trace);
    }

    function bumpLocal() external returns (uint256) {
        trace = 0;
        Item storage it = items[1];
        _bump(it, _next());
        return it.amount;
    }

    function putMapping() external returns (uint256) {
        trace = 0;
        _put(balances, msg.sender, _next());
        return balances[msg.sender];
    }
}
