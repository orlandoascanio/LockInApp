# Quietwhile’s website

Built with [Astro](https://astro.build) as static pages. The only client code is the small scripts in `src/scripts`, and there are no trackers.

```bash
npm install
npm run dev      # http://localhost:4321
npm run build    # writes dist/
```

## Deploy

Point a static host (Vercel, Cloudflare Pages, Netlify) at this folder: root directory `site`, build command `npm run build`, output `dist`.

The domain, `https://quietwhile.app`, is set in `astro.config.mjs`. Canonical links, the sitemap and the share image are built from it. Send `www` to the bare domain on the host, so there is one address for each page.

## Add a search page

One search, one page. Add a Markdown file to `src/content/searches`; its name becomes the address. The front matter holds the title, the heading and the two-sentence answer, and `demo: true` adds the call demo. The page is linked from the footer and from the other pages automatically. What to write next is in [SEO.md](SEO.md).

## Keep in step with the app

- **Type, spacing and colours** are the app’s, from `DESIGN.md`. The colours are at the top of `src/styles/base.css` and in the app’s `FocusLock/DesignSystem.swift`; change them together. The canvas is repeated as `theme-color` in `src/layouts/Base.astro` and `src/scripts/shell.js`.
- **Wording and rules**: `src/scripts` copies the guard screen, the emergency exit sentence and website matching (`SitePattern.matches`).
- **The feature grid** (`Rest.astro`) copies the widget’s layout and a line from Insights. The names and numbers in it are examples.
- **Button names** in the search pages (Add app, Guard Screen, Start focus) are the app’s own.
- **Download buttons** use `releases/latest/download/Quietwhile.dmg`, set once in `src/app.ts`. Every release has to attach that file.
- **Screenshots** in `src/assets` are WebP copies of `docs/images/focus.png` and `focus-dark.png`.
