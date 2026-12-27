#!/usr/bin/env bash
# Prints the Playwright container image for the Playwright version in
# pnpm-lock.yaml, for example mcr.microsoft.com/playwright:v1.66.1-noble.
# The image contains the browsers for one Playwright version only, so the CI
# test job and test-container.sh use this script to select the image.
#
# The script fails when the lockfile has no Playwright version, more than one
# version, or different versions of playwright and @playwright/test.
set -euo pipefail

lockfile="$(cd "$(dirname "$0")/.." && pwd)/pnpm-lock.yaml"

versions=$(grep -oE "^  '?(@playwright/test|playwright|playwright-core)@[0-9][^:']*" "$lockfile" |
	sed -E 's/.*@//' | sort -u)

if [[ -z $versions ]]; then
	echo "playwright-image: no Playwright version in $lockfile" >&2
	exit 1
fi
if [[ $(wc -l <<< "$versions") -ne 1 ]]; then
	echo "playwright-image: more than one Playwright version in $lockfile:" $versions >&2
	exit 1
fi

echo "mcr.microsoft.com/playwright:v${versions}-noble"
