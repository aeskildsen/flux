# Changelog

All important changes to Flux are in this file. The format is from [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Flux uses [Semantic Versioning](https://semver.org/). Each push to `main` deploys; a version tag marks a milestone. Before version 1.0, the DSL and the API can change in any version.

## [Unreleased]

## [0.4.0] - 2026-12-27

### Added

- `just status`: the releases, the pins and the local checkouts of md2misc, isospin, flux-engine and Flux.
- A Nix dev shell and the shared `just` recipes.

### Changed

- Flux runs on SuperSonic 0.99.0 (flux-engine 0.99.0-flux.2). Its isospin classes have the prefix `Iso`: the SynthDefs use `IsoWoodbar`.
- CI runs on pull requests and on `main` only.
- CI selects the Playwright test image from `pnpm-lock.yaml`. A Playwright update needs no change to the workflow.

## [0.3.0] - 2026-11-14

### Changed

- Flux runs on SuperSonic 0.95.1 and counts beats on the engine clock.
- CI uses Node 26, tests each pull request and pulls the current test image.
- The CI container compiles the SynthDefs with sclang and runs the integration tests.
- The repository has issue templates and a support guide.

## [0.2.0] - 2026-10-25

The first version with a tag.

### Added

- The Flux DSL in the browser: patterns and loops, evaluated with Ctrl+Enter. The specification is `docs/DSL-spec.md`.
- The engine is flux-engine (SuperSonic 0.91 with extra UGens, for example the Plaits SynthDef). Flux serves it from the same origin.
- Flux's own SynthDefs from `synthdefs/*.scd`.
- The footer shows the build version, the commit and the engine version.
- A CI container for the tests, which runs the same locally and in CI.

[Unreleased]: https://github.com/aeskildsen/flux/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/aeskildsen/flux/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/aeskildsen/flux/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/aeskildsen/flux/releases/tag/v0.2.0
