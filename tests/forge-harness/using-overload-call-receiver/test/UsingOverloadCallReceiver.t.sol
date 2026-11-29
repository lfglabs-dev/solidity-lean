// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {OverloadReceiverTarget} from "../src/UsingOverloadCallReceiver.sol";

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order (no external calls).
contract UsingOverloadCallReceiverForgeTest {
    OverloadReceiverTarget private t;

    function setUp() public {
        t = new OverloadReceiverTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testOverloadReceiver() public {
        bytes32 k = bytes32(type(uint256).max - 0xfe);
        uint256 full = uint256(k);
        uint256 low = uint160(full);
        _step(abi.encodeWithSignature("reads(bytes32)", k), true, abi.encode(low, full), "reads");
        _step(abi.encodeWithSignature("readWide(bytes32)", k), true, abi.encode(full), "readWide");
        _step(abi.encodeWithSignature("qualified(bytes32)", k), true, abi.encode(full, uint256(1)), "qualified");
        _step(abi.encodeWithSignature("chained(bytes32)", k), true, abi.encode(full, low, uint256(2)), "chained");
        _step(abi.encodeWithSignature("locals(bytes32)", k), true, abi.encode(low, full), "locals");
    }
}
