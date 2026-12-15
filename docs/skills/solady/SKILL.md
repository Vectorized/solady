---
name: solady
description: Write Solidity with the Solady library (gas-optimized tokens, auth, proxies, signatures, math and utils). Use when a project imports solady, when the user asks for gas-efficient Solidity, or when replacing OpenZeppelin or Solmate code with Solady.
---

# Using Solady

1. Read [llms.txt](../../llms.txt) for imports, common traps and function choices.
   If the skill was installed separately, use the [hosted guide](https://vectorized.github.io/solady/llms.txt).
2. Follow the guide's links to the relevant API pages. Check the file header and
   implementation in the project's installed version under `lib/solady/src/`
   (Foundry) or `node_modules/solady/src/` (npm). For chain- or protocol-specific
   variants under `src/*/ext/`, go directly to the source.
3. Compile and run the project's tests with the target chain's EVM version.
   Explain any intentional departures from the guide.
