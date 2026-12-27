# Developing Flux

This document tells you how to set up, run, test and build Flux on your own machine.

## Stack

- [SvelteKit](https://kit.svelte.dev) and Svelte 5 (runes)
- [Monaco Editor](https://microsoft.github.io/monaco-editor/) with a custom Flux language mode
- [flux-engine](https://github.com/aeskildsen/flux-engine): [SuperSonic](https://github.com/samaaron/supersonic) with extra UGens (for example `IsoWoodbar`), served by Flux itself from the same origin, not from a CDN (AGPL-3.0-or-later). The Svelte bindings for SuperSonic are in `src/lib/supersonic/` (see [The engine](#the-engine)).
- Flux's own SynthDefs in `synthdefs/*.scd`, compiled to `static/compiled_synthdefs/` (see [SynthDefs](#synthdefs))

## Prerequisites

| Tool                                                  | Version                                                                                                      | Used for                         |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ | -------------------------------- |
| Node.js                                               | The major version in `.node-version`                                                                         | All scripts                      |
| pnpm                                                  | The version in the `packageManager` field of `package.json`. pnpm 11 switches to that version automatically. | Dependencies and scripts         |
| Chromium for Playwright                               | Installed with `pnpm exec playwright install chromium`                                                       | Browser tests                    |
| sclang (SuperCollider language) and the JSONlib quark | Any recent SuperCollider 3                                                                                   | Compiling the SynthDefs          |
| podman or Docker                                      | Any recent version                                                                                           | `pnpm test:container` (optional) |

On Debian and Ubuntu, Chromium also needs some shared libraries. To install them, run `pnpm exec playwright install-deps chromium`.

To install JSONlib once, run `sclang scripts/install_sclang_dependencies.scd`.

> The compiled SynthDefs are not in git. If sclang is not installed, `pnpm dev` does not compile them. It shows a warning, and Flux starts without synths and makes no sound. The app log then shows an error after boot.

### Nix dev shell (optional)

With Nix, `flake.nix` gives a shell with Node, pnpm, `just`, `actionlint` and `gh`. With direnv and nix-direnv, run `direnv allow` once; the shell then loads when you go into the folder. Without direnv, run `nix develop`, or `nix develop -c <command>` for one command.

The shell does not have sclang, Chromium or podman. Install sclang and podman (or Docker) on your machine. With the dev shell, run the browser tests in the container (see [Tests](#tests)). The container has the exact browser and system libraries that the tests need.

### Just recipes

The `just` recipes are the same in all repositories of the Flux stack. Run `just --list` to see them all.

| Recipe                 | What it runs in Flux                                                                   |
| ---------------------- | -------------------------------------------------------------------------------------- |
| `just check`           | The fast check: the server tests (`pnpm vitest run --project server`)                  |
| `just test`            | The CI test job: `pnpm test:container`                                                 |
| `just lint`            | actionlint, `pnpm lint` and `pnpm check`. `just lint correct` runs `pnpm format` first |
| `just build`           | `pnpm build`                                                                           |
| `just release <x.y.z>` | Makes the annotated tag `v<x.y.z>` (see [CI and deploy](#ci-and-deploy))               |
| `just status`          | The status of the stack (see [The status of the stack](#the-status-of-the-stack))      |

## Run the dev server

```sh
pnpm install
pnpm dev
```

Open `http://localhost:5173`. Click **boot engine**, write some Flux code, then press **Ctrl+Enter**.

> Browsers start audio only after a user interaction. Always boot the engine from a button click.

`pnpm dev` first prepares the engine and the SynthDefs (see below), then starts Vite.

### SynthDefs

Flux has its own SynthDefs in `synthdefs/*.scd`. `scripts/compile_synthdefs.scd` compiles them to `static/compiled_synthdefs/`.

- `pnpm dev` compiles only the SynthDefs that are missing or older than their source.
- `pnpm build:synthdefs` compiles all of them. It fails if sclang is not installed.
- `pnpm check:synthdefs` does the same check as `pnpm dev`, but does not start the server.

See `docs/synthdefs.md` and `docs/SynthDef-spec.md` for how to write a SynthDef.

### The engine

The engine is [flux-engine](https://github.com/aeskildsen/flux-engine): SuperSonic with more UGens, for example `IsoWoodbar`. It is the `flux-engine` dependency in `package.json`, a GitHub release tarball (the lockfile has its hash). Flux serves it itself, from the same origin, not from a CDN:

- `scripts/engine.ts` copies the engine into `static/flux-engine/` (not in git). `pnpm dev` and `pnpm build` run it first.
- The SynthDef compile puts the package's SuperCollider classes on the sclang class path, so that SynthDefs can use the flux-engine UGens. sclang then uses a configuration with only its class library, the JSONlib quark and the package classes; installed extensions are not compiled.

To use a local flux-engine build instead, set `FLUX_ENGINE_DIR` to an unpacked engine package, a folder with `dist/` and `classes/`. `<flux-engine>` is the folder of your flux-engine checkout:

```sh
FLUX_ENGINE_DIR=<flux-engine>/build/package/latest pnpm dev
```

After a new local engine build, start `pnpm dev` again; it copies the engine at start.

To add a UGen to the engine and use it in a Flux SynthDef, read [How a UGen gets into Flux](https://github.com/aeskildsen/flux-engine/blob/main/docs/add-a-ugen.md) in flux-engine.

### The status of the stack

Flux depends on a chain of repositories: [md2misc](https://github.com/aeskildsen/md2misc) → [isospin](https://github.com/aeskildsen/isospin) → [flux-engine](https://github.com/aeskildsen/flux-engine) (with [SuperSonic](https://github.com/samaaron/supersonic)) → Flux. `just status` shows where they stand:

- From GitHub: the newest release of each repository, the commits on `main` since that release, and the pins (isospin's md2misc, flux-engine's SuperSonic and isospin, Flux's flux-engine). It marks a pin that is older than the newest release.
- From your local checkouts: the branch, its upstream and the changes. The command looks for a checkout in `../<name>` and `../../<name>`. To give another folder, set `FLUX_STACK_<NAME>_DIR`, for example `FLUX_STACK_MD2MISC_DIR`. The command fetches `origin` first; `just status --no-fetch` does not.

A run uses six GitHub API requests. Without a token, GitHub allows 60 an hour. `GH_TOKEN`, `GITHUB_TOKEN` or a `gh` login raises the limit.

## Checks

```sh
pnpm lint            # prettier and eslint
pnpm format          # prettier, writes the changes
pnpm check           # type-check with svelte-check
pnpm check:examples  # check the examples in static/examples/ (parse and static checks)
```

A pre-commit hook runs prettier on the staged files (`simple-git-hooks` and `lint-staged`). `pnpm install` does not install the hook. To install it once, run `pnpm exec simple-git-hooks`.

## Tests

```sh
pnpm test:unit       # all tests, watch mode
pnpm test            # all tests, one run
pnpm test:coverage   # server tests, with a coverage report in coverage/
pnpm test:container  # the CI test job, in the CI container image
```

To run one test file:

```sh
pnpm vitest run src/routes/page.svelte.spec.ts
```

Vitest has three projects, which `vite.config.ts` configures:

- **server** runs in Node. It runs `src/**/*.{test,spec}.{js,ts}` and `scripts/**/*.test.ts`, but not `.svelte.` files.
- **client** runs in headless Chromium through Playwright. It runs `src/**/*.svelte.{test,spec}.{js,ts}`, but not the integration specs.
- **client-integration** runs `src/**/*.integration.svelte.{test,spec}.{js,ts}` in headless Chromium. Each of these specs boots a SuperSonic engine. Two engines that boot at the same time interfere, so this project runs its files one by one.

To run only one project, add `--project server`, `--project client` or `--project client-integration`.

With the Nix dev shell, or when Chromium is not installed, run the server tests on your machine and the browser tests in the container:

```sh
pnpm test:unit --project server  # server tests, watch mode
pnpm test:container              # all tests, browser tests included
```

### The CI container

`pnpm test:container` runs `scripts/ci-test.sh` in the same Playwright image as the CI test job. The image contains the browsers for one Playwright version only. `scripts/playwright-image.sh` selects the image for the Playwright version in `pnpm-lock.yaml`, and the CI workflow and `test-container.sh` both use it, so the two are always the same. `ci-test.sh` installs the pinned pnpm, compiles the SynthDefs (it installs `sclang` from the Ubuntu archive when it runs as root), then runs lint, the type-check, the server tests with coverage and the browser tests. The compile replaces the files in `static/compiled_synthdefs`. One browser test (`src/lib/supersonic/engine-synthdefs.integration.svelte.spec.ts`) loads and plays each compiled SynthDef in the flux-engine package from `node_modules`; it fails when a SynthDef uses a UGen that the engine does not have, and it is skipped when there are no compiled SynthDefs.

A pass in the container is what counts as green. `pnpm test` on your machine is faster, but it uses your own Node, browser and system libraries. If the two give different results, the container is correct.

The container gets its dependencies from a named volume (`flux-node-modules`), so it does not change the `node_modules` folder of your checkout. A second volume (`flux-pnpm-store`) keeps the pnpm store between runs.

The script works with rootless podman, rootless Docker and rootful Docker. With a rootful engine, it runs the job as your user, so that the files it writes into the checkout belong to you. Two environment variables change how it runs:

| Variable                 | Default                                | Example                                                                                  |
| ------------------------ | -------------------------------------- | ---------------------------------------------------------------------------------------- |
| `CONTAINER_ENGINE`       | `podman` if it is found, else `docker` | `docker`, or `podman --remote` to use the podman of the host from a toolbox or distrobox |
| `FLUX_CONTAINER_NETWORK` | The default network of the engine      | `host`, if containers on the default network cannot reach the internet                   |

A Playwright update needs no other change: the image follows the lockfile. `scripts/toolchain.test.ts` fails when `deploy.yml` sets a fixed image tag, or when the Node version goes out of sync with `.node-version`. If you update Node, update `.node-version` too.

## Build

```sh
pnpm build
pnpm preview
```

`pnpm build` writes a static site to `build/`. To serve it from a subfolder, set `BASE_PATH` (`vite.config.ts`). It is empty or starts with a slash; CI uses `BASE_PATH=/flux`.

The page shows which build it is: the Flux version, the commit, the engine version, a link to the source of that commit, and a link to the engine notice (`scripts/build-info.ts`). A commit with `-dirty` was built from a tree with changes. A version with `-dev` comes from the dev server.

## Commits

Commit messages use [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>[optional scope]: <description>
```

Use these types: `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `style`, `build`, `ci` and `chore`. A scope is optional. Examples: `build: bump flux-engine`, `ci: run the tests on pull requests`, `docs(dsl): correct a truth table row`.

For a breaking change, add `!` after the type or scope, or add a `BREAKING CHANGE:` footer.

Pull requests merge as a squash, and the squash commit gets the pull request title. Thus the pull request title must also use this format.

## CI and deploy

`.github/workflows/deploy.yml` runs on every push to `main` and on each pull request to `main` (on the merge result). A push to another branch starts no run: open a pull request to get CI. It has four jobs:

1. **toolchain** runs `scripts/playwright-image.sh` to select the Playwright container image for the test job. A container image cannot use step outputs, but it can use the outputs of an earlier job.
2. **test** runs `scripts/ci-test.sh` in that Playwright container image.
3. **build** runs on an `ubuntu-24.04` runner, not in a container. The runner release is pinned, because the SynthDefs are compiled with the sclang from its apt archive. This job compiles the SynthDefs and builds the app.
4. **deploy** publishes the build to GitHub Pages. It runs only for `main`, so in a pull request it shows as skipped.

Every push to `main` deploys. A `v0.x.y` git tag marks a milestone only. Before you tag, set the same version in `package.json`, move the lines of `## [Unreleased]` in `CHANGELOG.md` to a new section `## [<x.y.z>] - <date>` with its link at the end of the file, and merge this change. `just release <x.y.z>` then makes the tag on `main`. It stops when `package.json` has another version or `CHANGELOG.md` has no section for the version.
