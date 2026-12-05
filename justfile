# Requires just 1.23.0 or later.
# The release recipe below replaces the release recipe of just/tailor.just.
set allow-duplicate-recipes
import 'just/loader.just'

# List available recipes
default:
    @just --list

# Where the stack stands: releases, pins and local checkouts of md2misc, isospin, flux-engine and Flux (--no-fetch: no git fetch)
status *args:
    @pnpm exec tsx scripts/stack-status.ts {{args}}

# Fast check: the server tests on this machine (browser tests: just test)
check:
    pnpm vitest run --project server

# Create a local release tag with just release <x.y.z>, after the checks of the version, the working tree and CHANGELOG.md
release $VERSION:
    #!/usr/bin/env bash
    set -euo pipefail

    fail() { echo "Error: $*" >&2; exit 1; }

    [[ "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] \
        || fail "VERSION must be in format x.y.z (e.g., 0.1.0)"

    # The tag must match the source files, so the checkout must be clean.
    [[ -z "$(git status --porcelain)" ]] || fail "Working directory is not clean"

    branch="$(git branch --show-current)"
    [[ "${branch}" == main ]] || fail "Release from main, not from ${branch:-a detached HEAD}"

    # The page shows the version of package.json (scripts/build-info.ts).
    version="$(sed -n 's/^\t"version": "\(.*\)",$/\1/p' package.json | head -n 1)"
    [[ "${version}" == "${VERSION}" ]] \
        || fail "package.json has version ${version}, not ${VERSION}"

    grep -qF "## [${VERSION}] - " CHANGELOG.md \
        || fail "CHANGELOG.md has no section for ${VERSION}"

    ! git show-ref --tags --verify --quiet "refs/tags/v${VERSION}" \
        || fail "Tag v${VERSION} already exists"
    # A local clone can miss tags that were pushed from another clone.
    [[ -z "$(git ls-remote --tags origin "refs/tags/v${VERSION}")" ]] \
        || fail "Tag v${VERSION} already exists on origin"

    git tag -a "v${VERSION}" -m "v${VERSION}"
    echo "Tag v${VERSION} created on $(git rev-parse --short HEAD)"
    echo ""
    echo "To publish the release:"
    echo "  git push origin v${VERSION}"
