# Search plan

Order: intent, page, trust, measure.

## 1. Intent: what we picked

Checked on 23 December 2026 with a US web search tool, not Google itself. Repeat these in a private Google window before relying on them.

| Search | Page | What ranked |
| --- | --- | --- |
| cold turkey alternative mac | `/cold-turkey-alternative-mac/` | Mostly AlternativeTo, then small app sites (Sheltered, FocusDragon) |
| block discord without leaving call | `/block-discord-without-leaving-call/` | Nothing that answers it: Discord support threads and parental-control guides |
| selfcontrol alternative mac | `/selfcontrol-alternative-mac/` | Almost all AlternativeTo |
| block apps on mac without quitting | `/block-mac-apps-without-quitting/` | App Store listings and a small GitHub project |

Left out for now:

- **block websites on mac**: MacPaw, Setapp, Raycast and Timing fill the page.
- **mac focus app** and **how to focus while studying**: too broad for a new domain.
- **opal alternative mac**: crowded, and most people searching want an iPhone app.

There are no search volumes here, because the Ahrefs account is on the free plan.

## 2. Page: before publishing a new one

- The search is in the title, the heading and the address.
- The first two sentences answer it.
- It has something only we can show, and says when the other app is better.
- Facts about other apps come from their own pages, with the date in `checked`. Prices go stale first.

**Worth doing:** try Cold Turkey’s trial on a real Discord call and say what happened. Today the page cites a review for “force-closed”, because Cold Turkey’s own guide doesn’t say what happens on a Mac.

## 3. Trust: once the domain is live

- [ ] GitHub: change the repo’s website field (it still says `/products/lockin`) and the README link.
- [ ] Link here from orlandoascanio.com/products/quietwhile.
- [ ] AlternativeTo: list it as an alternative to Cold Turkey, SelfControl and Focus. This matters most, because AlternativeTo ranks first for two of the four searches. There’s already a “Lockin” there that looks like someone else’s app, so use only the new name.
- [ ] awesome-mac: open a pull request, following its contributing guide.
- [ ] Product Hunt, then Reddit or dev.to posts where the call problem comes up.

Text to paste:

> **Short:** A free, open-source focus timer for the Mac that hides distracting apps without closing them, so your Discord call keeps going.
>
> **Long:** Quietwhile runs focus blocks from the menu bar. Open a guarded app during one and it’s hidden behind a full-screen “Not now.” while it keeps running, so a call carries on. It also guards websites without a browser extension, has a strict mode and schedules, and suggests something to do on breaks. No account. macOS 14 or later.

## 4. Measure

Add the domain to Search Console with a DNS record (nothing to add to the site), then submit `/sitemap-index.xml`.

- **No impressions:** check indexing first, then demand and links.
- **Impressions, few clicks:** improve the title, or the ranking if it’s far down.
- **Clicks, no downloads:** fix the page or the offer.

Downloads need no tracker. GitHub counts them per file: `Quietwhile.dmg` is what the website and README link to, and the versioned DMG is what updates use.

```bash
gh api repos/orlandoascanio/LockInApp/releases --jq '[.[].assets[] | select(.name == "Quietwhile.dmg" or .name == "LockIn.dmg") | .download_count] | add'
```

On 23 December 2026, before launch, that was 39.
