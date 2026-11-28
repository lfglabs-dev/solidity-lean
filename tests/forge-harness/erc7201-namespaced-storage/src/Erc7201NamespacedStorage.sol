// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// ERC-7201 namespaced storage reached only through the assembly getter idiom
/// `assembly { $.slot := LOCATION }` (OpenZeppelin Contracts 5.x shape): two
/// namespaces in the derived contract (named-constant and literal slot), one in
/// the base, next to an ordinary state variable at slot 0.
library CounterLib {
    struct Counter {
        uint128 value;
        uint128 bumps;
    }

    function bump(Counter storage c, uint128 by) internal returns (uint128) {
        c.value += by;
        c.bumps += 1;
        return c.value;
    }
}

abstract contract NamespacedBase {
    /// @custom:storage-location erc7201:example.base
    struct BaseStorage {
        address owner;
        uint32 nonce;
        bool paused;
        mapping(address => uint256) credits;
    }

    // keccak256(abi.encode(uint256(keccak256("example.base")) - 1)) & ~bytes32(uint256(0xff))
    bytes32 private constant BASE_STORAGE_LOCATION =
        0x2660457b0956f021f4bdfced65d68d57be691404dbfc3e57e1a5a4192a415200;

    function _getBaseStorage() private pure returns (BaseStorage storage $) {
        assembly {
            $.slot := BASE_STORAGE_LOCATION
        }
    }

    function setOwner(address who) external {
        BaseStorage storage $ = _getBaseStorage();
        $.owner = who;
        $.nonce += 1;
    }

    function pause(bool p) external {
        _getBaseStorage().paused = p;
    }

    function baseInfo() external view returns (address, uint32, bool) {
        BaseStorage storage $ = _getBaseStorage();
        return ($.owner, $.nonce, $.paused);
    }

    function credit(address who, uint256 v) external {
        _getBaseStorage().credits[who] += v;
    }

    function creditOf(address who) external view returns (uint256) {
        return _getBaseStorage().credits[who];
    }
}

contract NamespacedStorageTarget is NamespacedBase {
    using CounterLib for CounterLib.Counter;

    struct Pair {
        uint64 left;
        uint64 right;
    }

    struct Record {
        uint128 amount;
        uint64 stamp;
        bool live;
        Pair pair;
    }

    /// @custom:storage-location erc7201:example.main
    struct MainStorage {
        uint256 total;
        uint8 tiny;
        int16 signedSmall;
        bytes4 tag;
        address account;
        Pair pair;
        mapping(uint256 => Record) records;
        uint256[] list;
        uint32[3] fixedList;
        mapping(address => mapping(uint256 => bool)) flags;
        CounterLib.Counter counter;
        string label;
    }

    /// @custom:storage-location erc7201:example.aux
    struct AuxStorage {
        uint256 x;
        mapping(uint256 => uint256[]) buckets;
    }

    uint256 public plain;

    // keccak256(abi.encode(uint256(keccak256("example.main")) - 1)) & ~bytes32(uint256(0xff))
    bytes32 private constant MAIN_STORAGE_LOCATION =
        0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab500;

    function _main() internal pure returns (MainStorage storage s) {
        /// @solidity memory-safe-assembly
        assembly {
            s.slot := MAIN_STORAGE_LOCATION
        }
    }

    // erc7201:example.aux, written as a literal
    function _aux() private pure returns (AuxStorage storage $) {
        assembly ("memory-safe") {
            $.slot := 0x5d90cace8407d6ad029316b012b3dd74d13178a65d28fac8b05b0a323703b900
        }
    }

    function _mainAgain() internal pure returns (MainStorage storage) {
        return _main();
    }

    function _record(uint256 k) internal view returns (Record storage) {
        return _main().records[k];
    }

    function _addTotal(MainStorage storage m, uint256 v) internal returns (uint256) {
        m.total += v;
        return m.total;
    }

    function setPlain(uint256 v) external {
        plain = v;
    }

    function addTotal(uint256 v) external returns (uint256) {
        return _addTotal(_main(), v);
    }

    function total() external view returns (uint256) {
        return _mainAgain().total;
    }

    function setPacked(uint8 tiny, int16 signedSmall, bytes4 tag, address account) external {
        MainStorage storage m = _main();
        m.tiny = tiny;
        m.signedSmall = signedSmall;
        m.tag = tag;
        m.account = account;
    }

    function packed() external view returns (uint8, int16, bytes4, address) {
        MainStorage storage m = _mainAgain();
        return (m.tiny, m.signedSmall, m.tag, m.account);
    }

    function tinyAdd(uint8 v) external {
        _main().tiny += v;
    }

    function setPair(uint64 left, uint64 right) external {
        _main().pair = Pair(left, right);
    }

    function pairSum() external view returns (uint256) {
        Pair storage p = _main().pair;
        return uint256(p.left) + p.right;
    }

    function setRecord(uint256 k, uint128 amount, uint64 stamp) external {
        Record storage r = _record(k);
        r.amount = amount;
        r.stamp = stamp;
        r.live = true;
        r.pair.right = uint64(k);
    }

    function record(uint256 k) external view returns (uint128, uint64, bool, uint64) {
        Record storage r = _main().records[k];
        return (r.amount, r.stamp, r.live, r.pair.right);
    }

    function recordAmountAdd(uint256 k, uint128 v) external {
        _main().records[k].amount += v;
    }

    function deleteRecordPair(uint256 k) external {
        delete _main().records[k].pair;
    }

    function deleteRecord(uint256 k) external {
        delete _main().records[k];
    }

    function pickAmount(uint256 a, uint256 b, bool second) external view returns (uint128) {
        Record storage r = _main().records[a];
        if (second) {
            r = _main().records[b];
        }
        return r.amount;
    }

    function push(uint256 v) external {
        _main().list.push(v);
    }

    function pop() external {
        _main().list.pop();
    }

    function listAt(uint256 i) external view returns (uint256) {
        return _main().list[i];
    }

    function listLength() external view returns (uint256) {
        return _mainAgain().list.length;
    }

    function deleteList() external {
        delete _main().list;
    }

    function setFixed(uint256 i, uint32 v) external {
        _main().fixedList[i] = v;
    }

    function fixedAt(uint256 i) external view returns (uint32) {
        return _main().fixedList[i];
    }

    function setFlag(address a, uint256 k, bool b) external {
        _main().flags[a][k] = b;
    }

    function flag(address a, uint256 k) external view returns (bool) {
        return _main().flags[a][k];
    }

    function bumpCounter(uint128 by) external returns (uint128) {
        return _main().counter.bump(by);
    }

    function counterInfo() external view returns (uint128, uint128) {
        CounterLib.Counter storage c = _main().counter;
        return (c.value, c.bumps);
    }

    function setLabel(string calldata text) external {
        _main().label = text;
    }

    function label() external view returns (string memory) {
        return _main().label;
    }

    function auxSet(uint256 x) external {
        _aux().x = x;
    }

    function auxGet() external view returns (uint256) {
        return _aux().x;
    }

    function auxPush(uint256 k, uint256 v) external {
        _aux().buckets[k].push(v);
    }

    function auxAt(uint256 k, uint256 i) external view returns (uint256) {
        return _aux().buckets[k][i];
    }

    function auxLength(uint256 k) external view returns (uint256) {
        return _aux().buckets[k].length;
    }
}
