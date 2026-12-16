# AGENTS.md

Notes for coding agents working on Solady itself. For using Solady in another project, see [docs/llms.txt](docs/llms.txt) and [docs/skills/solady/SKILL.md](docs/skills/solady/SKILL.md).

## Before changing code

- Read the [contribution guidelines](https://github.com/Vectorized/solady/issues/19).
- Read the whole file you are changing: its NatSpec, the implementation, its tests, and the `git log` for it.
- Behaving differently from OpenZeppelin is often on purpose. Don't treat it as a bug unless something actually breaks.
- Each assembly optimization is tuned to the code around it. Don't lift a snippet from one function into another and expect it to stay correct.
- `src/utils/g/` is generated from the main `src/utils/*.sol` files, and the API pages under `docs/accounts`, `docs/auth`, `docs/tokens` and `docs/utils` from NatSpec. Edit the source and rerun `node prep/all.js`; only touch `prep/` to change how files are generated. `docs/llms.txt`, `docs/skills/` and `docs/overview.md` are written by hand.
- Most contracts can be inherited by an upgradeable contract as they are. They keep state in fixed custom slots, so it doesn't overlap with the inheriting contract's variables, and they set it up in internal init functions, not constructors. New code should do the same.

## Style and attribution

- Follow the surrounding file's section order and banners. Use four spaces and let `forge fmt` wrap lines at 100 columns.
- Use `PascalCase` for contracts, libraries, structs, events and errors, and `camelCase` for functions and variables. Prefix internal helpers with `_` and use `UPPER_SNAKE_CASE` for constants (e.g. `_OWNER_SLOT`).
- Use US English in new prose. Write `///` NatSpec for callers, including assumptions and revert conditions. Use `//` inside assembly to explain layouts, masks and invariants that are hard to infer from the opcodes.
- Start new Solady source files with `// SPDX-License-Identifier: MIT` and follow [ERC20.sol](src/tokens/ERC20.sol) for the Solady `@author` link. Preserve existing credits and copyright and permission notices from [LICENSE.txt](LICENSE.txt). Before adapting external code, check license compatibility, retain required notices and credit the original with a `@author Modified from` link.

## Assembly and EVM pitfalls

- Narrow values can have dirty high bits in assembly. Mask addresses before hashing a full word and sign-extend signed integers when needed. See [variable cleanup](https://docs.soliditylang.org/en/latest/internals/variable_cleanup.html).
- Memory at the free memory pointer may already contain data. If you borrow the pointer at `0x40` or the zero slot at `0x60` as scratch space, restore them before returning to Solidity. See [memory layout](https://docs.soliditylang.org/en/latest/internals/layout_in_memory.html).
- For external calls, measure dynamic argument offsets from the start of the argument tuple, four bytes past the selector. Test empty inputs and lengths of 31, 32 and 33 bytes against `abi.encodeCall` where available. See the [ABI specification](https://docs.soliditylang.org/en/latest/abi-spec.html).
- Check proxy slots against [ERC-1967](https://eips.ethereum.org/EIPS/eip-1967). Preserve existing custom slots across upgrades.
- Check the target fork before using [PUSH0](https://eips.ethereum.org/EIPS/eip-3855) or [transient storage](https://eips.ethereum.org/EIPS/eip-1153). Transient state persists across calls in a transaction, so test two calls in the same transaction.

## Running tests

- From the repository root, run `forge install` on a fresh checkout. Start with the affected suite, e.g. `forge test --match-path test/ERC20.t.sol`. Add `-vvvv` for traces.
- The default Paris profile skips some suites. Use `FOUNDRY_PROFILE=post_osaka forge test` for transient storage, CLZ and EIP-7702. See [foundry.toml](foundry.toml) and [CI](.github/workflows/ci.yml) for other profiles and compiler versions.
- Check that the tests you meant to run were actually selected. A skipped path doesn't fail, it just isn't run.
- For source changes, run the affected tests again with `--via-ir`. Both pipelines must compile and pass.
- For assembly that touches memory, use the helpers in [Brutalizer.sol](test/utils/Brutalizer.sol), which `SoladyTest` already inherits. `_brutalizeMemory()` fills memory with junk, `_misalignFreeMemoryPointer()` misaligns the free memory pointer, and `_checkMemory()` checks the free memory pointer, the zero slot and the zero padding of returned bytes and strings.
- Before submitting a PR, run `forge fmt`, `node prep/all.js` and `forge test` per the [checklist](.github/pull_request_template.md). Review the generated diff.

## Reporting a bug

- Check the NatSpec, tests, `git log`, and existing issues and PRs first. If the behavior is documented, explain why the documented behavior itself is wrong.
- Give the commit you tested, a reachable call path, the inputs, and the expected and observed results.
- If you claim a security impact, show that an attacker controls the inputs or state it needs.
- A defensive check must fix a failure that can actually happen. Weigh it against its gas and bytecode cost.
- For a suspected vulnerability, don't open a public issue or PR, and don't contact the maintainers yourself. Prepare a draft for a human to review and send, following [SECURITY.md](SECURITY.md).
