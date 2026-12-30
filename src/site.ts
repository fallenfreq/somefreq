// Somefreq's settings for the platform (Sitefreq's docs/sites.md, "Its settings"): only what the
// site is, with nothing started, so its pages can be drawn wherever the platform draws them.
import type { SiteSettings } from '@sitefreq/client'
import SomefreqFooter from './components/SomefreqFooter.vue'
import SomefreqNav from './components/SomefreqNav.vue'

export const site: SiteSettings = {
	// Its nav and footer, which its page frame holds (seed.sql; Sitefreq's docs/sites.md, "Its page frames").
	components: [
		{
			uuid: 'b3e5d1a8-4c70-4f2b-9d6e-8a1c0f7e3b59',
			alias: 'somefreq-nav',
			component: SomefreqNav,
			props: {},
			content: '',
		},
		{
			uuid: '5a9c2e74-1d8b-4e36-a0f7-c4b6d93e1f08',
			alias: 'somefreq-footer',
			component: SomefreqFooter,
			props: {},
			content: '',
		},
	],
	routes: [
		// Earlier portfolio addresses go to the collections that hold that work.
		{ path: '/portfolio/branding', redirect: '/c/branding' },
		{ path: '/portfolio/web-design', redirect: '/c/software-development' },
		{
			// The demo content built into the app, so it's the same locally and live and reads
			// nothing from the database.
			path: '/demo/editor',
			redirect: { name: 'editor', query: { seed: 'true' } },
		},
		{
			path: '/demo/map',
			name: 'map',
			meta: { signIn: true },
			component: () => import('./views/demo/GoogleMap.vue'),
		},
	],
}
