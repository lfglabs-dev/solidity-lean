// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A calldata struct or array assigned straight into storage
/// (`m[k] = p;`, `s = p;`, `arr = xs;`) is copied, with its packed fields,
/// dynamic members and nested structs; a dirty narrow field reverts the copy.
contract CalldataCopyTarget {
    struct Packed {
        uint256 a;
        address b;
        uint16 c;
        bool d;
    }

    struct Inner {
        uint64 x;
        uint64 y;
    }

    struct WithArray {
        uint256 head;
        uint256[] items;
        Inner inner;
    }

    mapping(uint256 => Packed) public packedOf;
    Packed public single;
    uint256[] public list;
    mapping(uint256 => WithArray) private withArrayOf;
    uint32[3] public fixedTriple;

    function setPacked(uint256 k, Packed calldata p) external {
        packedOf[k] = p;
    }

    function setSingle(Packed calldata p) external returns (uint256, uint16) {
        single = p;
        return (single.a, single.c);
    }

    function setList(uint256[] calldata xs) external returns (uint256) {
        list = xs;
        return list.length;
    }

    function listAt(uint256 i) external view returns (uint256) {
        return list[i];
    }

    function setWithArray(uint256 k, WithArray calldata w) external returns (uint256, uint256, uint64) {
        withArrayOf[k] = w;
        WithArray storage s = withArrayOf[k];
        return (s.head, s.items.length, s.inner.y);
    }

    function withArrayItem(uint256 k, uint256 i) external view returns (uint256) {
        return withArrayOf[k].items[i];
    }

    function setInner(uint256 k, Inner calldata inner) external returns (uint64) {
        withArrayOf[k].inner = inner;
        return withArrayOf[k].inner.x;
    }

    function setTriple(uint32[3] calldata t) external returns (uint32) {
        fixedTriple = t;
        return fixedTriple[2];
    }
}
