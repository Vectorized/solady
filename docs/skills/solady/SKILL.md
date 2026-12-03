---
name: solady
description: Write Solidity with the Solady library (gas-optimized tokens, auth, proxies, signatures, math and utils). Use when a project imports solady, when the user asks for gas-efficient Solidity, or when replacing OpenZeppelin or Solmate code with Solady.
---

# Using Solady

Solady is built for experts who want maximum control and performance, like the Rust and C++ standard libraries, and it trades guard rails for gas. Some quirks are there to steer the compiler into tighter opcodes, so don't "fix" them. Most bugs that agents write with it come from assuming it behaves like OpenZeppelin. Read the rules below before writing code.

## Look things up, don't guess

- Index of the main libraries, plus traps and "which function to use": https://vectorized.github.io/solady/llms.txt
- Chain- and protocol-specific variants under `src/*/ext/` (such as `ext/zksync` and `ext/delegatexyz/DelegateCheckerLib`) aren't covered there. Read the source for them.
- One library's API: `https://vectorized.github.io/solady/<dir>/<name>.md`, for example `utils/safetransferlib.md`.
- If Solady is installed, the source is the final word: `lib/solady/src/` (Foundry) or `node_modules/solady/src/` (npm). Read the file header notes, which list the traps for that file.

## Imports

- Foundry (`forge install vectorized/solady`): `import {SafeTransferLib} from "solady/utils/SafeTransferLib.sol";`
- npm (`npm install solady`) without a remapping: `import {SafeTransferLib} from "solady/src/utils/SafeTransferLib.sol";`

## Rules

0. If the project's pragma allows Solidity 0.8.13 or later, import libraries from `solady/utils/g/` when a version exists there (EnumerableSetLib, EnumerableMapLib, LibBitmap, LibMap, LibString, LibBytes, LibTransient, DynamicArrayLib, DynamicBufferLib, MinHeapLib, RedBlackTreeLib, LibPRNG, LibRLP, LibStorage, JSONParserLib, BlockHashLib, WebAuthn). Their struct methods are global, so skip the `using` lines and use the top-level struct names (`AddressSet`, `Bitmap`). Don't mix `g/` and normal versions of the same library in one project. Both versions of `LibTransient` need Solidity 0.8.24 or later targeting Cancun.

1. `Ownable` / `OwnableRoles` never set the owner automatically. Call `_initializeOwner(owner)` in the constructor or initializer.
2. Implement the required overrides. ERC20: `name()` and `symbol()`. ERC721: `name()`, `symbol()` and `tokenURI(uint256 id)`. ERC1155: `uri(uint256 id)`. ERC6909: `name(uint256 id)`, `symbol(uint256 id)` and `tokenURI(uint256 id)`. ERC4626: `asset()`, `name()` and `symbol()`. EIP712: `_domainNameAndVersion()`. UUPSUpgradeable: `_authorizeUpgrade(address newImplementation)`. ERC1271: `_erc1271Signer()` and `_domainNameAndVersion()`.
3. ERC20 does not revert on transfers or mints to `address(0)`, zero amounts or self-approvals. Add the checks if the contract needs them. Burn with `_burn`.
4. ERC20 gives Permit2 an infinite allowance by default. Override `_givePermit2InfiniteAllowance()` if that's not wanted.
5. ERC1155 hooks only run if `_useBeforeTokenTransfer()` / `_useAfterTokenTransfer()` return `true`.
6. Overriding an internal function may not change a public one, because much of the code is inlined. Check that the code path you want to change actually calls your override.
7. For OpenZeppelin's `Math.mulDiv` use `FixedPointMathLib.fullMulDiv`. Solady's `mulDiv` reverts if `x * y` overflows.
8. `SafeTransferLib` takes `address token`, not `IERC20`. Use `forceSafeTransferETH` to pay addresses you don't control, so a reverting receiver can't block you. It may deliver the ETH without running the receiver's code, so don't depend on state updates in its `receive` or `fallback`.
9. `ECDSA.recover` reverts on bad signatures, and `tryRecover` returns `address(0)`. Neither stops malleability. Use nonces and EIP-712 digests, never the signature itself as an ID.
10. `ReentrancyGuardTransient` uses transient storage only on Ethereum mainnet unless you override `_useTransientReentrancyGuardOnlyOnMainnet()` to return `false`.
11. Most Solady contracts work in both regular and upgradeable contracts. There's no separate upgradeable package, and they keep state in fixed custom storage slots, so they don't collide with your own variables. Call their init functions from your initializer. Never swap an OZ contract for Solady inside an existing upgradeable proxy.
12. Tests: Solady reverts with its own short custom errors (`Unauthorized()`, `InsufficientBalance()`, ...). Expect those, not OZ's. `Initializable`'s errors are the exception and match OZ.
13. Don't copy isolated assembly snippets from Solady into your own code. Its optimizations depend on the surrounding code and the file's notes. Call the library function instead.

## Before you finish

- Compile and run the tests. Solady relies on newer opcodes in some files (`PUSH0`, `TSTORE`, `CLZ`), so check the EVM version of the target chain.
- If you skipped a rule above on purpose, say so in your reply.
