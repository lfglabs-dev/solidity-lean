// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.35;

import {SelectorTableTarget} from "../src/ConstantSelectorPacking.sol";

/// Ordered transaction sequences; every step checks success and the exact
/// returndata bytes. The Lean witness replays the same calldata in the same
/// order and compares the same bytes.
contract ConstantSelectorPackingForgeTest {
    SelectorTableTarget private t;

    function setUp() public {
        t = new SelectorTableTarget();
    }

    function _step(bytes memory cd, bool ok, bytes memory ret, string memory what) private {
        (bool success, bytes memory out) = address(t).call(cd);
        require(success == ok, what);
        require(keccak256(out) == keccak256(ret), what);
    }

    function _panic(uint256 code) private pure returns (bytes memory) {
        return abi.encodeWithSignature("Panic(uint256)", code);
    }

    function testSelectorTable() public {
        _step(abi.encodeWithSignature("lookup(uint256)", uint256(0)), true, abi.encode(uint256(82641394424300342035733052706735002277943222088490025348945809093694544936960)), "lookup 0");
        _step(abi.encodeWithSignature("lookup(uint256)", uint256(1)), true, abi.encode(uint256(20853193852723734048814770637610870652489083209607696777694672748161462697984)), "lookup 1");
        _step(abi.encodeWithSignature("lookup(uint256)", uint256(2)), true, abi.encode(uint256(24415425220627414995957219647901393398310249288915916002611995727713548632064)), "lookup 2");
        _step(abi.encodeWithSignature("lookup(uint256)", uint256(3)), true, abi.encode(uint256(4762190906193328760696008728789272137944053552208178156883306578336964149248)), "lookup 3");
        _step(abi.encodeWithSignature("lookup(uint256)", uint256(4)), true, abi.encode(uint256(0)), "lookup 4");
        _step(abi.encodeWithSignature("lookup(uint256)", uint256(9)), true, abi.encode(uint256(0)), "lookup 9");
        _step(abi.encodeWithSignature("pair()"), true, abi.encode(uint256(82641394429155604582701637132672100411696012985757216835753278553339686027264), uint256(82641394424300342035733052706735002277943222088490025348945809093694544936960), uint256(20853193852723734048814770637610870652489083209607696777694672748161462697984)), "pair");
        _step(abi.encodeWithSignature("constants()"), true, abi.encode(uint256(82641394424300342035733052706735002277943222088490025348945809093694544936960), uint256(82641394429155604584025199986050288698569241538521278247415738252326481166336), uint256(24415425220627414995957219647901393398310249288915916002611995727717437824551), uint256(43217427298394446889227060933730333919698758543937287471254889841672600004327), uint256(198012914944)), "constants");
    }

    function testSelectorConstantsInUse() public {
        _step(abi.encodeWithSignature("isKnown(bytes4)", bytes4(0x35faa416)), true, abi.encode(uint256(1)), "isKnown sweep");
        _step(abi.encodeWithSignature("isKnown(bytes4)", bytes4(0x0a874df6)), true, abi.encode(uint256(1)), "isKnown lookup");
        _step(abi.encodeWithSignature("isKnown(bytes4)", bytes4(0x12345678)), true, abi.encode(uint256(0)), "isKnown other");
        _step(abi.encodeWithSignature("denyIfDeposit(bytes4)", bytes4(0x2e1a7d4d)), true, abi.encode(uint256(773487949)), "denyIfDeposit other");
        _step(abi.encodeWithSignature("denyIfDeposit(bytes4)", bytes4(0xb6b55f25)), false, abi.encodeWithSignature("Denied(address)", address(0xD0)), "denyIfDeposit deposit");
    }
}
