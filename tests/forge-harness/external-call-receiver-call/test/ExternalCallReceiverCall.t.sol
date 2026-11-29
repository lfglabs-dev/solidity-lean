// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {ReceiverCallTarget} from "../src/ExternalCallReceiverCall.sol";

contract OracleMock {
    uint256 public pings;
    uint256 public lastPing;

    function ping(uint256 v) external {
        if (v == 113) revert("no");
        pings += 1;
        lastPing = v;
    }

    function peek(uint256 v) external pure returns (uint256) {
        return 2 * v + 1;
    }

    function quote(uint256 v) external payable returns (uint256) {
        return v + 7;
    }
}

contract AuthorityMock {
    address public lastCaller;
    bytes public lastData;

    function consumeScheduledOp(address caller, bytes calldata data) external {
        lastCaller = caller;
        lastData = data;
    }
}

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (fail-closed on any other call), and compares the
/// same bytes.
contract ExternalCallReceiverCallForgeTest {
    ReceiverCallTarget private t;
    OracleMock private oracle;
    OracleMock private spare;
    AuthorityMock private auth;

    function setUp() public {
        t = new ReceiverCallTarget();
        oracle = new OracleMock();
        spare = new OracleMock();
        auth = new AuthorityMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testReceiverCalls() public {
        _step(abi.encodeWithSignature("setOracle(address,address)", address(oracle), address(spare)), true, "", "setOracle");
        _step(abi.encodeWithSignature("setAuthority(address)", address(auth)), true, "", "setAuthority");
        _step(abi.encodeWithSignature("pingPrivate(uint256)", uint256(7)), true, abi.encode(uint256(7)), "pingPrivate skip");
        _step(abi.encodeWithSignature("pingPrivate(uint256)", uint256(150)), true, abi.encode(uint256(150)), "pingPrivate");
        _step(abi.encodeWithSignature("pingPrivate(uint256)", uint256(113)), false, abi.encodeWithSignature("Error(string)", "no"), "pingPrivate revert");
        _step(abi.encodeWithSignature("pingPublic(uint256)", uint256(5)), true, "", "pingPublic");
        _step(abi.encodeWithSignature("pingTyped(uint256)", uint256(6)), true, "", "pingTyped");
        _step(abi.encodeWithSignature("peekPrivate(uint256)", uint256(10)), true, abi.encode(uint256(21)), "peekPrivate");
        _step(abi.encodeWithSignature("peekSum(uint256)", uint256(10)), true, abi.encode(uint256(52)), "peekSum");
        _step(abi.encodeWithSignature("peekTyped(uint256)", uint256(4)), true, abi.encode(uint256(9)), "peekTyped");
        require(oracle.pings() == 3 && oracle.lastPing() == 6, "pings");
    }

    function testReceiverEvaluationOrder() public {
        _step(abi.encodeWithSignature("setOracle(address,address)", address(oracle), address(spare)), true, "", "setOracle");
        _step(abi.encodeWithSignature("setAuthority(address)", address(auth)), true, "", "setAuthority");
        _step(abi.encodeWithSignature("orderTarget(uint256)", uint256(9)), true, abi.encode(uint256(12)), "orderTarget");
        _step(abi.encodeWithSignature("orderValue(uint256)", uint256(9)), true, abi.encode(uint256(132016)), "orderValue");
        _step(abi.encodeWithSignature("trace()"), true, abi.encode(uint256(132)), "trace");
        _step(abi.encodeWithSignature("orderStateReceiver(uint256)", uint256(8)), true, abi.encode(uint256(4)), "orderStateReceiver");
        _step(abi.encodeWithSignature("guarded(uint256)", uint256(5)), true, abi.encode(uint256(6)), "guarded");
        _step(abi.encodeWithSignature("consuming()"), true, abi.encode(uint256(0)), "consuming");
        require(oracle.pings() == 2 && oracle.lastPing() == 8, "receiver read first");
        require(spare.pings() == 0, "spare untouched");
        require(auth.lastCaller() == address(this), "caller");
        require(keccak256(auth.lastData()) == keccak256(abi.encodeWithSignature("guarded(uint256)", uint256(5))), "data");
    }
}
