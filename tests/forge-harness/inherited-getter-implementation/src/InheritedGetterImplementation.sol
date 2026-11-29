// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Interface functions implemented by PUBLIC state variables of an
/// intermediate base: the getter overrides the function, so a contract
/// deriving from the base sees one declaration per name. Constant, immutable
/// and ordinary variables, with and without `override`, one and two levels
/// below the interface.
interface IFeeds {
    function RATE() external view returns (uint256);
    function LIMIT() external view returns (uint256);
    function cap() external view returns (uint256);
    function floor() external view returns (uint256);
    function owner() external view returns (address);
    function total() external view returns (uint256);
}

abstract contract FeedsBase is IFeeds {
    uint256 public constant RATE = 5;
    uint256 public constant override LIMIT = 9;
    uint256 public immutable cap;
    uint256 public immutable override floor;
    address public override owner;
    uint256 public total;

    constructor(uint256 c, uint256 f) {
        cap = c;
        floor = f;
        owner = address(0xA11CE);
    }
}

abstract contract FeedsMiddle is FeedsBase {
    function scaled(uint256 v) public pure returns (uint256) {
        return v * RATE;
    }
}

contract FeedsTarget is FeedsMiddle {
    constructor() FeedsBase(77, 3) {}

    function bump(uint256 v) external returns (uint256) {
        total += scaled(v);
        return total;
    }

    function summary() external view returns (uint256, uint256, uint256, uint256, uint256) {
        return (RATE, LIMIT, cap, floor, total);
    }

    function clamp(uint256 v) external view returns (uint256) {
        if (v > LIMIT * cap) return LIMIT * cap;
        if (v < floor) return floor;
        return v;
    }

    function setOwner(address o) external {
        owner = o;
    }
}
