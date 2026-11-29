// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Struct and enum types declared in an interface are in the scope of every
/// contract deriving from it, so an implementation may name them unqualified
/// (`Mode`) or qualified (`IRegistry.Mode`); both denote the same type, and the
/// implementation overrides the interface function either way. The same holds
/// through an intermediate interface and an abstract base.
interface IRegistry {
    enum Mode { Off, On, Paused }

    struct Entry {
        uint256 id;
        Mode mode;
        address owner;
    }

    function setMode(uint256 id, Mode m) external;
    function put(Entry calldata e) external;
    function get(uint256 id) external view returns (Entry memory);
    function modeOf(uint256 id) external view returns (Mode);
}

interface ILevels {
    enum Level { Low, Mid, High }
}

interface ILeveled is ILevels {
    function setLevel(Level l) external;
    function level() external view returns (Level);
}

abstract contract LeveledBase is ILeveled {
    Level internal current;

    function bumpLevel() external returns (Level) {
        current = Level(uint8(current) + 1);
        return current;
    }
}

contract RegistryTarget is IRegistry, LeveledBase {
    mapping(uint256 => Entry) private entries;

    function setMode(uint256 id, Mode m) external {
        entries[id].mode = m;
    }

    function put(Entry calldata e) external {
        Entry storage slot = entries[e.id];
        slot.id = e.id;
        slot.mode = e.mode;
        slot.owner = e.owner;
    }

    function get(uint256 id) external view returns (Entry memory) {
        return entries[id];
    }

    function modeOf(uint256 id) external view returns (IRegistry.Mode) {
        return entries[id].mode;
    }

    function setLevel(Level l) external override {
        current = l;
    }

    function level() external view override returns (ILevels.Level) {
        return current;
    }

    function _rank(Mode m) internal pure returns (uint256) {
        return uint256(m) * 10;
    }

    function rankOf(uint8 raw) external pure returns (uint256) {
        return _rank(Mode(raw));
    }

    function isPaused(uint256 id) external view returns (bool) {
        return entries[id].mode == Mode.Paused;
    }
}
