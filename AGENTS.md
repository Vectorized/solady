# AGENTS.md

Notes for coding agents working on Solady itself. For using Solady in another project, see [docs/skills/solady/SKILL.md](docs/skills/solady/SKILL.md).

## Before changing code

- Read the whole file you are changing: its NatSpec, the implementation, its tests, and the `git log` for it.
- Behaving differently from OpenZeppelin is often on purpose. Don't treat it as a bug unless something actually breaks.
- Each assembly optimization is tuned to the code around it. Don't lift a snippet from one function into another and expect it to stay correct.
- Some files are generated, such as `src/utils/g/` and the pages under `docs/`. Change the script under `prep/` that writes them, then rerun `node prep/all.js`.
- The docs site is built from NatSpec. To change a doc page, change the comment in `src/`.
- Most contracts can be inherited by an upgradeable contract as they are. They keep state in fixed custom slots, so it doesn't overlap with the inheriting contract's variables, and they set it up in internal init functions, not constructors. New code should do the same.

## Reporting a vulnerability

See [SECURITY.md](SECURITY.md).
