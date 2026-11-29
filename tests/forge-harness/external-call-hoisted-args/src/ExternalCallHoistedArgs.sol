// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// A high-level external call whose arguments contain internal calls, used
/// inside a larger expression: `require(h.check(_who(), x) == TAG, Rejected(h))`.
/// The arguments are hoisted first; the call itself must then be bound to a
/// temporary at that point too, so it runs before anything evaluated after it
/// (solc order), and so a custom-error `require` sees a plain condition.
/// `trace` records the evaluation order through internal calls.
interface IHook {
    function check(address who, uint256 amount) external returns (bytes32);
    function peek(uint256 v) external returns (uint256);
}

contract HoistedArgsTarget {
    bytes32 internal constant TAG = keccak256("tag");

    error Rejected(address hook);
    error TooSmall(uint256 got, uint256 min);

    uint256 public trace;

    function _who() internal returns (address) {
        trace = trace * 10 + 1;
        return msg.sender;
    }

    function _amt(uint256 v) internal returns (uint256) {
        trace = trace * 10 + 2;
        return v;
    }

    function _min() internal returns (uint256) {
        trace = trace * 10 + 3;
        return 10;
    }

    function _sum(uint256 a, uint256 b) internal pure returns (uint256) {
        return a + b;
    }

    function requireCustom(IHook h, uint256 x) external returns (uint256) {
        trace = 0;
        require(h.check(_who(), x) == TAG, Rejected(address(h)));
        return trace;
    }

    function requireCustomNamed(IHook h, uint256 x) external returns (uint256) {
        trace = 0;
        require(h.check({amount: _amt(x), who: _who()}) == TAG, Rejected({hook: address(h)}));
        return trace;
    }

    function requireTwoCalls(IHook h, uint256 x) external returns (uint256) {
        trace = 0;
        require(h.peek(_amt(x)) >= _min(), TooSmall(x, 10));
        return trace;
    }

    function argOrder(IHook h, uint256 x) external returns (uint256) {
        trace = 0;
        uint256 r = _sum(h.peek(_amt(x)), _min());
        return trace * 1000 + r;
    }

    function ifCondition(IHook h, uint256 x) external returns (uint256) {
        trace = 0;
        if (h.peek(_amt(x)) > 5) {
            return trace;
        }
        return 0;
    }
}
