// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {UpgradeableTokenTarget} from "../src/OpenZeppelinUpgradeableErc20Ownable.sol";

interface Vm {
    function record() external;
    function accesses(address target) external returns (bytes32[] memory reads, bytes32[] memory writes);
    function load(address target, bytes32 slot) external view returns (bytes32);
    function prank(address sender) external;
}

/// One ordered transaction sequence against OpenZeppelin Upgradeable v5.1.0
/// (all state in ERC-7201 namespaces); every step fixes msg.sender and checks
/// success and the exact returndata bytes, then the COMPLETE final storage map
/// (every slot ever written, via `vm.accesses`) is compared with the expected
/// non-zero set. The Lean witness replays the same calldata from the same
/// senders and compares the same bytes and storage.
contract OpenZeppelinUpgradeableErc20OwnableForgeTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    UpgradeableTokenTarget private t = new UpgradeableTokenTarget();
    address private constant K1 = address(0xA1);
    address private constant K2 = address(0xB2);
    address private constant K3 = address(0xC3);

    function _step(address from, bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        vm.prank(from);
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _w(uint256 v) private pure returns (bytes memory) {
        return abi.encode(v);
    }

    function _err(string memory sig) private pure returns (bytes memory) {
        return abi.encodeWithSignature(sig);
    }

    function _checkStorage(bytes32[2][] memory expected) private {
        (, bytes32[] memory writes) = vm.accesses(address(t));
        uint256 nonzero = 0;
        for (uint256 i = 0; i < writes.length; i++) {
            bool seen = false;
            for (uint256 j = 0; j < i; j++) {
                if (writes[j] == writes[i]) seen = true;
            }
            if (seen) continue;
            bytes32 value = vm.load(address(t), writes[i]);
            if (value == bytes32(0)) continue;
            nonzero++;
            bool found = false;
            for (uint256 k = 0; k < expected.length; k++) {
                if (expected[k][0] == writes[i]) {
                    require(expected[k][1] == value, "storage value");
                    found = true;
                }
            }
            require(found, "unexpected storage slot");
        }
        require(nonzero == expected.length, "storage slot count");
    }

    /// Final non-zero storage: Initializable version 2, ERC20 name/symbol/supply,
    /// balances of K2 and K3, the K2->K1 allowance; the owner slot was renounced to 0.
    function _expected() private pure returns (bytes32[2][] memory e) {
        e = new bytes32[2][](7);
        e[0] = [bytes32(0xf0c57e16840df040f15088dc2f81fe391c3923bec73e23a9662efc9c229c6a00), bytes32(0x0000000000000000000000000000000000000000000000000000000000000002)];
        e[1] = [bytes32(0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace03), bytes32(0x546f6b656e00000000000000000000000000000000000000000000000000000a)];
        e[2] = [bytes32(0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace04), bytes32(0x544f4b0000000000000000000000000000000000000000000000000000000006)];
        e[3] = [bytes32(0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace02), bytes32(0x000000000000000000000000000000000000000000000000000000000000005a)];
        e[4] = [bytes32(0xeda5c5bd70d2e6b72fa4318c5ed1307e1dc8d8365e797b56f890e365f5f8c2b9), bytes32(0x0000000000000000000000000000000000000000000000000000000000000032)];
        e[5] = [bytes32(0xd5b0e68461ae82845d4ca68bd12c29f88e87fb193bc6b490982b3d7ebf98180d), bytes32(0x0000000000000000000000000000000000000000000000000000000000000028)];
        e[6] = [bytes32(0x57c05f5ab709a59d8dc4feaf8e6f6f925f00d4d808a93e5b5edce88a1cacf038), bytes32(0x000000000000000000000000000000000000000000000000000000000000001e)];
    }

    function testInitializeTokenAndOwnership() public {
        vm.record();
        _step(K1, abi.encodeCall(t.initializedVersion, ()), true, _w(0), "version0");
        _step(K1, abi.encodeCall(t.initializing, ()), true, abi.encode(false), "initializing");
        _step(K1, abi.encodeCall(t.mint, (K2, 1)), false,
            abi.encodeWithSignature("OwnableUnauthorizedAccount(address)", K1), "mint before init");
        _step(K2, abi.encodeCall(t.initialize, ("Token", "TOK", K1)), true, "", "initialize");
        _step(K2, abi.encodeCall(t.initialize, ("Again", "AGN", K2)), false,
            _err("InvalidInitialization()"), "initialize twice");
        _step(K3, abi.encodeCall(t.name, ()), true, abi.encode("Token"), "name");
        _step(K3, abi.encodeCall(t.symbol, ()), true, abi.encode("TOK"), "symbol");
        _step(K3, abi.encodeCall(t.decimals, ()), true, _w(18), "decimals");
        _step(K3, abi.encodeCall(t.owner, ()), true, abi.encode(K1), "owner");
        _step(K3, abi.encodeCall(t.initializedVersion, ()), true, _w(1), "version1");
        _step(K2, abi.encodeCall(t.mint, (K2, 100)), false,
            abi.encodeWithSignature("OwnableUnauthorizedAccount(address)", K2), "mint not owner");
        _step(K1, abi.encodeCall(t.mint, (K2, 100)), true, "", "mint");
        _step(K3, abi.encodeCall(t.balanceOf, (K2)), true, _w(100), "balance K2");
        _step(K3, abi.encodeCall(t.totalSupply, ()), true, _w(100), "supply");
        _step(K2, abi.encodeCall(t.transfer, (K3, 30)), true, abi.encode(true), "transfer");
        _step(K2, abi.encodeCall(t.transfer, (K3, 1000)), false,
            abi.encodeWithSignature("ERC20InsufficientBalance(address,uint256,uint256)", K2, 70, 1000),
            "transfer too much");
        _step(K2, abi.encodeCall(t.transfer, (address(0), 1)), false,
            abi.encodeWithSignature("ERC20InvalidReceiver(address)", address(0)), "transfer to zero");
        _step(K2, abi.encodeCall(t.approve, (K1, 50)), true, abi.encode(true), "approve");
        _step(K3, abi.encodeCall(t.allowance, (K2, K1)), true, _w(50), "allowance50");
        _step(K1, abi.encodeCall(t.transferFrom, (K2, K3, 20)), true, abi.encode(true), "transferFrom");
        _step(K3, abi.encodeCall(t.allowance, (K2, K1)), true, _w(30), "allowance30");
        _step(K1, abi.encodeCall(t.transferFrom, (K2, K3, 31)), false,
            abi.encodeWithSignature("ERC20InsufficientAllowance(address,uint256,uint256)", K1, 30, 31),
            "transferFrom too much");
        _step(K1, abi.encodeCall(t.burn, (K3, 10)), true, "", "burn");
        _step(K3, abi.encodeCall(t.balanceOf, (K3)), true, _w(40), "balance K3");
        _step(K3, abi.encodeCall(t.balanceOf, (K2)), true, _w(50), "balance K2b");
        _step(K3, abi.encodeCall(t.totalSupply, ()), true, _w(90), "supply90");
        _step(K1, abi.encodeCall(t.transferOwnership, (K3)), true, "", "transferOwnership");
        _step(K3, abi.encodeCall(t.owner, ()), true, abi.encode(K3), "owner K3");
        _step(K1, abi.encodeCall(t.reinitialize, (1)), false, _err("InvalidInitialization()"), "reinit 1");
        _step(K1, abi.encodeCall(t.reinitialize, (2)), true, "", "reinit 2");
        _step(K1, abi.encodeCall(t.initializedVersion, ()), true, _w(2), "version2");
        _step(K3, abi.encodeCall(t.renounceOwnership, ()), true, "", "renounce");
        _step(K3, abi.encodeCall(t.owner, ()), true, abi.encode(address(0)), "owner zero");
        _checkStorage(_expected());
    }
}
