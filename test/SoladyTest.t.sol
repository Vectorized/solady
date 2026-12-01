// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "./utils/SoladyTest.sol";

/// @dev Differential tests of the bound helpers against forge-std v1.17.0 `StdUtils`.
contract SoladyTestTest is SoladyTest {
    uint256 private constant _UINT256_MAX = type(uint256).max;
    uint256 private constant _INT256_MIN_ABS = 1 << 255;

    function testBoundMatchesForgeStd(uint256 x, uint256 a, uint256 b) public {
        if (_randomChance(2)) x = _random();
        if (_randomChance(2)) a = _random();
        if (_randomChance(2)) b = _random();
        (uint256 min, uint256 max) = a <= b ? (a, b) : (b, a);
        assertEq(bound(x, min, max), _forgeStdBound(x, min, max));
    }

    function testBoundSignedMatchesForgeStd(int256 x, int256 a, int256 b) public {
        if (_randomChance(2)) x = int256(_random());
        if (_randomChance(2)) a = int256(_random());
        if (_randomChance(2)) b = int256(_random());
        (int256 min, int256 max) = a <= b ? (a, b) : (b, a);
        assertEq(bound(x, min, max), _forgeStdBound(x, min, max));
    }

    function testBoundSignedEndpoints() public {
        assertEq(bound(int256(0), -5, 5), 0);
        assertEq(bound(type(int256).min, -5, 5), -5);
        assertEq(bound(type(int256).max, -5, 5), 5);
        assertEq(bound(type(int256).min, type(int256).min, type(int256).max), type(int256).min);
    }

    function testBoundPrivateKey(uint256 k) public {
        uint256 r = boundPrivateKey(k);
        assertGe(r, 1);
        assertLe(r, 0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364140);
    }

    // Verbatim from forge-std v1.17.0 `StdUtils._bound(uint256,uint256,uint256)`.
    function _forgeStdBound(uint256 x, uint256 min, uint256 max)
        internal
        pure
        returns (uint256 result)
    {
        require(min <= max);
        if (x >= min && x <= max) return x;
        uint256 size = max - min + 1;
        if (x <= 3 && size > x) return min + x;
        if (x >= _UINT256_MAX - 3 && size > _UINT256_MAX - x) return max - (_UINT256_MAX - x);
        if (x > max) {
            uint256 diff = x - max;
            uint256 rem = diff % size;
            if (rem == 0) return max;
            result = min + rem - 1;
        } else if (x < min) {
            uint256 diff = min - x;
            uint256 rem = diff % size;
            if (rem == 0) return min;
            result = max - rem + 1;
        }
    }

    // Verbatim from forge-std v1.17.0 `StdUtils._bound(int256,int256,int256)`.
    function _forgeStdBound(int256 x, int256 min, int256 max)
        internal
        pure
        returns (int256 result)
    {
        require(min <= max);
        uint256 _x = x < 0 ? (_INT256_MIN_ABS - ~uint256(x) - 1) : (uint256(x) + _INT256_MIN_ABS);
        uint256 _min =
            min < 0 ? (_INT256_MIN_ABS - ~uint256(min) - 1) : (uint256(min) + _INT256_MIN_ABS);
        uint256 _max =
            max < 0 ? (_INT256_MIN_ABS - ~uint256(max) - 1) : (uint256(max) + _INT256_MIN_ABS);
        uint256 y = _forgeStdBound(_x, _min, _max);
        result =
            y < _INT256_MIN_ABS ? int256(~(_INT256_MIN_ABS - y) + 1) : int256(y - _INT256_MIN_ABS);
    }
}
