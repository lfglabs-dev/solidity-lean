// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A struct field whose type names, unqualified, a struct of the same
/// library (`struct AddressSet { Set _inner; }`), while another library
/// declares a different `struct Set` earlier in the file. The field is the
/// declaring library's `Set`, also where `AddressSet` is used from outside
/// that library.
library Slots {
    struct Set {
        uint256 head;
        uint256 tail;
    }

    function width(Set storage s) internal view returns (uint256) {
        return s.tail - s.head;
    }
}

library Members {
    struct Set {
        address[] values;
        mapping(address => uint256) positions;
    }

    struct AddressSet {
        Set _inner;
    }

    function add(AddressSet storage set, address a) internal returns (bool) {
        if (set._inner.positions[a] != 0) return false;
        set._inner.values.push(a);
        set._inner.positions[a] = set._inner.values.length;
        return true;
    }

    function length(AddressSet storage set) internal view returns (uint256) {
        return set._inner.values.length;
    }
}

library Registry {
    struct Storage {
        Members.AddressSet members;
        uint256 count;
    }

    function enable(Storage storage $, address a) internal returns (bool) {
        bool added = Members.add($.members, a);
        if (added) $.count += 1;
        return added;
    }
}

contract FieldScopeTarget {
    using Slots for Slots.Set;

    Slots.Set internal range;
    Registry.Storage internal registry;

    function setRange(uint256 head, uint256 tail) external returns (uint256) {
        range.head = head;
        range.tail = tail;
        return range.width();
    }

    function enable(address a) external returns (bool) {
        return Registry.enable(registry, a);
    }

    function stats() external view returns (uint256, uint256, address) {
        return (Members.length(registry.members), registry.count,
            registry.members._inner.values.length == 0 ? address(0) : registry.members._inner.values[0]);
    }
}
