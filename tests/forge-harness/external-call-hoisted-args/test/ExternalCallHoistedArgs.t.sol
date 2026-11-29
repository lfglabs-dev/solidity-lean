// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {HoistedArgsTarget} from "../src/ExternalCallHoistedArgs.sol";

contract HookMock {
    uint256 public peeks;

    function check(address, uint256 amount) external pure returns (bytes32) {
        return amount == 13 ? bytes32(0) : keccak256("tag");
    }

    function peek(uint256 v) external returns (uint256) {
        peeks += 1;
        return v * 2;
    }
}

/// Ordered transaction sequence; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (fail-closed on any other call).
contract ExternalCallHoistedArgsForgeTest {
    HoistedArgsTarget private t;
    HookMock private hook;

    function setUp() public {
        t = new HoistedArgsTarget();
        hook = new HookMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testHoistedArgs() public {
        address h = address(hook);
        _step(abi.encodeWithSignature("requireCustom(address,uint256)", h, uint256(5)), true, abi.encode(uint256(1)), "requireCustom");
        _step(abi.encodeWithSignature("requireCustom(address,uint256)", h, uint256(13)), false, abi.encodeWithSelector(HoistedArgsTarget.Rejected.selector, h), "requireCustom revert");
        _step(abi.encodeWithSignature("requireCustomNamed(address,uint256)", h, uint256(5)), true, abi.encode(uint256(12)), "requireCustomNamed");
        _step(abi.encodeWithSignature("requireCustomNamed(address,uint256)", h, uint256(13)), false, abi.encodeWithSelector(HoistedArgsTarget.Rejected.selector, h), "requireCustomNamed revert");
        _step(abi.encodeWithSignature("requireTwoCalls(address,uint256)", h, uint256(6)), true, abi.encode(uint256(32)), "requireTwoCalls");
        _step(abi.encodeWithSignature("requireTwoCalls(address,uint256)", h, uint256(4)), false, abi.encodeWithSelector(HoistedArgsTarget.TooSmall.selector, uint256(4), uint256(10)), "requireTwoCalls revert");
        _step(abi.encodeWithSignature("argOrder(address,uint256)", h, uint256(7)), true, abi.encode(uint256(23024)), "argOrder");
        _step(abi.encodeWithSignature("ifCondition(address,uint256)", h, uint256(3)), true, abi.encode(uint256(2)), "ifCondition");
        _step(abi.encodeWithSignature("ifCondition(address,uint256)", h, uint256(2)), true, abi.encode(uint256(0)), "ifCondition false");
        require(hook.peeks() == 4, "peeks");
    }
}
