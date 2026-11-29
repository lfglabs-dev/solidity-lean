// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A local of a base interface (or base contract) type initialised from a
/// value of a derived type, the implicit derived-to-base conversion:
/// `IBase b = derivedStateVar;`, from a parameter, through two levels of
/// inheritance, from a call result, and in a conditional.
interface IBase {
    function value() external view returns (uint256);
}

interface IMiddle is IBase {
    function middle() external view returns (uint256);
}

interface IDerived is IMiddle {
    function derived() external view returns (uint256);
}

contract BaseConversionTarget {
    IDerived public stored;
    IMiddle public other;

    function setStored(IDerived d, IMiddle m) external {
        stored = d;
        other = m;
    }

    function fromState() external view returns (uint256, address) {
        IBase b = stored;
        uint256 v = b.value();
        return (v, address(b));
    }

    function fromParam(IDerived d) external view returns (uint256) {
        IMiddle m = d;
        IBase b = m;
        return b.value() + m.middle();
    }

    function _get() internal view returns (IDerived) {
        return stored;
    }

    function fromCall() external view returns (address) {
        IBase b = _get();
        return address(b);
    }

    function pick(bool first) external view returns (address) {
        IBase b = first ? IBase(stored) : IBase(other);
        IMiddle m = other;
        return first ? address(b) : address(m);
    }
}
