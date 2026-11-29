// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Two libraries each declare `struct Set`. Inside each library the
/// unqualified name `Set` is that library's own struct; the field `data`
/// exists in both but with different types (a mapping in one, a static array
/// in the other), so resolving to the wrong declaration changes the slots
/// touched.
library HashSet {
    struct Set {
        mapping(uint256 => uint256) data;
        uint256 size;
    }

    function put(Set storage self, uint256 k, uint256 v) internal {
        if (self.data[k] == 0) self.size += 1;
        self.data[k] = v;
    }

    function get(Set storage self, uint256 k) internal view returns (uint256) {
        return self.data[k];
    }
}

library PackedSet {
    struct Set {
        uint256[4] data;
        mapping(uint32 => uint256) map;
    }

    function add(Set storage set, uint32 v) internal returns (bool) {
        if (set.map[v] != 0) return false;
        uint256 len = set.data[0];
        set.data[len + 1] = v;
        set.data[0] = len + 1;
        set.map[v] = len + 1;
        return true;
    }

    function at(Set storage set, uint256 i) internal view returns (uint256) {
        return set.data[i];
    }

    function contains(Set storage set, uint32 v) internal view returns (bool) {
        return set.map[v] != 0;
    }
}

contract StructScopeTarget {
    using HashSet for HashSet.Set;
    using PackedSet for PackedSet.Set;

    HashSet.Set internal hashed;
    PackedSet.Set internal packed;

    function put(uint256 k, uint256 v) external returns (uint256) {
        hashed.put(k, v);
        return hashed.size;
    }

    function get(uint256 k) external view returns (uint256) {
        return hashed.get(k);
    }

    function add(uint32 v) external returns (bool) {
        return packed.add(v);
    }

    function at(uint256 i) external view returns (uint256) {
        return packed.at(i);
    }

    function contains(uint32 v) external view returns (bool) {
        return packed.contains(v);
    }
}
