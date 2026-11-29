// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// An access path rooted at another library's storage getter, through a
/// struct whose field type names `Set`, a struct of the getter's library,
/// while an earlier library declares a different `struct Set`:
/// `_mark(Store.get().sets[setId].flags, id, bit, on)`.
type Flags is uint256;

library Ranges {
    struct Set {
        uint256 low;
        uint256 high;
    }

    function span(Set storage s) internal view returns (uint256) {
        return s.high - s.low;
    }
}

library Store {
    struct Set {
        mapping(uint32 => Flags) flags;
        uint256 marks;
    }

    struct Main {
        mapping(uint32 => Set) sets;
        Ranges.Set range;
    }

    // keccak256("example.store.main")
    bytes32 private constant MAIN_SLOT = 0x1f3c9a3d2b4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5061728394a5b6c7d00;

    function get() internal pure returns (Main storage $) {
        assembly {
            $.slot := MAIN_SLOT
        }
    }
}

library FlagBook {
    function _mark(mapping(uint32 => Flags) storage self, uint32 id, uint8 bitNo, bool on) private {
        uint256 data = Flags.unwrap(self[id]);
        uint256 bit = 1 << uint256(bitNo);
        self[id] = Flags.wrap(on ? data | bit : data & ~bit);
    }

    function mark(uint32 setId, uint32 id, uint8 bitNo, bool on) internal {
        _mark({self: Store.get().sets[setId].flags, id: id, bitNo: bitNo, on: on});
        Store.get().sets[setId].marks += 1;
    }

    function read(uint32 setId, uint32 id) internal view returns (uint256, uint256) {
        return (Flags.unwrap(Store.get().sets[setId].flags[id]), Store.get().sets[setId].marks);
    }
}

contract PathScopeTarget {
    using Ranges for Ranges.Set;

    function mark(uint32 setId, uint32 id, uint8 bitNo, bool on) external returns (uint256, uint256) {
        FlagBook.mark(setId, id, bitNo, on);
        return FlagBook.read(setId, id);
    }

    function setRange(uint256 low, uint256 high) external returns (uint256) {
        Store.get().range.low = low;
        Store.get().range.high = high;
        return Store.get().range.span();
    }
}
