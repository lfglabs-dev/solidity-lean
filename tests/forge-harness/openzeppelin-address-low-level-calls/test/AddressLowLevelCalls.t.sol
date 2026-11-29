// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {Forwarder} from "../src/AddressLowLevelCalls.sol";

interface Vm {
    function etch(address target, bytes calldata code) external;
    function deal(address who, uint256 amount) external;
}

/// A callee answering every call by `mode`: 0 two words (1, 2), 1 nothing,
/// 2 revert Nope(7), 3 empty revert, 4 the three bytes 0xabcdef.
contract ModeCallee {
    uint256 public mode;

    function setMode(uint256 m) external {
        mode = m;
    }

    fallback() external payable {
        uint256 m = mode;
        if (m == 0) assembly { mstore(0, 1) mstore(32, 2) return(0, 64) }
        if (m == 1) assembly { return(0, 0) }
        if (m == 2) {
            bytes memory e = abi.encodeWithSignature("Nope(uint256)", uint256(7));
            assembly { revert(add(e, 32), mload(e)) }
        }
        if (m == 3) assembly { revert(0, 0) }
        if (m == 4) assembly { mstore(0, shl(232, 0xabcdef)) return(0, 3) }
    }
}

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. Mode callees live at 0x5000 + mode; 0x2002 has no code; the target holds 100 wei. The Lean
/// witness replays the same calldata in the same order under scripted
/// responders answering exactly the calls each step makes (fail-closed
/// on any other call), and compares the same bytes.
contract AddressLowLevelCallsForgeTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    Forwarder private t;

    function setUp() public {
        t = new Forwarder();
        vm.deal(address(t), 100);
        for (uint256 m = 0; m < 5; m++) {
            address at = address(uint160(0x5000 + m));
            vm.etch(at, type(ModeCallee).runtimeCode);
            ModeCallee(payable(at)).setMode(m);
        }
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testAddressSteps() public {
        _step(abi.encodeWithSignature("sizeAtEntry()"), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "sizeAtEntry()");
        _step(abi.encodeWithSignature("forwardValue(address,bytes,uint256)", address(uint160(20480)), hex"c0ffee", uint256(1000)), false, hex"cf479181000000000000000000000000000000000000000000000000000000000000006400000000000000000000000000000000000000000000000000000000000003e8", "forwardValue(address,bytes,uint256)");
        _step(abi.encodeWithSignature("pay(address,uint256)", address(uint160(8194)), uint256(1000)), false, hex"cf479181000000000000000000000000000000000000000000000000000000000000006400000000000000000000000000000000000000000000000000000000000003e8", "pay(address,uint256)");
        _step(abi.encodeWithSignature("forward(address,bytes)", address(uint160(20480)), hex"c0ffee"), true, hex"0000000000000000000000000000000000000000000000000000000000000020000000000000000000000000000000000000000000000000000000000000004000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000002", "forward(address,bytes)");
        _step(abi.encodeWithSignature("peek(address,bytes)", address(uint160(20480)), hex"c0ffee"), true, hex"0000000000000000000000000000000000000000000000000000000000000020000000000000000000000000000000000000000000000000000000000000004000000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000002", "peek(address,bytes)");
        _step(abi.encodeWithSignature("forward(address,bytes)", address(uint160(20481)), hex"c0ffee"), true, hex"00000000000000000000000000000000000000000000000000000000000000200000000000000000000000000000000000000000000000000000000000000000", "forward(address,bytes)");
        _step(abi.encodeWithSignature("peek(address,bytes)", address(uint160(20481)), hex"c0ffee"), true, hex"00000000000000000000000000000000000000000000000000000000000000200000000000000000000000000000000000000000000000000000000000000000", "peek(address,bytes)");
        _step(abi.encodeWithSignature("forward(address,bytes)", address(uint160(20482)), hex"c0ffee"), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "forward(address,bytes)");
        _step(abi.encodeWithSignature("peek(address,bytes)", address(uint160(20482)), hex"c0ffee"), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "peek(address,bytes)");
        _step(abi.encodeWithSignature("forward(address,bytes)", address(uint160(20483)), hex"c0ffee"), false, hex"d6bda275", "forward(address,bytes)");
        _step(abi.encodeWithSignature("peek(address,bytes)", address(uint160(20483)), hex"c0ffee"), false, hex"d6bda275", "peek(address,bytes)");
        _step(abi.encodeWithSignature("forward(address,bytes)", address(uint160(20484)), hex"c0ffee"), true, hex"00000000000000000000000000000000000000000000000000000000000000200000000000000000000000000000000000000000000000000000000000000003abcdef0000000000000000000000000000000000000000000000000000000000", "forward(address,bytes)");
        _step(abi.encodeWithSignature("peek(address,bytes)", address(uint160(20484)), hex"c0ffee"), true, hex"00000000000000000000000000000000000000000000000000000000000000200000000000000000000000000000000000000000000000000000000000000003abcdef0000000000000000000000000000000000000000000000000000000000", "peek(address,bytes)");
        _step(abi.encodeWithSignature("forward(address,bytes)", address(uint160(8194)), hex"c0ffee"), false, hex"9996b3150000000000000000000000000000000000000000000000000000000000002002", "forward(address,bytes)");
        _step(abi.encodeWithSignature("peek(address,bytes)", address(uint160(8194)), hex"c0ffee"), false, hex"9996b3150000000000000000000000000000000000000000000000000000000000002002", "peek(address,bytes)");
        _step(abi.encodeWithSignature("forwardValue(address,bytes,uint256)", address(uint160(20482)), hex"c0ffee", uint256(5)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "forwardValue(address,bytes,uint256)");
        _step(abi.encodeWithSignature("pay(address,uint256)", address(uint160(20482)), uint256(7)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "pay(address,uint256)");
        _step(abi.encodeWithSignature("forwardValue(address,bytes,uint256)", address(uint160(20483)), hex"c0ffee", uint256(5)), false, hex"d6bda275", "forwardValue(address,bytes,uint256)");
        _step(abi.encodeWithSignature("pay(address,uint256)", address(uint160(20483)), uint256(7)), false, hex"d6bda275", "pay(address,uint256)");
        _step(abi.encodeWithSignature("verify(address,bool,bytes)", address(uint160(20480)), true, hex"616263"), true, hex"000000000000000000000000000000000000000000000000000000000000002000000000000000000000000000000000000000000000000000000000000000036162630000000000000000000000000000000000000000000000000000000000", "verify(address,bool,bytes)");
        _step(abi.encodeWithSignature("verify(address,bool,bytes)", address(uint160(8194)), true, hex""), false, hex"9996b3150000000000000000000000000000000000000000000000000000000000002002", "verify(address,bool,bytes)");
        _step(abi.encodeWithSignature("verify(address,bool,bytes)", address(uint160(20480)), false, hex"7a7a"), false, hex"7a7a", "verify(address,bool,bytes)");
        _step(abi.encodeWithSignature("verify(address,bool,bytes)", address(uint160(20480)), false, hex""), false, hex"d6bda275", "verify(address,bool,bytes)");
        _step(abi.encodeWithSignature("verify(address,bool,bytes)", address(uint160(8194)), true, hex"78"), true, hex"000000000000000000000000000000000000000000000000000000000000002000000000000000000000000000000000000000000000000000000000000000017800000000000000000000000000000000000000000000000000000000000000", "verify(address,bool,bytes)");
        _step(abi.encodeWithSignature("sizeAfterHighLevel(address)", address(uint160(20480))), true, hex"00000000000000000000000000000000000000000000000000000000000000010000000000000000000000000000000000000000000000000000000000000040", "sizeAfterHighLevel(address)");
    }
}
