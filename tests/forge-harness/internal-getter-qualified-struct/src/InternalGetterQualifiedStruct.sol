// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A library's private getter, called unqualified, whose return type is
/// another library's struct written qualified (`Store.Set storage`), while
/// two other libraries declare a `struct Set` too:
/// `require(IdList.add({s: _entry({id: id}).members, v: v}), Duplicate(v));`.
library Ranges {
    struct Set {
        uint256 low;
        uint256 high;
    }
}

library IdList {
    struct Set {
        uint32[] items;
        mapping(uint32 => uint256) position;
    }

    function add(Set storage s, uint32 v) internal returns (bool) {
        if (s.position[v] != 0) return false;
        s.items.push(v);
        s.position[v] = s.items.length;
        return true;
    }

    function length(Set storage s) internal view returns (uint256) {
        return s.items.length;
    }
}

library Store {
    struct Set {
        IdList.Set members;
        uint256 count;
        Ranges.Set range;
    }

    struct Main {
        mapping(uint32 => Set) entries;
    }

    // keccak256("example.store.qualified")
    bytes32 private constant MAIN_SLOT = 0x6a1e0b3c5d7f9e8a2b4c6d8e0f1a3b5c7d9e1f2a4b6c8d0e2f4a6b8c0d2e4f00;

    function get() internal pure returns (Main storage $) {
        assembly {
            $.slot := MAIN_SLOT
        }
    }
}

library Registry {
    error Duplicate(uint32 v);

    function add(uint32 id, uint32 v) internal {
        require(IdList.add({s: _entry({id: id}).members, v: v}), Duplicate(v));
        _entry(id).count += 1;
    }

    function setRange(uint32 id, uint256 low, uint256 high) internal {
        _entry(id).range.low = low;
        _entry(id).range.high = high;
    }

    function read(uint32 id) internal view returns (uint256, uint256, uint256) {
        return (IdList.length(_entry(id).members), _entry(id).count, _entry(id).range.high - _entry(id).range.low);
    }

    function _entry(uint32 id) private view returns (Store.Set storage) {
        return Store.get().entries[id];
    }
}

contract QualifiedStructTarget {
    function add(uint32 id, uint32 v) external returns (uint256, uint256, uint256) {
        Registry.add(id, v);
        return Registry.read(id);
    }

    function setRange(uint32 id, uint256 low, uint256 high) external returns (uint256, uint256, uint256) {
        Registry.setRange(id, low, high);
        return Registry.read(id);
    }
}
