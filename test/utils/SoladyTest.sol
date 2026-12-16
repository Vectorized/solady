// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "./forge-std/Test.sol";
import "./TestPlus.sol";

contract SoladyTest is Test, TestPlus {
    /// @dev Alias for `_hem`.
    function _bound(uint256 x, uint256 min, uint256 max) internal pure virtual returns (uint256) {
        return _hem(x, min, max);
    }

    /// @dev Signed version of `_bound`, matching forge-std's `_bound(int256,int256,int256)`.
    /// Shifts the signed range into uint256 by flipping the sign bit, bounds it,
    /// and flips it back. This keeps the ordering, so the endpoint bias is preserved.
    function _bound(int256 x, int256 min, int256 max) internal pure virtual returns (int256) {
        require(min <= max, "Max is less than min.");
        uint256 b = 1 << 255;
        return int256(_hem(uint256(x) ^ b, uint256(min) ^ b, uint256(max) ^ b) ^ b);
    }

    /// @dev Alias for `_bound`, for tests written against forge-std.
    function bound(uint256 x, uint256 min, uint256 max) internal pure virtual returns (uint256) {
        return _bound(x, min, max);
    }

    /// @dev Alias for `_bound`, for tests written against forge-std.
    function bound(int256 x, int256 min, int256 max) internal pure virtual returns (int256) {
        return _bound(x, min, max);
    }

    /// @dev Bounds `privateKey` to a valid secp256k1 private key, like forge-std.
    function boundPrivateKey(uint256 privateKey) internal pure virtual returns (uint256) {
        return
            _bound(
                privateKey, 1, 0xfffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364140
            );
    }
}
