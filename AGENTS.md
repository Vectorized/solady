# AGENTS.md

Notes for coding agents working on Solady itself. For using Solady in another project, see [docs/llms.txt](docs/llms.txt) and [docs/skills/solady/SKILL.md](docs/skills/solady/SKILL.md).

## Before changing code

- Read the whole file you are changing: its NatSpec, the implementation, its tests, and the `git log` for it.
- Behaving differently from OpenZeppelin is often on purpose. Don't treat it as a bug unless something actually breaks.
- Each assembly optimization is tuned to the code around it. Don't lift a snippet from one function into another and expect it to stay correct.
- `src/utils/g/` is generated from the main `src/utils/*.sol` files, and the API pages under `docs/accounts`, `docs/auth`, `docs/tokens` and `docs/utils` from NatSpec. Edit the source and rerun `node prep/all.js`; only touch `prep/` to change how files are generated. `docs/llms.txt`, `docs/skills/` and `docs/overview.md` are written by hand.
- Most contracts can be inherited by an upgradeable contract as they are. They keep state in fixed custom slots, so it doesn't overlap with the inheriting contract's variables, and they set it up in internal init functions, not constructors. New code should do the same.

## Reporting a vulnerability

See [SECURITY.md](SECURITY.md).
