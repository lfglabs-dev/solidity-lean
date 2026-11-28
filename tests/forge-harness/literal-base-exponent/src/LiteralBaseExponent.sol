// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// `**` and `<<`/`>>` with a LITERAL left operand and a non-literal right
/// operand. solc (>= 0.7) types such an operation `uint256` (`int256` for a
/// negative literal), never at the right operand's type: `uint8 e; 10 ** e`
/// is a uint256 exponentiation, `1 << e` a uint256 shift.
contract LiteralBaseExponentTarget {
    mapping(uint256 => uint8) private digits;
    uint256 public lastScale;

    modifier scaled(uint8 d) {
        lastScale = 10 ** d;
        _;
    }

    function _decimals() internal pure returns (uint8) {
        return 18;
    }

    function precision() public pure returns (uint16) {
        return 6;
    }

    function powU8(uint8 e) external pure returns (uint256) {
        return 10 ** e;
    }

    function powU16(uint16 e) external pure returns (uint256) {
        return 10 ** e;
    }

    function powU64(uint64 e) external pure returns (uint256) {
        return 10 ** e;
    }

    function powLocal(uint256 v) external pure returns (uint256) {
        uint8 e = 6;
        return v * 10 ** e;
    }

    function scale(uint256 v, uint8 d) external pure returns (uint256) {
        return v * 10 ** d;
    }

    function scaleBind(uint256 v, uint8 d) external pure returns (uint256) {
        uint256 r = v * 10 ** d / 3;
        return r;
    }

    function setDigits(uint256 k, uint8 d) external {
        digits[k] = d;
    }

    function scaleStored(uint256 k, uint256 v) external view returns (uint256) {
        return (v * 10 ** digits[k]) / 3;
    }

    function scaleInternalCall(uint256 v) external pure returns (uint256) {
        return v * 10 ** _decimals();
    }

    function scalePublicCall(uint256 v) external pure returns (uint256) {
        return v / 10 ** precision();
    }

    function powUnchecked(uint8 e) external pure returns (uint256) {
        unchecked {
            return 10 ** e;
        }
    }

    function scaleUnchecked(uint256 v, uint8 d) external pure returns (uint256) {
        unchecked {
            return v * 10 ** d;
        }
    }

    function negPow(uint8 e) external pure returns (int256) {
        return (-10) ** e;
    }

    function negScale(int256 v, uint8 e) external pure returns (int256) {
        return v * (-2) ** e;
    }

    function folded() external pure returns (uint256, uint256, uint8) {
        uint8 small = 2 ** 7;
        return (10 ** 18, 2 ** 255, small);
    }

    function shl(uint8 e) external pure returns (uint256) {
        return 1 << e;
    }

    function shlSum(uint256 v, uint8 e) external pure returns (uint256) {
        return v + (1 << e);
    }

    function shlNarrowCast(uint8 e) external pure returns (uint8) {
        return uint8(1 << e);
    }

    function shrLiteral(uint8 e) external pure returns (uint256) {
        return 255 >> e;
    }

    function viaModifier(uint8 d) external scaled(d) returns (uint256) {
        return lastScale;
    }
}
