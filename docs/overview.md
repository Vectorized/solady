# Overview

Solady offers highly-optimized Solidity snippets with flexible, easy-to-use APIs.

## Installation

To install with [**Foundry**](https://github.com/gakonst/foundry):

```sh
forge install vectorized/solady
```

To install with [**Hardhat**](https://github.com/nomiclabs/hardhat) or [**Truffle**](https://github.com/trufflesuite/truffle):

```sh
npm install solady
```

## Global Structs

If your contracts compile with Solidity 0.8.13 or later, you can import libraries from `src/utils/g/` instead. They attach their methods to their structs with `using ... for ... global`, so you don't need a `using` line in every contract.

## AI Agents

- [llms.txt](https://vectorized.github.io/solady/llms.txt): docs index, common traps, and which function to use.
- [SKILL.md](https://vectorized.github.io/solady/skills/solady/SKILL.md): rules for coding agents.

Agents will not find these on their own. To install the skill (Foundry):

```sh
mkdir -p .claude/skills && cp -r lib/solady/docs/skills/solady .claude/skills/
```

Or add this line to your `AGENTS.md` / `CLAUDE.md`:

```md
When using Solady, read lib/solady/docs/llms.txt before writing code.
```

## Principles

Formless precision.

Disciplined freedom.

## Upgradability

Most contracts in Solady are compatible with both upgradeable and non-upgradeable (i.e. regular) contracts. 

Please call any required internal initialization methods accordingly.

## EVM Compatibility

Some parts of Solady may not be compatible with chains with partial EVM equivalence.

Please always check and test for compatibility accordingly.