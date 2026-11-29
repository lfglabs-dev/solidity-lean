// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {WidenTarget} from "../src/ExternalCallWidenedArgs.sol";

contract GaugeMock {
    function preview(uint256 assets) external pure returns (uint256) {
        return assets == 9 ? type(uint256).max : assets * 3;
    }

    function signedMix(int256 a, int16 b) external pure returns (int256) {
        return a * 100 + b;
    }

    function tag(bytes32 t) external pure returns (bytes32) {
        return t;
    }

    function owner(address who) external pure returns (address) {
        return who;
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (kind, callee, calldata; fail-closed on any other
/// call).
contract ExternalCallWidenedArgsForgeTest {
    WidenTarget private t;
    GaugeMock private gauge;

    function setUp() public {
        t = new WidenTarget();
        gauge = new GaugeMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testWidened() public {
        address g = address(gauge);
        _step(abi.encodeWithSignature("previewPositional(address,uint104)", g, uint104(5)), true, abi.encode(uint256(15)), "previewPositional");
        _step(abi.encodeWithSignature("previewNamed(address,uint104)", g, uint104(6)), true, abi.encode(uint256(18)), "previewNamed");
        _step(abi.encodeWithSignature("previewNarrowed(address,uint104)", g, uint104(7)), true, abi.encode(uint256(21)), "previewNarrowed");
        _step(abi.encodeWithSignature("previewNarrowed(address,uint104)", g, uint104(9)), false, abi.encodeWithSignature("Error(string)", "wide"), "previewNarrowed wide");
        _step(abi.encodeWithSignature("previewWrapped(address,uint104)", g, uint104(8)), true, abi.encode(uint256(24)), "previewWrapped");
        _step(abi.encodeWithSignature("signed(address,int8,int8)", g, int8(-3), int8(-7)), true, abi.encode(int256(-307)), "signed");
        _step(abi.encodeWithSignature("tagged(address,bytes4)", g, bytes4(0xdeadbeef)), true, abi.encode(bytes32(bytes4(0xdeadbeef))), "tagged");
        _step(abi.encodeWithSignature("owned(address)", g), true, abi.encode(address(this)), "owned");
    }
}
