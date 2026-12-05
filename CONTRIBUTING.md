# Contributing

Contributions are welcome and appreciated.

- **Report bugs and request features** in [Issues](../../issues)
- **Submit pull requests** to fix bugs or add new features
- Commit messages must conform to the [Conventional Commits](https://www.conventionalcommits.org/) specification
- **Improve documentation** directly via pull requests
- All contributors are expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md)
- Security issues must be reported privately; see [SECURITY.md](SECURITY.md)
- By contributing, you confirm that you have the right to license your contribution under the project [licence](LICENSE)

## Pull requests

- Run `just lint` and `just test` before you open a pull request. `DEVELOPING.md` tells you how to set them up.
- A change that users can see adds a line under `## [Unreleased]` in `CHANGELOG.md`.
- `docs/DSL-spec.md` is the specification of the Flux DSL, and `docs/DSL-truthtables.md` is its reference for the implementation. A change of the language changes both files in the same pull request, and they must agree. Write the tests of a language change first.

## AI-assisted contributions

You may use AI assistance for code, documentation, and GitHub communication. Every contribution must have a responsible person in the loop who reviews and understands it before submission and remains accountable for it.

- AI-assisted contributions must meet the same project standards as other contributions.
- Check AI-assisted material for licence and attribution requirements before submission.
- AI tools may assist reviews, but a person must make the final decision.
- Answer questions about your contribution and respond to feedback yourself, without relaying messages between reviewers and AI tools.
- Do not add an AI identity to `Signed-off-by` or `Co-authored-by` trailers. `Signed-off-by` is a commit trailer for a person who makes the stated certification.
- You may disclose material AI assistance with an `Assisted-by:` trailer, for example `Assisted-by: tool:model`.
- Routine tools for grammar, spelling, or language clarity do not need disclosure.
