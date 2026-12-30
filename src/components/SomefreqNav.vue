<template>
	<header style="inline-size: 100%">
		<SiteNav :items="siteData.mainMenu">
			<template #brand>
				<MothBrand />
			</template>
			<template #end>
				<DarkModeSwitch />
			</template>
		</SiteNav>
	</header>
</template>

<script setup lang="ts">
import { DarkModeSwitch, SiteNav, useSiteData } from '@sitefreq/client'
import MothBrand from './brand/MothBrand.vue'

// Somefreq's nav: the main menu (changed on /admin/data; seed.sql has its first), the moth brand and
// the dark mode switch; SiteNav adds the account button.
const siteData = useSiteData()
</script>
