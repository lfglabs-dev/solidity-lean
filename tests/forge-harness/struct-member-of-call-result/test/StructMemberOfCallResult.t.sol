// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {MemberOfResultTarget, IPositions} from "../src/StructMemberOfCallResult.sol";

contract PositionsMock is IPositions {
    function position(uint256 id) external pure returns (Position memory p) {
        p.owner = address(uint160(id + 0x1000));
        p.size = id * 3;
        p.open = id % 2 == 1;
        p.range = Inner(uint64(id), uint64(id + 1));
    }
}

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order under scripted responders answering exactly the external calls
/// expected at each step (fail-closed on any other call), and compares the
/// same bytes.
contract StructMemberOfCallResultForgeTest {
    MemberOfResultTarget private t;
    PositionsMock private positions;

    function setUp() public {
        t = new MemberOfResultTarget();
        positions = new PositionsMock();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function testDecodedStructMembers() public {
        _step(abi.encodeWithSignature("flagOf(bytes)", abi.encode(address(uint160(161)), uint256(1), uint256(5))), true, abi.encode(uint256(1)), "flagOf");
        _step(abi.encodeWithSignature("flagOf(bytes)", abi.encode(address(uint160(161)), uint256(0), uint256(5))), true, abi.encode(uint256(0)), "flagOf false");
        _step(abi.encodeWithSignature("flagOf(bytes)", abi.encode(address(uint160(161)), uint256(2), uint256(5))), false, "", "flagOf dirty bool");
        _step(abi.encodeWithSignature("amountPlus(bytes)", abi.encode(address(uint160(161)), uint256(1), uint256(41))), true, abi.encode(uint256(42)), "amountPlus");
        _step(abi.encodeWithSignature("amountPlus(bytes)", abi.encode(address(uint160(161)), uint256(1), uint256(115792089237316195423570985008687907853269984665640564039457584007913129639935))), false, abi.encodeWithSignature("Panic(uint256)", uint256(0x11)), "amountPlus overflow");
        _step(abi.encodeWithSignature("toOf(bytes)", abi.encode(address(uint160(161)), uint256(1), uint256(5))), true, abi.encode(uint256(161)), "toOf");
        _step(abi.encodeWithSignature("namedArg(bytes)", abi.encode(address(uint160(161)), uint256(1), uint256(5))), true, abi.encode(uint256(1)), "namedArg");
        _step(abi.encodeWithSignature("namedArg(bytes)", abi.encode(address(uint160(161)), uint256(0), uint256(5))), true, abi.encode(uint256(0)), "namedArg false");
        _step(abi.encodeWithSignature("localB(bytes)", abi.encode(uint256(7), uint256(9))), true, abi.encode(uint256(9)), "localB");
    }

    function testExternalStructMembers() public {
        _step(abi.encodeWithSignature("setSource(address)", address(positions)), true, "", "setSource");
        _step(abi.encodeWithSignature("sizeOf(uint256)", uint256(7)), true, abi.encode(uint256(21)), "sizeOf");
        _step(abi.encodeWithSignature("ownerOf(uint256)", uint256(7)), true, abi.encode(uint256(4103)), "ownerOf");
        _step(abi.encodeWithSignature("isOpen(uint256)", uint256(7)), true, abi.encode(uint256(1)), "isOpen odd");
        _step(abi.encodeWithSignature("isOpen(uint256)", uint256(8)), true, abi.encode(uint256(0)), "isOpen even");
        _step(abi.encodeWithSignature("hiOf(uint256)", uint256(9)), true, abi.encode(uint256(10)), "hiOf");
        _step(abi.encodeWithSignature("guardedSize(uint256)", uint256(150)), true, abi.encode(uint256(450)), "guardedSize call");
        _step(abi.encodeWithSignature("guardedSize(uint256)", uint256(5)), true, abi.encode(uint256(5)), "guardedSize none");
    }
}
