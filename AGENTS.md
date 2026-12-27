# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Flux** is a SvelteKit 5 application built around [SuperSonic](https://github.com/samaaron/supersonic) — a Web Audio library that runs the SuperCollider synthesis engine (scsynth) in the browser via WebAssembly. The app provides a UI for booting and controlling the scsynth audio engine, loading synth definitions, and sending OSC messages.

Key SuperSonic concepts:

- The engine is the `flux-engine` package (a GitHub release tarball in `package.json`): SuperSonic with extra UGens. Its `dist/` folder holds the client API, workers and metrics web component, and the WASM engine + AudioWorklet (AGPL-3.0-or-later). The app and the integration tests use only this package, not the `supersonic-scsynth` npm packages.
- Flux ships its own synth definitions from `synthdefs/*.scd`, compiled to `static/compiled_synthdefs/` by `scripts/compile_synthdefs.scd`. The Sonic Pi synthdef CDN bundle is not used.
- The Svelte bindings for SuperSonic are plain code in `src/lib/supersonic/` (import `#svelte-supersonic`), not a submodule or package. `boot()` has no default engine location; Flux supplies it from `src/lib/engine-location.ts`.
- Audio can only start after a user interaction (browser autoplay policy); always call `supersonic.init()` from a click/keypress handler.

## Commands

`DEVELOPING.md` lists all commands, the prerequisites and the CI layout. Read it before you change scripts, tests or CI. The rules below are for agents only.

- When `flake.nix` gives the toolchain (no `node` on your PATH), run each command through the dev shell: `nix develop -c pnpm <script>`. Do not rely on direnv; a non-interactive shell does not load it.
- `pnpm test` is the fast loop. Run it often. With the dev shell, use `pnpm vitest run --project server` as the fast loop; the browser tests then run only in `pnpm test:container`.
- `pnpm test:container` runs the CI test job in the CI image. A pass there is what counts as green; run it before you hand off.
- To run one test file: `pnpm vitest run <file>`.
- Commit messages and pull request titles use Conventional Commits. `DEVELOPING.md` gives the types and examples.
- The CI Playwright image follows `pnpm-lock.yaml` through `scripts/playwright-image.sh`. Do not put a fixed image tag in `.github/workflows/deploy.yml`; `scripts/toolchain.test.ts` fails on one, and when the Node version drifts.

## Test Architecture

Three vitest projects are configured in `vite.config.ts`:

- **client** — browser tests using `vitest-browser-svelte` + Playwright/Chromium. Files matching `src/**/*.svelte.{test,spec}.{js,ts}` (excluding `src/lib/server/**` and the integration specs). Use `render()` from `vitest-browser-svelte` and `page` from `vitest/browser`.
- **client-integration** — browser specs matching `src/**/*.integration.svelte.{test,spec}.{js,ts}`. Each boots a SuperSonic engine, so the files run one by one.
- **server** — node environment. Files matching `src/**/*.{test,spec}.{js,ts}` and `scripts/**/*.{test,spec}.{js,ts}`, excluding `.svelte.` tests.

File naming convention:

- `*.test.ts` — server/Node tests (no Svelte)
- `*.svelte.spec.ts` — browser/component tests (Svelte + vitest-browser)

## Code Conventions

- Svelte 5 runes syntax (`$props()`, `$state()`, `$derived()`, etc.)
- TypeScript throughout; `svelte-check` enforces type correctness
- `.svelte` and `.svx` (mdsvex markdown+Svelte) extensions are both supported
- ESLint + Prettier enforced; `no-undef` is disabled for TS projects per typescript-eslint recommendation

## DSL Documentation

The Flux DSL is documented in `docs/DSL-spec.md` — this is the single source of truth for language design. `docs/DSL-truthtables.md` fleshes out the spec into a concrete implementation reference. Always consult these documents when working on the parser, evaluator, or anything DSL-related. Do not infer DSL behaviour from the codebase; if there is a conflict, the spec rules (ask user if in doubt).

**Keeping the documents in sync:** any change to the spec that affects observable behaviour must be reflected in the corresponding truth table section, and vice versa. The two files must never contradict each other.

When fixing a bug or implementing a feature, write the tests first. Language design is full of ambiguity, so use `AskUserQuestion` liberally to confirm intent.

## Svelte MCP Tools

You have access to the Svelte MCP server with comprehensive Svelte 5 and SvelteKit documentation:

1. **list-sections** — Call this FIRST for any Svelte/SvelteKit topic to find relevant docs.
2. **get-documentation** — Fetch ALL relevant sections identified from `list-sections`. Analyze the `use_cases` field carefully.
3. **svelte-autofixer** — MUST be called on every Svelte component you write before sending to the user. Keep calling until no issues remain.
4. **playground-link** — Generate a Svelte Playground link. Only call after user confirms, and NEVER if code was written to project files.
