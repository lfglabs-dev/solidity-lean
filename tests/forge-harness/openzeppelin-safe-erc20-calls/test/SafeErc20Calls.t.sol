// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {PaymentRouter} from "../src/SafeErc20Calls.sol";

interface Vm {
    function etch(address target, bytes calldata code) external;
}

/// A token whose every call (transfer, transferFrom, approve) answers by
/// `mode`: 0 true, 1 nothing, 2 false, 3 revert Nope(7), 4 31 zero bytes,
/// 5 two words (1, 99), 6 the word 2, 7 empty revert, 8 the single byte 0x01,
/// 9 true iff the last argument is 0.
contract ModeToken {
    uint256 public mode;

    function setMode(uint256 m) external {
        mode = m;
    }

    fallback() external {
        uint256 m = mode;
        if (m == 0) assembly { mstore(0, 1) return(0, 32) }
        if (m == 1) assembly { return(0, 0) }
        if (m == 2) assembly { mstore(0, 0) return(0, 32) }
        if (m == 3) {
            bytes memory e = abi.encodeWithSignature("Nope(uint256)", uint256(7));
            assembly { revert(add(e, 32), mload(e)) }
        }
        if (m == 4) assembly { mstore(0, 0) return(0, 31) }
        if (m == 5) assembly { mstore(0, 1) mstore(32, 99) return(0, 64) }
        if (m == 6) assembly { mstore(0, 2) return(0, 32) }
        if (m == 7) assembly { revert(0, 0) }
        if (m == 8) assembly { mstore8(0, 1) return(0, 1) }
        if (m == 9) assembly {
            let v := calldataload(sub(calldatasize(), 32))
            mstore(0, iszero(v))
            return(0, 32)
        }
    }
}

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. Mode tokens live at 0x1000 + mode; 0x2002 has no code. The Lean
/// witness replays the same calldata in the same order under scripted
/// responders answering exactly the token calls each step makes (fail-closed
/// on any other call), and compares the same bytes.
contract SafeErc20CallsForgeTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    PaymentRouter private t;

    function setUp() public {
        t = new PaymentRouter();
        for (uint256 m = 0; m < 10; m++) {
            address at = address(uint160(0x1000 + m));
            vm.etch(at, type(ModeToken).runtimeCode);
            ModeToken(at).setMode(m);
        }
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testSafeErc20Steps() public {
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4096)), address(uint160(48879)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4096)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4096)), address(uint160(4294967296)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4096)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4097)), address(uint160(48879)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4097)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4097)), address(uint160(4294967296)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4097)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4098)), address(uint160(48879)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001002", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4098)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4098)), address(uint160(4294967296)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001002", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4098)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4099)), address(uint160(48879)), uint256(5)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4099)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4099)), address(uint160(4294967296)), uint256(5)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4099)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4100)), address(uint160(48879)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001004", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4100)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4100)), address(uint160(4294967296)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4100)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4101)), address(uint160(48879)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4101)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4101)), address(uint160(4294967296)), uint256(5)), true, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4101)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4102)), address(uint160(48879)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001006", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4102)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4102)), address(uint160(4294967296)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001006", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4102)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4103)), address(uint160(48879)), uint256(5)), false, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4103)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4103)), address(uint160(4294967296)), uint256(5)), false, "", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4103)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4104)), address(uint160(48879)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001008", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4104)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(4104)), address(uint160(4294967296)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001008", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(4104)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(8194)), address(uint160(48879)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000002002", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(8194)), address(uint160(48879)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pay(address,address,uint256)", address(uint160(8194)), address(uint160(4294967296)), uint256(5)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000002002", "pay(address,address,uint256)");
        _step(abi.encodeWithSignature("tryPay(address,address,uint256)", address(uint160(8194)), address(uint160(4294967296)), uint256(5)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPay(address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4096)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4096)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4096)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4096)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4097)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4097)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4097)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4097)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4098)), address(uint160(3840)), address(uint160(48879)), uint256(9)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001002", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4098)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4098)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001002", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4098)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4099)), address(uint160(3840)), address(uint160(48879)), uint256(9)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4099)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4099)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4099)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4100)), address(uint160(3840)), address(uint160(48879)), uint256(9)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001004", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4100)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4100)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4100)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000001", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4103)), address(uint160(3840)), address(uint160(48879)), uint256(9)), false, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4103)), address(uint160(3840)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("pull(address,address,address,uint256)", address(uint160(4103)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), false, "", "pull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("tryPull(address,address,address,uint256)", address(uint160(4103)), address(uint160(4294967296)), address(uint160(48879)), uint256(9)), true, hex"0000000000000000000000000000000000000000000000000000000000000000", "tryPull(address,address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4096)), address(uint160(51966)), uint256(0)), true, "", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4096)), address(uint160(51966)), uint256(77)), true, "", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4097)), address(uint160(51966)), uint256(0)), true, "", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4097)), address(uint160(51966)), uint256(77)), true, "", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4098)), address(uint160(51966)), uint256(0)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001002", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4098)), address(uint160(51966)), uint256(77)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001002", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4099)), address(uint160(51966)), uint256(0)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4099)), address(uint160(51966)), uint256(77)), false, hex"63a2a81f0000000000000000000000000000000000000000000000000000000000000007", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4105)), address(uint160(51966)), uint256(0)), true, "", "approveExact(address,address,uint256)");
        _step(abi.encodeWithSignature("approveExact(address,address,uint256)", address(uint160(4105)), address(uint160(51966)), uint256(77)), false, hex"5274afe70000000000000000000000000000000000000000000000000000000000001009", "approveExact(address,address,uint256)");
    }
}
