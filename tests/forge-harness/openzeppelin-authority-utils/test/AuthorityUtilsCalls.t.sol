// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {GateKeeper} from "../src/AuthorityUtilsCalls.sol";

interface Vm {
    function etch(address target, bytes calldata code) external;
}

/// An authority whose `canCall` answers by `mode`: 0 (true, 0), 1 (false, 5),
/// 2 (false, 0), 3 the words (2, 7), 4 (false, 2^32), 5 one word 1,
/// 6 nothing, 7 revert Nope(7), 8 three words (1, 9, 5), 9 (false, 2^32 - 1).
contract ModeAuthority {
    uint256 public mode;

    function setMode(uint256 m) external {
        mode = m;
    }

    fallback() external {
        uint256 m = mode;
        if (m == 0) assembly { mstore(0, 1) mstore(32, 0) return(0, 64) }
        if (m == 1) assembly { mstore(0, 0) mstore(32, 5) return(0, 64) }
        if (m == 2) assembly { mstore(0, 0) mstore(32, 0) return(0, 64) }
        if (m == 3) assembly { mstore(0, 2) mstore(32, 7) return(0, 64) }
        if (m == 4) assembly { mstore(0, 0) mstore(32, shl(32, 1)) return(0, 64) }
        if (m == 5) assembly { mstore(0, 1) return(0, 32) }
        if (m == 6) assembly { return(0, 0) }
        if (m == 7) {
            bytes memory e = abi.encodeWithSignature("Nope(uint256)", uint256(7));
            assembly { revert(add(e, 32), mload(e)) }
        }
        if (m == 8) assembly { mstore(0, 1) mstore(32, 9) mstore(64, 5) return(0, 96) }
        if (m == 9) assembly { mstore(0, 0) mstore(32, 0xffffffff) return(0, 64) }
    }
}

/// One ordered sequence; every step checks success and the exact returndata
/// bytes. Mode authorities live at 0x3000 + mode; 0x2002 has no code. The Lean
/// witness replays the same calldata in the same order under scripted
/// responders answering exactly the authority staticcall each step makes (fail-closed
/// on any other call), and compares the same bytes.
contract AuthorityUtilsCallsForgeTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    GateKeeper private t;

    function setUp() public {
        t = new GateKeeper();
        for (uint256 m = 0; m < 10; m++) {
            address at = address(uint160(0x3000 + m));
            vm.etch(at, type(ModeAuthority).runtimeCode);
            ModeAuthority(at).setMode(m);
        }
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testAuthoritySteps() public {
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12288)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12288)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12289)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(5)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12289)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1005)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12290)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12290)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), false, abi.encodeWithSignature("Denied(uint32)", uint32(0)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12291)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1), uint256(7)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12291)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12292)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12292)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), false, abi.encodeWithSignature("Denied(uint32)", uint32(0)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12293)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12293)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12294)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12294)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), false, abi.encodeWithSignature("Denied(uint32)", uint32(0)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12295)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12295)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), false, abi.encodeWithSignature("Denied(uint32)", uint32(0)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12296)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1), uint256(9)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12296)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(1)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(12297)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(4294967295)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(12297)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(4294968295)), "gate(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("query(address,address,address,bytes4)", address(uint160(8194)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), true, abi.encode(uint256(0), uint256(0)), "query(address,address,address,bytes4)");
        _step(abi.encodeWithSignature("gate(address,address,address,bytes4)", address(uint160(8194)), address(uint160(659918)), address(uint160(8005351)), bytes4(uint32(305419896))), false, abi.encodeWithSignature("Denied(uint32)", uint32(0)), "gate(address,address,address,bytes4)");
    }
}
