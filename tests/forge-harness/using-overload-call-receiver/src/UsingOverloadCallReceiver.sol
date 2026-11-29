// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A using-for function overloaded on two user-defined value types over the
/// same underlying type, attached to a CALL RESULT receiver:
/// `k.asWide().read()` must pick `read(Wide)`, not the first overload
/// `read(Narrow)`; also through a library-qualified call, a chain of two
/// attached calls, and beside the local-receiver form.
type Narrow is bytes32;
type Wide is bytes32;

library Views {
    function asNarrow(bytes32 k) internal pure returns (Narrow) {
        return Narrow.wrap(k);
    }

    function asWide(bytes32 k) internal pure returns (Wide) {
        return Wide.wrap(k);
    }

    function read(Narrow n) internal pure returns (uint256) {
        return uint160(uint256(Narrow.unwrap(n)));
    }

    function read(Wide w) internal pure returns (uint256) {
        return uint256(Wide.unwrap(w));
    }

    function tag(Narrow) internal pure returns (uint256) {
        return 1;
    }

    function tag(Wide) internal pure returns (uint256) {
        return 2;
    }

    function flip(Narrow n) internal pure returns (Wide) {
        return Wide.wrap(Narrow.unwrap(n));
    }

    function flip(Wide w) internal pure returns (Narrow) {
        return Narrow.wrap(Wide.unwrap(w));
    }
}

contract OverloadReceiverTarget {
    using Views for bytes32;
    using Views for Narrow;
    using Views for Wide;

    function reads(bytes32 k) external pure returns (uint256, uint256) {
        return (k.asNarrow().read(), k.asWide().read());
    }

    function readWide(bytes32 k) external pure returns (uint256) {
        return k.asWide().read();
    }

    function qualified(bytes32 k) external pure returns (uint256, uint256) {
        return (Views.asWide(k).read(), Views.asNarrow(k).tag());
    }

    function chained(bytes32 k) external pure returns (uint256, uint256, uint256) {
        return (k.asNarrow().flip().read(), k.asWide().flip().read(), k.asWide().flip().flip().tag());
    }

    function locals(bytes32 k) external pure returns (uint256, uint256) {
        Narrow n = k.asNarrow();
        Wide w = k.asWide();
        return (n.read(), w.read());
    }
}
