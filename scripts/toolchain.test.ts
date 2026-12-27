/**
 * Drift guard for the test toolchain.
 *
 * The CI test job runs in the official Playwright container image. The image
 * contains the browsers for one Playwright version only. scripts/playwright-image.sh
 * selects the image from pnpm-lock.yaml, so the CI workflow must not set a
 * fixed tag. The Node version of the runtime must agree with the pin in
 * `.node-version`, which the CI build job also reads.
 */
import { execFileSync } from 'child_process';
import { readFileSync } from 'fs';
import { createRequire } from 'module';
import path from 'path';
import { describe, expect, it } from 'vitest';

const root = path.resolve(import.meta.dirname, '..');
const require = createRequire(path.join(root, 'package.json'));

function installedVersion(pkg: string): string {
	return require(`${pkg}/package.json`).version;
}

function selectedImage(): string {
	return execFileSync(path.join(root, 'scripts/playwright-image.sh'), { encoding: 'utf8' }).trim();
}

describe('test toolchain', () => {
	it.each(['@playwright/test', 'playwright'])(
		'playwright-image.sh selects the image for the installed %s version',
		(pkg) => {
			expect(selectedImage()).toBe(`mcr.microsoft.com/playwright:v${installedVersion(pkg)}-noble`);
		}
	);

	it('CI workflow gets the Playwright image from playwright-image.sh', () => {
		const workflow = readFileSync(path.join(root, '.github/workflows/deploy.yml'), 'utf8');
		expect(workflow).toContain('scripts/playwright-image.sh');
		expect(workflow).toContain('image: ${{ needs.toolchain.outputs.playwright-image }}');
		expect(workflow).not.toMatch(/mcr\.microsoft\.com\/playwright:v[0-9]/);
	});

	it('Node major version equals the pin in .node-version', () => {
		const pinned = readFileSync(path.join(root, '.node-version'), 'utf8').trim();
		expect(process.versions.node.split('.')[0]).toBe(pinned);
	});
});
