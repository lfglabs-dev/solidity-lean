// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A `using`-bound library function applied to the result of a high-level
/// external call: `uint104 s = v.preview({assets: x}).toU104();`. The
/// receiver's type is the callee's declared return type. Also inside an
/// internal library function (with the library's own `using ... for *`) on a
/// function the interface inherits.
library NarrowLib {
    error TooWide(uint256 value);

    function toU104(uint256 v) internal pure returns (uint104) {
        if (v > type(uint104).max) revert TooWide(v);
        return uint104(v);
    }

    function half(uint256 v) internal pure returns (uint256) {
        return v / 2;
    }

    function neg(int256 v) internal pure returns (int256) {
        return -v;
    }
}

interface IOracleBase {
    function preview(uint256 assets) external view returns (uint256);
}

interface IOracle is IOracleBase {
    function signed(uint256 v) external view returns (int256);
}

library OracleHandler {
    using NarrowLib for *;

    function previewNarrow(IOracle v, uint256 x) internal view returns (uint104) {
        uint104 s = v.preview({assets: x}).toU104();
        return s;
    }
}

contract UsingResultTarget {
    using NarrowLib for uint256;
    using NarrowLib for int256;
    using OracleHandler for IOracle;

    IOracle internal oracle;

    function setOracle(IOracle o) external {
        oracle = o;
    }

    function narrowNamed(IOracle v, uint256 x) external view returns (uint104) {
        uint104 s = v.preview({assets: x}).toU104();
        return s;
    }

    function narrowState(uint256 x) external view returns (uint256) {
        return oracle.preview(x).toU104() + 1;
    }

    function halfAt(address a, uint256 x) external view returns (uint256) {
        return IOracle(a).preview(x).half().half();
    }

    function viaLibrary(IOracle v, uint256 x) external view returns (uint104) {
        return v.previewNarrow(x);
    }

    function negated(uint256 x) external view returns (int256) {
        return oracle.signed(x).neg();
    }
}
