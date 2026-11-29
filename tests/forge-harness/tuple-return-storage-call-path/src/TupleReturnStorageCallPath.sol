// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A tuple `return` whose component CONTAINS (as a call argument or an
/// operand) a member read on an internal call returning a storage struct
/// that holds a mapping: `return (Calc.ceilDiv(d, 10 ** _market(s, i).decimals), ok);`.
/// The struct cannot be copied out of storage, so the call result must stay
/// a storage pointer.
library Calc {
    function ceilDiv(uint256 a, uint256 b) internal pure returns (uint256) {
        if (b == 0) revert("div");
        return a == 0 ? 0 : (a - 1) / b + 1;
    }
}

contract TuplePathTarget {
    struct Market {
        mapping(address => uint256) positions;
        uint72 index;
        uint8 decimals;
        uint104 total;
    }

    mapping(uint256 => mapping(uint256 => Market)) internal markets;
    uint256 public reads;

    function _market(uint256 setId, uint256 id) internal returns (Market storage) {
        reads += 1;
        return markets[setId][id];
    }

    function setMarket(uint256 setId, uint256 id, uint8 decimals, uint104 total, uint72 index) external {
        Market storage m = markets[setId][id];
        m.decimals = decimals;
        m.total = total;
        m.index = index;
        m.positions[msg.sender] = total;
    }

    function scaled(uint256 setId, uint256 id, uint256 d, bool ok) external returns (uint256, bool) {
        return (Calc.ceilDiv(d, 10 ** _market({setId: setId, id: id}).decimals), ok);
    }

    function mixed(uint256 setId, uint256 id, uint256 d) external returns (uint256, uint72, uint256) {
        return (d + _market(setId, id).total * 2, _market(setId, id).index, reads);
    }

    function position(uint256 setId, uint256 id) external returns (uint256, uint256) {
        return (Calc.ceilDiv(_market(setId, id).positions[msg.sender], 3), reads);
    }
}
