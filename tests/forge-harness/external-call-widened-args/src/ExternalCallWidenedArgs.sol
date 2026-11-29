// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// High-level external calls whose arguments have a narrower elementary type
/// than the declared parameters: `v.preview(x)` with `x` a `uint104` for
/// `preview(uint256)`. solc converts each argument implicitly to the
/// parameter type, so the selector is that of the declared signature, the
/// words are the widened values, and a `view` callee is reached by STATICCALL.
library Narrow {
    function to104(uint256 v) internal pure returns (uint104) {
        require(v <= type(uint104).max, "wide");
        return uint104(v);
    }
}

interface IGauge {
    function preview(uint256 assets) external view returns (uint256);
    function signedMix(int256 a, int16 b) external view returns (int256);
    function tag(bytes32 t) external view returns (bytes32);
    function owner(address who) external returns (address);
}

contract WidenTarget {
    using Narrow for uint256;

    function previewPositional(IGauge g, uint104 x) external view returns (uint256) {
        return g.preview(x);
    }

    function previewNamed(IGauge g, uint104 x) external view returns (uint256) {
        uint256 r = g.preview({assets: x});
        return r;
    }

    function previewNarrowed(IGauge g, uint104 x) external view returns (uint104) {
        return g.preview({assets: x}).to104();
    }

    function previewWrapped(IGauge g, uint104 x) external view returns (uint104) {
        return Narrow.to104(g.preview(x));
    }

    function signed(IGauge g, int8 a, int8 b) external view returns (int256) {
        return g.signedMix(a, b);
    }

    function tagged(IGauge g, bytes4 t) external view returns (bytes32) {
        return g.tag(t);
    }

    function owned(IGauge g) external returns (address) {
        return g.owner(payable(msg.sender));
    }
}
