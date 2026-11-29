// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A storage pointer declared from a path rooted at ANOTHER storage-pointer
/// local whose mapping key or array index is an internal call:
/// `Entry storage e = $.entries[_key()];` then written through `e`.
contract PointerCallKeyTarget {
    struct Entry {
        uint104 a;
        uint104 b;
        mapping(uint256 => uint256) inner;
    }

    struct Layout {
        uint256 head;
        mapping(address => Entry) entries;
        uint256[] list;
    }

    // keccak256("example.pointer.call.key")
    bytes32 private constant SLOT = 0x5d1f3a2b4c6e8f0a1b3c5d7e9f2a4b6c8d0e1f3a5b7c9d2e4f6a8b0c1d3e5f00;

    uint256 public trace;

    function _layout() private pure returns (Layout storage $) {
        assembly {
            $.slot := SLOT
        }
    }

    function _key() internal view returns (address) {
        return msg.sender;
    }

    function _idx(uint256 i) internal returns (uint256) {
        trace = trace * 10 + i;
        return i;
    }

    function _shift(uint104 x, int104 d) private pure returns (uint104) {
        if (d < 0) return x - uint104(-d);
        return x + uint104(d);
    }

    function setA(uint104 v) external returns (uint104) {
        Layout storage $ = _layout();
        Entry storage e = $.entries[_key()];
        e.a = v;
        return $.entries[msg.sender].a;
    }

    function adjust(int104 da, int104 db) external returns (uint104, uint104) {
        Layout storage $ = _layout();
        Entry storage e = $.entries[_key()];
        e.a = _shift({x: e.a, d: da});
        e.b = _shift({x: e.b, d: db});
        return (e.a, e.b);
    }

    function setInner(uint256 k, uint256 v) external returns (uint256, uint256) {
        trace = 0;
        Layout storage $ = _layout();
        Entry storage e = $.entries[_key()];
        e.inner[_idx(k)] = v;
        return (e.inner[k], trace);
    }

    function push(uint256 v) external returns (uint256) {
        Layout storage $ = _layout();
        $.list.push(v);
        return $.list.length;
    }

    function bumpAt(uint256 i, uint256 by) external returns (uint256, uint256) {
        trace = 0;
        Layout storage $ = _layout();
        uint256[] storage l = $.list;
        l[_idx(i)] += by;
        return (l[i], trace);
    }

    function read() external view returns (uint104, uint104) {
        Layout storage $ = _layout();
        Entry storage e = $.entries[msg.sender];
        return (e.a, e.b);
    }
}
