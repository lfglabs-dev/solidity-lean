// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// High-level external calls used as statements, their return values
/// discarded: `v.redeem({shares: s, receiver: r, owner: address(this)});`.
/// solc still ABI-decodes the declared returns (too-short return data
/// reverts) and, since the callee declares return values, performs no
/// code-size check before the call.
interface IPoolBase {
    function redeem(uint256 shares, address receiver, address owner) external returns (uint256);
    function quote(uint256 v) external returns (uint256, bytes memory);
}

interface IPool is IPoolBase {
    function touch(uint256 v) external;
}

contract DiscardTarget {
    IPool internal pool;
    uint256 public steps;

    function setPool(IPool p) external {
        pool = p;
    }

    function redeemNamed(IPool v, address r, uint256 s) external returns (uint256) {
        v.redeem({shares: s, receiver: r, owner: address(this)});
        steps += 1;
        return steps;
    }

    function redeemState(uint256 s) external returns (uint256) {
        pool.redeem(s, msg.sender, msg.sender);
        steps += 1;
        return steps;
    }

    function redeemLocal(uint256 s) external returns (uint256) {
        IPool local = pool;
        local.redeem(s, address(this), msg.sender);
        steps += 1;
        return steps;
    }

    function redeemAt(address a, uint256 s) external returns (uint256) {
        IPool(a).redeem(s, a, a);
        steps += 1;
        return steps;
    }

    function quoteTwo(uint256 v) external returns (uint256) {
        pool.quote(v);
        pool.touch(v);
        steps += 1;
        return steps;
    }
}
