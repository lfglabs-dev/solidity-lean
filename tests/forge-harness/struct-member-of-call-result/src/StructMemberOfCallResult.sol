// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Member access on a memory struct returned by `abi.decode` or by a
/// high-level external call: `abi.decode(d, (Packet)).flag`,
/// `src.position(id).size`, `IPositions(a).position(id).owner`, including an
/// interface-declared struct, a nested struct member, a member used as a
/// named argument and inside larger expressions.
interface ITypes {
    struct Packet {
        address to;
        bool flag;
        uint256 amount;
    }
}

interface IPositions {
    struct Inner {
        uint64 lo;
        uint64 hi;
    }

    struct Position {
        address owner;
        uint256 size;
        bool open;
        Inner range;
    }

    function position(uint256 id) external view returns (Position memory);
}

contract MemberOfResultTarget is ITypes {
    struct Local {
        uint128 a;
        uint128 b;
    }

    IPositions private src;
    address private srcAddr;

    function setSource(address a) external {
        src = IPositions(a);
        srcAddr = a;
    }

    function _check(address o, bool approved) internal pure returns (bool) {
        return approved && o != address(0);
    }

    function flagOf(bytes calldata d) external pure returns (bool) {
        return abi.decode(d, (Packet)).flag;
    }

    function amountPlus(bytes calldata d) external pure returns (uint256) {
        return abi.decode(d, (Packet)).amount + 1;
    }

    function toOf(bytes memory d) external pure returns (address) {
        return abi.decode(d, (ITypes.Packet)).to;
    }

    function namedArg(bytes calldata d) external pure returns (bool) {
        return _check({o: address(1), approved: abi.decode(d, (Packet)).flag});
    }

    function localB(bytes calldata d) external pure returns (uint256) {
        return abi.decode(d, (Local)).b;
    }

    function sizeOf(uint256 id) external view returns (uint256) {
        return src.position(id).size;
    }

    function ownerOf(uint256 id) external view returns (address) {
        return IPositions(srcAddr).position(id).owner;
    }

    function isOpen(uint256 id) external view returns (bool) {
        return src.position(id).open && id > 0;
    }

    function hiOf(uint256 id) external view returns (uint256) {
        return src.position(id).range.hi;
    }

    function guardedSize(uint256 id) external view returns (uint256) {
        if (id > 100) return IPositions(srcAddr).position(id).size;
        return id;
    }
}
