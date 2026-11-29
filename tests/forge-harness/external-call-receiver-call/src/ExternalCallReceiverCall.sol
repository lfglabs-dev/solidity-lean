// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// High-level external calls whose RECEIVER expression contains an internal
/// call: `IOracle(_oracle()).ping(v)`, `_typed().peek(v)`, and the
/// OpenZeppelin `AccessManaged._checkCanCall` shape
/// `IAuthority(authority()).consumeScheduledOp(caller, data)`. solc evaluates
/// the receiver, then the call options, then the arguments; `trace` records
/// that order through internal calls with side effects.
interface IOracle {
    function ping(uint256 v) external;
    function peek(uint256 v) external view returns (uint256);
    function quote(uint256 v) external payable returns (uint256);
}

interface IAuthority {
    function consumeScheduledOp(address caller, bytes calldata data) external;
}

contract ReceiverCallTarget {
    struct Config {
        address authority;
        bool consuming;
    }

    address private oracleAddr;
    address private spareAddr;
    IOracle private oracleTyped;
    Config private config;
    uint256 public trace;

    function setOracle(address a, address spare) external {
        oracleAddr = a;
        spareAddr = spare;
        oracleTyped = IOracle(a);
    }

    function setAuthority(address a) external {
        config.authority = a;
    }

    function _oracle() private view returns (address) {
        return oracleAddr;
    }

    function oracle() public view returns (address) {
        return oracleAddr;
    }

    function _typed() internal view returns (IOracle) {
        return oracleTyped;
    }

    function _config() private view returns (Config storage c) {
        c = config;
    }

    function authority() public view returns (address) {
        Config storage c = _config();
        return c.authority;
    }

    function pingPrivate(uint256 v) external returns (uint256) {
        if (v > 100) IOracle(_oracle()).ping(v);
        return v;
    }

    function pingPublic(uint256 v) external {
        IOracle(oracle()).ping(v);
    }

    function pingTyped(uint256 v) external {
        _typed().ping(v);
    }

    function peekPrivate(uint256 v) external view returns (uint256) {
        return IOracle(_oracle()).peek(v);
    }

    function peekSum(uint256 v) external view returns (uint256) {
        return v + IOracle(_oracle()).peek(v) * 2;
    }

    function peekTyped(uint256 v) external view returns (uint256) {
        uint256 r = _typed().peek(v);
        return r;
    }

    function _tracedTarget() internal returns (address) {
        trace = trace * 10 + 1;
        return oracleAddr;
    }

    function _tracedArg(uint256 v) internal returns (uint256) {
        trace = trace * 10 + 2;
        return v;
    }

    function _tracedValue() internal returns (uint256) {
        trace = trace * 10 + 3;
        return 0;
    }

    function _swapOracle(uint256 v) internal returns (uint256) {
        trace = trace * 10 + 4;
        oracleTyped = IOracle(spareAddr);
        return v;
    }

    function orderTarget(uint256 v) external returns (uint256) {
        trace = 0;
        IOracle(_tracedTarget()).ping(_tracedArg(v));
        return trace;
    }

    function orderValue(uint256 v) external returns (uint256) {
        trace = 0;
        uint256 r = IOracle(_tracedTarget()).quote{value: _tracedValue()}(_tracedArg(v));
        return trace * 1000 + r;
    }

    function orderStateReceiver(uint256 v) external returns (uint256) {
        trace = 0;
        oracleTyped = IOracle(oracleAddr);
        oracleTyped.ping(_swapOracle(v));
        return trace;
    }

    function _checkCanCall(address caller, bytes calldata data) internal {
        Config storage c = _config();
        c.consuming = true;
        IAuthority(authority()).consumeScheduledOp(caller, data);
        c.consuming = false;
    }

    function guarded(uint256 v) external returns (uint256) {
        _checkCanCall(msg.sender, msg.data);
        return v + 1;
    }

    function consuming() external view returns (bool) {
        return config.consuming;
    }
}
