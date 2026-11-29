// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {ConditionalCallTarget} from "../src/ConditionalExternalCall.sol";

contract QuotesMock {
    uint256 public bumps;
    uint256 public reads;

    function a() external pure returns (uint256) {
        return 11;
    }

    function b() external pure returns (uint256) {
        return 22;
    }

    function pa() external pure returns (uint256, bool) {
        return (33, true);
    }

    function pb() external pure returns (uint256, bool) {
        return (44, false);
    }

    function bump() external returns (uint256) {
        bumps += 1;
        return bumps;
    }
}

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external call of
/// the taken branch (fail-closed on any other call), and compares the same
/// bytes.
contract ConditionalExternalCallForgeTest {
    ConditionalCallTarget private t;
    QuotesMock private quotes;

    function setUp() public {
        t = new ConditionalCallTarget();
        quotes = new QuotesMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testScalarConditionalCalls() public {
        _step(abi.encodeWithSignature("setQuotes(address)", address(quotes)), true, "", "setQuotes");
        _step(abi.encodeWithSignature("pick(bool)", true), true, abi.encode(uint256(11)), "pick true");
        _step(abi.encodeWithSignature("pick(bool)", false), true, abi.encode(uint256(22)), "pick false");
        _step(abi.encodeWithSignature("pickLocal(uint256)", uint256(250)), true, abi.encode(uint256(11)), "pickLocal a");
        _step(abi.encodeWithSignature("pickLocal(uint256)", uint256(150)), true, abi.encode(uint256(22)), "pickLocal b");
        _step(abi.encodeWithSignature("pickLocal(uint256)", uint256(50)), true, abi.encode(uint256(50)), "pickLocal none");
        _step(abi.encodeWithSignature("pickSum(bool,uint256)", true, uint256(5)), true, abi.encode(uint256(16)), "pickSum true");
        _step(abi.encodeWithSignature("pickSum(bool,uint256)", false, uint256(5)), true, abi.encode(uint256(27)), "pickSum false");
        _step(abi.encodeWithSignature("pickAssign(bool)", false), true, abi.encode(uint256(22)), "pickAssign");
        _step(abi.encodeWithSignature("pickDecl(bool)", true), true, abi.encode(uint256(22)), "pickDecl");
        _step(abi.encodeWithSignature("pickMixed(bool,uint256)", true, uint256(9)), true, abi.encode(uint256(11)), "pickMixed call");
        _step(abi.encodeWithSignature("pickMixed(bool,uint256)", false, uint256(9)), true, abi.encode(uint256(9)), "pickMixed value");
        _step(abi.encodeWithSignature("pickNested(uint256)", uint256(25)), true, abi.encode(uint256(11)), "pickNested a");
        _step(abi.encodeWithSignature("pickNested(uint256)", uint256(15)), true, abi.encode(uint256(22)), "pickNested b");
        _step(abi.encodeWithSignature("pickNested(uint256)", uint256(5)), true, abi.encode(uint256(5)), "pickNested none");
    }

    function testTupleConditionalCalls() public {
        _step(abi.encodeWithSignature("setQuotes(address)", address(quotes)), true, "", "setQuotes");
        _step(abi.encodeWithSignature("pickTuple(bool)", true), true, abi.encode(uint256(33), uint256(1)), "pickTuple true");
        _step(abi.encodeWithSignature("pickTuple(bool)", false), true, abi.encode(uint256(44), uint256(0)), "pickTuple false");
        _step(abi.encodeWithSignature("pickTupleDecl(bool)", true), true, abi.encode(uint256(33)), "pickTupleDecl true");
        _step(abi.encodeWithSignature("pickTupleDecl(bool)", false), true, abi.encode(uint256(0)), "pickTupleDecl false");
        _step(abi.encodeWithSignature("pickTupleHole(bool)", false), true, abi.encode(uint256(44)), "pickTupleHole");
        _step(abi.encodeWithSignature("pickState(bool)", false), true, abi.encode(uint256(0)), "pickState none");
        _step(abi.encodeWithSignature("pickState(bool)", true), true, abi.encode(uint256(1)), "pickState bump");
        _step(abi.encodeWithSignature("pickState(bool)", true), true, abi.encode(uint256(2)), "pickState bump 2");
        require(quotes.bumps() == 2, "only the taken branch calls");
    }
}
