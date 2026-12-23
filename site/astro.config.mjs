import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  // Canonical links, the sitemap and the share image are built from this.
  site: 'https://quietwhile.app',
  trailingSlash: 'always',
  // Astro's newer default drops the spaces between inline elements.
  compressHTML: true,
  integrations: [sitemap()],
});
