import { defineConfig } from '@playwright/test'

// Somefreq's own checks in a real browser (e2e/), run with `pnpm test:ui`: what Somefreq adds to
// the platform (its menu, brand, keys and addresses); the platform's own are Sitefreq's. They use
// the installed Chrome and a server started as a deployed site runs (`pnpm start`: a fresh build,
// its own database migrated and seeded, wrangler's `checks` environment, and no live reload, whose
// inline script the security policy refuses), on 8792. Never one already running there, which
// could be another site's.
export default defineConfig({
	testDir: './e2e',
	fullyParallel: true,
	reporter: 'list',
	use: { baseURL: 'http://localhost:8792', channel: 'chrome' },
	webServer: {
		command: 'pnpm start',
		cwd: '.',
		url: 'http://localhost:8792',
		reuseExistingServer: false,
		timeout: 180_000,
	},
})
