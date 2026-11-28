// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {EncodeCallBuiltinMemberNamesTarget, IToken} from "../src/EncodeCallBuiltinMemberNames.sol";

/// Each step checks success and the exact returndata bytes; the Lean witness
/// replays the same calldata and compares the same bytes.
contract EncodeCallBuiltinMemberNamesForgeTest {
    EncodeCallBuiltinMemberNamesTarget private t = new EncodeCallBuiltinMemberNamesTarget();
    IToken private constant TOKEN = IToken(address(0x7070));
    address private constant TO = address(0xB0B);
    address private constant FROM = address(0xA11CE);

    function _step(bytes memory cd, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _bytes(bytes memory payload) private pure returns (bytes memory) {
        return abi.encode(payload);
    }

    function testBuiltinNamedMembers() public {
        _step(abi.encodeCall(t.encodeTransfer, (TOKEN, TO, 5)),
            _bytes(abi.encodeWithSelector(bytes4(keccak256("transfer(address,uint256)")), TO, uint256(5))),
            "transfer");
        _step(abi.encodeCall(t.encodeTransferByType, (TO, 6)),
            _bytes(abi.encodeWithSelector(bytes4(keccak256("transfer(address,uint256)")), TO, uint256(6))),
            "transfer by type");
        _step(abi.encodeCall(t.encodeTransferFrom, (TOKEN, FROM, TO, 7)),
            _bytes(abi.encodeWithSelector(bytes4(keccak256("transferFrom(address,address,uint256)")), FROM, TO, uint256(7))),
            "transferFrom");
        _step(abi.encodeCall(t.encodeSend, (TOKEN, TO, 8)),
            _bytes(abi.encodeWithSelector(bytes4(keccak256("send(address,uint256)")), TO, uint256(8))),
            "send");
        _step(abi.encodeCall(t.encodeCallMember, (TOKEN, 9)),
            _bytes(abi.encodeWithSelector(bytes4(keccak256("call(uint256)")), uint256(9))),
            "call");
        _step(abi.encodeCall(t.transferSelector, (TOKEN)),
            abi.encode(bytes4(keccak256("transfer(address,uint256)"))),
            "selector");
    }
}
