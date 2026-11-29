// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Inside a library, a `using`-bound call on a member of the struct returned
/// by ANOTHER library's storage getter: `Layout.get().members.add(v)`.
library Bag {
    struct Items {
        uint256[] values;
        mapping(uint256 => bool) seen;
    }

    function add(Items storage s, uint256 v) internal returns (bool) {
        if (s.seen[v]) return false;
        s.seen[v] = true;
        s.values.push(v);
        return true;
    }

    function size(Items storage s) internal view returns (uint256) {
        return s.values.length;
    }
}

library Layout {
    struct Main {
        Bag.Items members;
        uint256 count;
    }

    // keccak256("example.layout.main")
    bytes32 private constant MAIN_SLOT = 0x8e5e6b1ad6c8a7fb7d7eacb0a55d42d7e4a5d5a1c8f0b3a6d5f2e1c0b9a8f700;

    function get() internal pure returns (Main storage $) {
        assembly {
            $.slot := MAIN_SLOT
        }
    }
}

library Registry {
    using Bag for Bag.Items;

    error AlreadyRegistered(uint256 v);

    function register(uint256 v) internal {
        require(Layout.get().members.add(v), AlreadyRegistered(v));
        Layout.get().count += 1;
    }

    function tryRegister(uint256 v) internal returns (bool) {
        return Layout.get().members.add(v);
    }

    function size() internal view returns (uint256) {
        return Layout.get().members.size();
    }
}

contract GetterPathTarget {
    function register(uint256 v) external returns (uint256) {
        Registry.register(v);
        return Registry.size();
    }

    function tryRegister(uint256 v) external returns (bool, uint256) {
        bool added = Registry.tryRegister(v);
        return (added, Layout.get().count);
    }
}
