// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

interface DirtyToken {
    function ping() external;
}

// Writes over storage words Solidity itself never produces (an assembly
// `sstore`, an upgraded layout). A direct write of a value narrower than 32
// bytes keeps the rest of the word; a whole-array copy or delete writes whole
// words; a `bytes`/`string` write first validates the old length header.
contract StorageDirtyWritesTarget {
    enum Mode {
        Off,
        Slow,
        Fast
    }

    struct Flagged {
        bool on;
        uint256 n;
    }

    struct Named {
        string name;
        uint256 n;
    }

    mapping(uint256 => bool) private flags; // slot 0
    mapping(uint256 => uint8) private small; // slot 1
    mapping(uint256 => address) private owners; // slot 2
    mapping(uint256 => bytes4) private tags; // slot 3
    mapping(uint256 => Mode) private modes; // slot 4
    mapping(uint256 => DirtyToken) private tokens; // slot 5
    address[] private accounts; // slot 6
    uint160[] private ids; // slot 7
    uint8[3] private triple; // slot 8
    Flagged[] private list; // slot 9
    Flagged[] private shorter; // slot 10
    string private text; // slot 11
    mapping(uint256 => string) private texts; // slot 12
    Named private named; // slots 13, 14
    string[] private names; // slot 15
    bytes private data; // slot 16

    function setFlag(uint256 k, bool v) external {
        flags[k] = v;
    }

    function clearFlag(uint256 k) external {
        delete flags[k];
    }

    function setSmall(uint256 k, uint8 v) external {
        small[k] = v;
    }

    function addSmall(uint256 k, uint8 v) external {
        small[k] += v;
    }

    function setOwner(uint256 k, address v) external {
        owners[k] = v;
    }

    function setTag(uint256 k, bytes4 v) external {
        tags[k] = v;
    }

    function setMode(uint256 k, Mode v) external {
        modes[k] = v;
    }

    function setToken(uint256 k, DirtyToken v) external {
        tokens[k] = v;
    }

    function setAccount(uint256 i, address v) external {
        accounts[i] = v;
    }

    function pushAccount(address v) external {
        accounts.push(v);
    }

    function popAccount() external {
        accounts.pop();
    }

    function clearAccounts() external {
        delete accounts;
    }

    function setId(uint256 i, uint160 v) external {
        ids[i] = v;
    }

    function setTripleAt(uint256 i, uint8 v) external {
        triple[i] = v;
    }

    function setTriple(uint8[3] memory v) external {
        triple = v;
    }

    function clearTriple() external {
        delete triple;
    }

    function popFlagged() external {
        list.pop();
    }

    function shrinkFlagged() external {
        list = shorter;
    }

    function setText(string calldata v) external {
        text = v;
    }

    function setTexts(uint256 k, string calldata v) external {
        texts[k] = v;
    }

    function setNamed(string calldata v) external {
        named = Named(v, 1);
    }

    function setName(uint256 i, string calldata v) external {
        names[i] = v;
    }

    function pushName(string calldata v) external {
        names.push(v);
    }

    function pushEmpty() external {
        data.push();
    }
}
