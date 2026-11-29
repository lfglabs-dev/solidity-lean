// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {DiscardTarget, IPool} from "../src/ExternalCallDiscardReturns.sol";

contract PoolMock {
    uint256 public redeems;
    uint256 public touches;

    function redeem(uint256 shares, address, address) external returns (uint256) {
        if (shares == 13) revert("no");
        redeems += 1;
        return shares * 2;
    }

    function quote(uint256 v) external pure returns (uint256, bytes memory) {
        return (v, hex"abcd");
    }

    function touch(uint256) external {
        touches += 1;
    }
}

/// Answers every call with 31 bytes of return data: too short for a
/// `uint256` return.
contract ShortMock {
    fallback() external {
        assembly {
            mstore(0, 1)
            return(0, 31)
        }
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (fail-closed on any other call).
contract ExternalCallDiscardReturnsForgeTest {
    DiscardTarget private t;
    PoolMock private pool;
    ShortMock private short;

    function setUp() public {
        t = new DiscardTarget();
        pool = new PoolMock();
        short = new ShortMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testDiscard() public {
        address p = address(pool);
        _step(abi.encodeWithSignature("setPool(address)", p), true, "", "setPool");
        _step(abi.encodeWithSignature("redeemNamed(address,address,uint256)", p, address(0x77), uint256(5)), true, abi.encode(uint256(1)), "redeemNamed");
        _step(abi.encodeWithSignature("redeemNamed(address,address,uint256)", p, address(0x77), uint256(13)), false, abi.encodeWithSignature("Error(string)", "no"), "redeemNamed revert");
        _step(abi.encodeWithSignature("redeemState(uint256)", uint256(6)), true, abi.encode(uint256(2)), "redeemState");
        _step(abi.encodeWithSignature("redeemLocal(uint256)", uint256(7)), true, abi.encode(uint256(3)), "redeemLocal");
        _step(abi.encodeWithSignature("redeemAt(address,uint256)", address(short), uint256(8)), false, "", "short return data");
        _step(abi.encodeWithSignature("redeemAt(address,uint256)", address(0x5151), uint256(8)), false, "", "no code");
        _step(abi.encodeWithSignature("quoteTwo(uint256)", uint256(9)), true, abi.encode(uint256(4)), "quoteTwo");
        require(pool.redeems() == 3 && pool.touches() == 1, "callee effects");
    }
}
