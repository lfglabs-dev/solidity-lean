// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Two file-level user-defined value types declared one after the other are
/// distinct types: no implicit conversion between them.
type Narrow is bytes32;
type Wide is bytes32;

contract AdjacentValueTypes {
    function f(bytes32 k) external pure returns (bytes32) {
        Wide n = Narrow.wrap(k);
        return Wide.unwrap(n);
    }
}
