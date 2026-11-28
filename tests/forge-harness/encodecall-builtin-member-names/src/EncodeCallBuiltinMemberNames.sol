// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Interface functions whose names coincide with `address` builtin members.
interface IToken {
    function transfer(address to, uint256 value) external returns (bool);
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function send(address to, uint256 value) external;
    function call(uint256 value) external returns (uint256);
}

/// `abi.encodeCall` / `.selector` on such members, through a contract-typed
/// value and through the interface type name.
contract EncodeCallBuiltinMemberNamesTarget {
    function encodeTransfer(IToken token, address to, uint256 value) external pure returns (bytes memory) {
        return abi.encodeCall(token.transfer, (to, value));
    }

    function encodeTransferByType(address to, uint256 value) external pure returns (bytes memory) {
        return abi.encodeCall(IToken.transfer, (to, value));
    }

    function encodeTransferFrom(IToken token, address from, address to, uint256 value) external pure returns (bytes memory) {
        return abi.encodeCall(token.transferFrom, (from, to, value));
    }

    function encodeSend(IToken token, address to, uint256 value) external pure returns (bytes memory) {
        return abi.encodeCall(token.send, (to, value));
    }

    function encodeCallMember(IToken token, uint256 value) external pure returns (bytes memory) {
        return abi.encodeCall(token.call, (value));
    }

    function transferSelector(IToken token) external pure returns (bytes4) {
        return token.transfer.selector;
    }
}
