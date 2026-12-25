---
name: Quietwhile
description: A native macOS focus app in SF Pro, laid open on one pale lilac canvas, with violet as its only accent and hairlines instead of boxes.
colors:
  violet: "#6B3FD4"
  violet-dark: "#B79CFF"
  violet-quiet: "#8159DE"
  violet-quiet-dark: "#9D80EC"
  violet-muted: "#BDA7EF"
  violet-muted-dark: "#5A4986"
  violet-wash: "#E1D7F8"
  violet-wash-dark: "#302843"
  on-violet: "#FFFFFF"
  on-violet-dark: "#1C1233"
  canvas: "#F8F4FF"
  canvas-dark: "#16121F"
  surface: "#FFFFFF"
  surface-dark: "#221C30"
  ink: "#1C1233"
  ink-dark: "#F1ECFC"
  soft-ink: "#5F5578"
  soft-ink-dark: "#A9A0BD"
  hairline: "rgba(28, 18, 51, 0.14)"
  hairline-dark: "rgba(241, 236, 252, 0.14)"
  field: "#FFFFFF"
  field-dark: "#221C30"
  field-edge: "rgba(28, 18, 51, 0.24)"
  field-edge-dark: "rgba(241, 236, 252, 0.24)"
  sunken: "rgba(28, 18, 51, 0.07)"
  sunken-dark: "rgba(241, 236, 252, 0.07)"
  chip: "#FFFFFF"
  chip-dark: "#3A3350"
  danger: "#A8174F"
  danger-dark: "#FF9DBB"
  rest: "#1F5E8C"
  rest-dark: "#8FC7F0"
  rest-surface: "#E9F1FA"
  rest-surface-dark: "#1E2638"
  amber: "#B8874A"
  amber-dark: "#D2A862"
  amber-ink: "#76531E"
  amber-ink-dark: "#D2A862"
  category-sky: "#166879"
  category-sky-dark: "#4DD5F2"
  category-sky-wash: "#C1EEFA"
  category-sky-wash-dark: "#1C353B"
  category-green: "#177030"
  category-green-dark: "#86D792"
  category-green-wash: "#CDF0D1"
  category-green-wash-dark: "#1C3820"
  category-orange: "#954112"
  category-orange-dark: "#F6AD8C"
  category-orange-wash: "#FADFD3"
  category-orange-wash-dark: "#462719"
  category-indigo: "#2E4FC7"
  category-indigo-dark: "#AAC0F6"
  category-indigo-wash: "#DCE5FA"
  category-indigo-wash-dark: "#242F4C"
  category-olive: "#636113"
  category-olive-dark: "#C9C761"
  category-olive-wash: "#E8E9BF"
  category-olive-wash-dark: "#323219"
  category-orchid: "#872BA1"
  category-orchid-dark: "#E3A7F5"
  category-orchid-wash: "#F3DCFA"
  category-orchid-wash-dark: "#3C2742"
  category-teal: "#176C61"
  category-teal-dark: "#4EDBC7"
  category-teal-wash: "#BEF2E8"
  category-teal-wash-dark: "#1C3632"
  category-rose: "#9F1979"
  category-rose-dark: "#F7A2D5"
  category-rose-wash: "#FADBEC"
  category-rose-wash-dark: "#432438"
typography:
  timer:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "64px"
    fontWeight: 700
    fontFeature: "tnum"
  large-title:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "26px"
    fontWeight: 700
  display:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "20px"
    fontWeight: 700
  title:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "15px"
    fontWeight: 600
  figure:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "24px"
    fontWeight: 700
    fontFeature: "tnum"
  headline:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "13px"
    fontWeight: 600
  body:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "13px"
    fontWeight: 400
  callout:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "12px"
    fontWeight: 400
  caption:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "11.5px"
    fontWeight: 400
  micro:
    fontFamily: "SF Pro, -apple-system, system-ui, sans-serif"
    fontSize: "11px"
    fontWeight: 500
rounded:
  sm: "5px"
  md: "7px"
  lg: "10px"
  xl: "14px"
  capsule: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "24px"
  page-inset: "28px"
  band: "22px"
  column-gap: "24px"
  xl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.violet}"
    textColor: "{colors.on-violet}"
    rounded: "{rounded.capsule}"
    padding: "0 22px"
    height: "40px"
  button-primary-pressed:
    backgroundColor: "{colors.violet-quiet}"
  button-secondary:
    backgroundColor: "{colors.chip}"
    textColor: "{colors.ink}"
    borderColor: "{colors.hairline}"
    rounded: "{rounded.capsule}"
    padding: "0 22px"
    height: "40px"
  button-destructive:
    backgroundColor: "{colors.chip}"
    textColor: "{colors.danger}"
    borderColor: "{colors.hairline}"
    rounded: "{rounded.capsule}"
  button-quiet:
    backgroundColor: "transparent"
    textColor: "{colors.soft-ink}"
    padding: "0 10px"
  button-text:
    backgroundColor: "transparent"
    textColor: "{colors.violet}"
  segmented-track:
    backgroundColor: "{colors.sunken}"
    rounded: "9px"
    padding: "2px"
  segmented-selected:
    backgroundColor: "{colors.chip}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "0 14px"
    height: "26px"
  field:
    backgroundColor: "{colors.field}"
    borderColor: "{colors.field-edge}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: "7px 10px"
  tab-bar:
    backgroundColor: "{colors.sunken}"
    rounded: "{rounded.capsule}"
    padding: "3px"
  tab-selected:
    backgroundColor: "{colors.chip}"
    textColor: "{colors.ink}"
    rounded: "{rounded.capsule}"
    padding: "0 14px"
    height: "30px"
  callout:
    backgroundColor: "amber at 13%, danger at 11%, or violet-wash at 70%"
    rounded: "{rounded.lg}"
    padding: "10px 12px"
---

# Design System: Quietwhile

## Overview

**Creative North Star: "A Mac app, laid open"**

Quietwhile should feel like it shipped with the Mac. It is set in SF Pro and nothing else, and it builds hierarchy the way Apple's own apps do: bold titles, semibold headings, regular body text, and secondary text in a soft ink. The window is one pale lilac canvas on every page, with deep violet text. Violet is the only accent. The colours are the same as the website's (`site/src/styles/base.css`); change them together.

Nothing sits in a box. A page is a stack of bands lying on the canvas, divided by full-width hairlines. Two things side by side are divided by a vertical hairline. Settings are rows on the canvas with hairlines between them. The structure comes from type, alignment, hairlines and air, not from containers.

The feel is calm and exact. Generous space, nothing shouting, and one filled button per screen. The countdown is the loudest thing in the app and should stay that way.

It must never look like productivity SaaS (gradient dashboards, gradient hero numbers, grids of cards), like a web page (underlined links, spaced capitals as headings, a serif posing as editorial), or like a dashboard of white boxes.

**Key characteristics:**
- SF Pro throughout, with tabular figures for anything that counts.
- One canvas on every page, pale lilac by day and deep violet after dark. White is for things that sit on it, never for the page.
- Bands and hairlines, never cards. The only tinted containers are callouts that need an answer.
- Controls drawn the way AppKit draws them (raised segments on a sunken track, pop-up buttons, stock switches), but in violet instead of the Mac's accent colour.
- A unified-toolbar top: the app's name beside the traffic lights, and a four-place tab bar under it.

## Colors

The Lilac palette: one violet accent, raspberry for danger, blue for breaks, and amber for "needs your answer", on a canvas that only ever changes with the appearance, never with the page.

### Primary
- **Violet** (`violet`, `violet-dark`; `flAccentDeep`): the one voice. The filled primary button, focus outlines, the minute ruler's needle and the minutes under it, today's bar, text buttons ("Allow…", "Open Quietwhile"), switches when on, selected schedule days.
- **Quiet Violet** (`violet-quiet`, `violet-quiet-dark`; `flAccent`): pressed primary buttons, a hovered day's bar, the current session bead.
- **Muted Violet** (`violet-muted`, `violet-muted-dark`; `flAccentMuted`): past days' bars. It is Quiet Violet at half strength on the canvas, mixed ahead rather than drawn translucent, so a goal or grid line passes behind a bar instead of showing through it. With Increase Contrast on it becomes Quiet Violet.
- **Violet Wash** (`violet-wash`, `violet-wash-dark`; `flAccentSoft`): the accent at 16% on the canvas, for the Strict chip when on, selected break-suggestion chips, and the info callout.
- **On Violet** (`on-violet`, `on-violet-dark`): words on a violet fill. White by day; ink after dark, where the violet is light.

### Secondary
- **Danger** (`danger`, `danger-dark`), as fill and as words: anything you would regret. Destructive buttons, the emergency exit, "Got stuck", abandoned blocks, "quitting ends its calls".
- **Rest** (`rest`, `rest-dark`), as fill and as words: breaks. The minute ruler during a break, the break guide, the status corner during a break. **Rest Surface** sits behind the break-guide preview in Settings.

### Tertiary
- **Amber** (fill) and **Amber Ink** (words): needs your answer. A browser that hasn't allowed guarding (the dot on the Blocked tab, the line above the Focus page's guard line), the login hint on Schedules, "Made progress".

### Categories
- Eight colours, given out in the order of the category list: sky, green, orange, indigo, olive, orchid, teal, rose. The ninth category starts again at sky. The list only grows at the end, so a category keeps its colour (`flCategoryInk`, `flCategoryWash`).
- **Ink** is the category's name, wherever it is written: on the Focus page, in History, in the last run's recap. **Wash** is the pill behind the chosen one. A name no longer in the list is soft ink.
- All eight share one lightness (OKLCH 0.48 by day, 0.81 after dark), so none is louder. As words they hold 4.5:1 on the canvas, on their wash and on a hovered row; with Increase Contrast on they go further.

### Neutral
- **Canvas** (`canvas`, `canvas-dark`): the window, every page, the same everywhere. `#F8F4FF` by day, `#16121F` after dark.
- **Surface** (`surface`, `surface-dark`): one step towards you, for the few things that float: the weekly chart's hover card and the floating HUD.
- **Ink** (`ink`, `ink-dark`): primary text.
- **Soft Ink** (`soft-ink`, `soft-ink-dark`): secondary text, unselected tabs, column headings, captions. Holds at least 4.5:1 on the canvas.
- **Hairline**: every divider, band rule and column rule. Ink at 14%.
- **Field** and **Field Edge**: text fields, pop-up buttons, the shortcut recorder. The edge is firmer than a hairline because it marks something you can type in or click.
- **Sunken**: tracks pressed into the canvas. The tab bar, segmented controls, the search field, unselected day chips, hovered rows.
- **Chip** (`chip`, `chip-dark`): the selected tab or segment, and secondary buttons. White by day.

### Named Rules
**The White Is Raised Rule.** White means something sits on the canvas: a field, a chip, a hover card. The page itself is always lilac.

**The One Canvas Rule.** Every page has the same canvas. A page doesn't announce itself with a colour; its title and its tab do.

**The One Voice Rule.** Violet is the only filled accent on a screen, and a screen has one filled button. Everything else is a raised chip, quiet text, or a text button.

**The Ink Shade Rule.** Amber is a fill colour. As words, glyphs or small dots, use `amber-ink`, which clears 4.5:1 on the canvas. Danger and rest clear it as they are.

**The Meaning Holds Rule.** Danger always means regret, rest blue always means a break, amber always means "needs your answer", and violet means focus and success. A check-in's outcome follows it: "Goal done" in violet, "Made progress" in amber, "Got stuck" in danger, never stuck in the colour of success.

**The Name Tag Rule.** A category colour only ever sits on that category's name, so the word always says what the colour does. It never fills a button, marks a state or colours a chart that isn't about categories. A new one keeps at least 15° of OKLCH hue from violet, rest, amber and danger.

**The Increase Contrast Rule.** With Increase Contrast on, soft ink becomes ink at 86%, hairlines to 40% and field edges to 50%. The faintness is a choice for calm, never a requirement.

## Typography

**Font:** SF Pro, the macOS system font, at every size. No serif, no custom face, no spaced capitals.

**Character:** Apple's own hierarchy: weight and size together. Bold for titles and the time, semibold for headings, regular for everything you read, soft ink for everything secondary. Numbers that count use tabular figures, so they never jitter.

### Hierarchy
- **Timer** (700, tabular): the countdown. 136px semibold on the Focus page, tracked −3.5% (92px during a break in a short window), 64px on overlays, 46px in the menu-bar popover, 30px in the HUD.
- **Large Title** (700, 26px): page titles: "Blocked", "Schedules", "Stats", "Settings".
- **Display** (700, 20px): sheet titles and empty states. The Focus page's title, the goal, is 20px semibold.
- **Title** (600, 15px): section headings inside a page ("When time is up", "What pulls you away").
- **Figure** (700, 24px, tabular): a number standing alone with its label, as on Analytics and History.
- **Headline** (600, 13px): emphasised labels and callout titles.
- **Body** (400, 13px): rows, fields, most copy.
- **Callout** (400, 12px): the description under a row's title, subtitles under page titles.
- **Caption** (400, 11.5px): footnotes and helper text.
- **Micro** (500, 11px): table column headings, chart axes, a figure's label.

### Named Rules
**The Weight Not Case Rule.** A heading is set apart by weight and size, in sentence case. Never uppercase with tracking.

**The Counted Number Rule.** A number that counts or changes uses tabular figures. It is set in the same SF Pro as the words around it, only heavier when it is the point.

## Layout

The main window (minimum 860 × 600, default 980 × 720) has no sidebar. The canvas runs edge to edge under a transparent titlebar.

**The top.** A 32px titlebar row holds the app's name (13px semibold) beside the traffic lights, where a unified toolbar puts its title; AppKit's own centred title is hidden. Under it, a 46px row holds the tab bar centred, with the status corner and the Settings gear on the right, 20px from the edge.

**Pages.** Content is inset 28px from the window's sides. A page header is a large title, an optional callout-size subtitle, any switcher under it, and at most one primary action on the right. Below it, the page is a stack of bands with 22px of air above and below, divided by full-width hairlines. Two columns in a band sit 24px either side of a vertical hairline. Lists are tables: micro column headings over a hairline, rows 46–50px tall, a hairline under each row, a sunken background on hover. A row never changes height or moves its text on hover (Blocked has its own rows, below). History groups its rows by day: the day and its focused time head the group and hold at the top while it scrolls, and a row leads with what the block was for.

**Focus.** One centre line, like a player: the goal as the title with its category under it, the time, the minute ruler, then one wide button between two round ones. The time, the ruler and the controls keep their places from setting a block up to the end of its break; only what they say changes. What is guarded sits on one line pinned to the foot of the page. Nothing here is a statistic: today's total and the streak are in the corner, the days and the blocks are in Stats. In the smallest window the usual states fit without scrolling.

**Blocked.** The same 660px column as Settings, with apps and then websites in one list, each under its own heading with a quiet "Add" button. The filter appears past eight entries and covers both.

**Settings.** One 660px column, centred, as System Settings keeps its panes. Groups are separated by full-width hairlines; inside a group, rows have their title and description on the left and their control on the right.

**Scrolling.** Scroll views fade their content out at the edges instead of cutting it, so nothing looks sliced where it passes under the header. When macOS is set to always show scroll bars, the bar takes its width from what scrolls and not from the header above it. Use `FLScrollView`, and `flPinnedInset()` on anything pinned over it, so headings stay above their columns.

Spacing follows a 4/8/16/24/32 scale.

## Elevation & Depth

Mostly flat. Depth comes from tone: tracks are sunken into the canvas, and chips and fields sit a shade above it, in white by day. Shadows are small, soft and only on things that are raised or float. Nothing glows. After dark, shadows go and edges do the work.

### Shadow Vocabulary
- **Raised chip** (black 12–14%, 2–3px blur, 1px down): the selected tab or segment.
- **Primary button** (black 16%, 5px blur, 2px down): the one filled button.
- **Push button** (black 5–6%, 1–2px blur, 1px down): secondary and inline buttons, pop-up buttons.
- **Hover card** (black 12%, 6px blur, 2px down): the weekly chart's day detail.
- **HUD** (black 14%, 8px blur, 3px down): the floating countdown, which sits over other apps.

### Named Rules
**The No Box Rule.** Separate with a hairline and air, never with a card. A tinted container is allowed only for a callout that needs an answer, and never for content.

## Shapes

Anything you press is a capsule: buttons, the tab bar and its chips, badges, schedule day chips. A segmented control is a rounded rectangle (9px track, 7px segment, 2px between them), as AppKit draws one. Fields, the filter, pop-ups and the shortcut recorder are 7px. In the app pile, the gap cut around each icon follows the icon's own corner. Callouts are 10px. Corners are continuous curves throughout.

Chart bars are slim with 5px rounded tops only.

## Components

### Buttons
- **Primary:** Violet capsule, On Violet text, 40px (52px by 208px for Start focus, 34px in page headers), the primary shadow; Quiet Violet when pressed.
- **Secondary:** a raised chip with a hairline edge and ink text (or rest blue for a break's own actions).
- **Destructive:** as Secondary with Danger text.
- **Quiet:** soft ink text, no chrome; a sunken capsule under the pointer. One that starts a column has its words on the column's edge (`flFlushLeading()`), and the capsule hangs into the margin.
- **Round:** a 52px sunken circle with a 17px glyph in ink and its caption under it in soft ink, for the two controls beside the Focus page's wide button. Violet wash with a violet glyph when it is a toggle that is on.
- **Text button:** Violet, 13px medium, never underlined ("Allow…", "Open Quietwhile"), with a sunken shape under the pointer. It is a button, not a link.
- **Inline:** a small raised capsule, 26px, for actions inside a row ("Show me", "Check Now", "Export CSV").
- **Disabled:** a sunken fill with faint soft ink. It never looks pressable.
- **Remove:** an icon in soft ink that turns Danger under the pointer (`FLRemoveButton`), so a list is never a column of red. Removing an app or a website offers Undo for ten seconds; deleting a schedule asks first.
- **Press:** a button shrinks to 96% while held, or 98% when it is as wide as its column. With Reduce Motion on, only the colour changes.
- **Reach:** small buttons take clicks past their edge: 6px around a text button, 4px around inline buttons, the Strict chip and the Settings gear. Use `flReach` inside the label and `flReachCancelled` on the button; a larger content shape alone does nothing on macOS. Two buttons' reach must never overlap.

### Segmented Controls
- A sunken rounded track with a 2px inset; the selection is a raised chip with ink semibold text and the chip shadow, 26px tall. Unselected segments are soft ink medium. Every segment is as wide as its semibold title, so the control keeps its size.
- The chip slides to the new choice on the tab bar's spring, and just moves with Reduce Motion on. What the choice shows swaps at once.
- An optional 6px Amber Ink dot after a segment's title means "needs your answer".
- Arrow keys step through the choices; VoiceOver hears one picker.
- Used instead of the stock picker, which paints the selection in the Mac's accent colour.

### Fields and Pop-ups
- Field fill, 1px Field Edge, 7px radius, body text in ink, placeholder in soft ink (`.flPrompt`). On focus the edge becomes Violet at 1.5px over 0.12s, never the system accent.
- The Focus page's title and a new category are the exception: they are typed where they are read, with no fill, edge or hover, only a Violet caret. Nothing moves when you click in. With no goal yet, the caret stands before the question instead of in the middle of it. Return, Escape or a click elsewhere on the page finishes.
- Pop-up buttons share the chrome, add the up-down chevron and a push-button shadow, and open a native menu. Lists of more than about five choices are pop-ups, not segmented controls.

### Switches
The stock switch at small size, tinted Violet.

### Navigation
- **Tab bar:** four places in a sunken capsule: Focus, Blocked, Schedules, Stats. Each tab is an SF Symbol and a 13px semibold title, 30px tall. The selected tab is a raised chip that slides between tabs on a critically damped spring (0.32s), and just moves with Reduce Motion on.
- **Stats** holds Analytics, Insights and History. A segmented switcher under the Stats title moves between them, and the tab reopens whichever you had last. The Window menu still lists all six pages under ⌘1–⌘6.
- **Needs-answer dot:** a 6px Amber Ink dot after "Blocked" when a browser hasn't allowed guarding. It must stay visible.
- **Settings:** a 32px round gear in the top right, sunken at rest, a raised chip when selected.

### Status Corner
Where you stand, set as type. The streak figure in 13px bold, then "day streak · 1h 40m today" in soft ink, shortening to fit beside the tabs. During focus, "Guarding" or "Strict" in Violet and the countdown; during a break, "Break" in rest blue. Someone coming back gets "Last focus Fri · 2h 55m", never a verdict. Clicking goes to Focus.

### Minute Ruler (signature)
A strip of minutes under the time, 520px wide and 9px to the minute, with a fixed 4px needle at the centre. Ticks are 2px wide: 10px tall, 18px on the fives, with a numeral under each ten. Minutes up to the needle are Violet (rest blue during a break), the rest soft ink, and both fall away towards the ends.

- **Before a block** it sets the length. It follows the pointer exactly, by drag or two-finger swipe. A throw carries on at the speed it was let go and lands on a five; placed by hand, it stays on the minute. It can be caught mid-flight, and past 1 and 480 minutes it gives way less and less. The trackpad taps on each five.
- **While a block or break runs** it winds down with the time and can't be moved.
- Arrow keys move it a minute. VoiceOver hears an adjustable value in fives. With Reduce Motion on, it goes straight to where it would land.
- Clicking the time opens the exact lengths: 25 / 5, 50 / 10, and a field for focus. The break is set from the cup. A field waits for a pause in the typing, then the time changes at once and the ruler slides to meet it.

### Category Picker
The block's category, under the goal: one word on its own wash. A click slides the other categories out beside it, in one line or two even ones, with a plus at the end for a new one. Choosing one puts the wash on it at once and folds the rest away on the 0.32s spring. Escape, a click elsewhere on the page or typing in the title folds them too. It opens in the gap above the time, so nothing is covered and nothing moves; only a third line would make room. With Reduce Motion on, the words fade and don't slide. While a block runs, it is the word alone.

### Guard Line
One line at the foot of the Focus page, always in view: the app pile, "Guards 3 apps, and 3 websites in Safari only." in ink, then the behaviour in soft ink ("Calls keep going."). Counts, because the icons already say which. What needs care is said in Danger in the same place ("Opening Discord ends its calls."). It wraps; it is never cut, because the end is the part that matters. The whole line opens Blocked. An unguarded browser adds an amber line above it with "Allow…". During a break it says what is free and until when.

### Daily Bars (Analytics)
Slim bars on a hairline baseline against a dotted daily-goal line labelled in the right gutter. Today is Violet, past days Muted Violet, future days dashed empty slots. A bar's value sits on a canvas-coloured pill, so the goal line passes behind it instead of through it. Hovering a day raises the hover card. Analytics' "Focus over time" follows the same grammar, with each date centred under its bar and today always labelled.

### Groups and Rows (Settings)
A group is a 15px semibold heading, then rows on the canvas with hairlines between them, then a caption footnote. A row is a 13px title with an optional 12px soft ink description on the left, and its control (switch, pop-up, segmented control, inline button) on the right, at least 44px tall.

### Figures
A label in micro, the number in Figure, an optional caption under it. A row of figures is divided by vertical hairlines, not boxed.

### Guarded Rows (Blocked)
One row per app or website, 62px: a 38px icon, the name in 14px semibold, and a sentence in callout size for what happens when you reach for it ("Covered by “Not now.” Calls keep going"), then a chevron and the switch. "Held back 3 times today" joins the sentence only when there is something to count. The sentence turns Danger when quitting the app would end its calls. A switched-off row's icon goes to half strength in its own colours, never gray, and its sentence starts with "Off."

- Clicking the row opens it in place on the 0.32s spring, one at a time: the behaviour as a segmented control, whether that is your default or a way back to it, and Remove. This is the one kind of row that changes height, and only when clicked.
- A well-known website shows its logo on a tile in its own colours, drawn like an app icon (`FLSiteIcon`, `SiteBrand`); any other shows its first letter. All of them ship with the app: fetching one would tell someone else what is guarded. Insights uses the same icons.
- "Add website" opens a field under the heading that stays for the next one until Done or Escape.
- An unguarded browser's callout sits at the top of Websites, and the page opens scrolled to it.
- Under the list, the note on supported browsers says what the permission is for, with a secondary button for each installed browser that hasn't allowed it yet ("Allow Safari…"). A button goes away once its browser is allowed.

### Callouts
The one tinted container: a 10px panel in amber (needs an answer), danger (something is wrong) or violet wash (information), with its glyph, a headline, an optional description, and the one action that settles it. Used for browser permission and the schedules login hint.

### Schedule warning

The minute before a schedule's first block, in the notch island: the schedule's name, what is about to start, and the countdown beside the notch. Three answers: **Start now** (filled), **In 10 minutes**, **Skip today** (quiet). A strict block shows a lock and says when it could next be ended. It stays until it is answered or the minute is up. With the island turned off, the same words come in a small floating window that never takes the keyboard, so a stray Return can't answer it.

### Schedules, empty

Three ready-made schedules in a 460px column: the name, its days and hours, and a quiet "Add". The page's filled button stays "Add schedule".

### Menu-bar Popover
A small Focus page, 300px wide, on the system's own popover material (so the panel and its arrow are one surface), following the app's appearance setting. The phase, the countdown at 46px, a progress bar while a block runs, the guard row, one full-width action (Start focus, End session, or a plain line when strict), then Today and Streak as figures divided by a hairline, and "Open Quietwhile" / "Pin HUD" as text buttons.

### Start and Strict
- **Start focus** is the page's one filled button and answers Return, except while the goal is being typed. Under it, when the block would end.
- To its left, the break after the block: a cup that opens the usual lengths, with "Custom…" for any other up to 60 minutes; to its right, **Strict**: an open lock, or a closed violet one on violet wash when on. It is disabled when a strict run or schedule makes the block strict anyway. A schedule has the same choice as a chip beside its name.
- When the next block is strict, the button reads **Start strict block**, Return does nothing, and the line under it says when the block can be ended and how long the emergency exit waits. Room for that line is always kept, so nothing moves when Strict is switched.
- While a block runs, the time is the loud thing: End session is secondary, with 5 more minutes on its left and Skip to break on its right. In a strict block the middle is a plain line, "Strict until 7:34 PM", and the right is the emergency exit.

### The Break
- The suggestion takes the title's place, with how to do it underneath, and once it is done, how often you have. Its guide sits between the ruler and the controls. Nothing during a break is a filled button.
- The guide does what its words say: a breathing suggestion carries its own count, and the circle follows it.
- The guide offers its own rest blue Start first; "Did it" appears once there is something to have done.
- The check-in is one row at the top, and one tap: three outcomes, nothing preselected, saved on the pick.

## Do's and Don'ts

### Do:
- **Do** set everything in SF Pro, with weight and size doing the hierarchy.
- **Do** keep one lilac canvas on every page.
- **Do** separate with hairlines and air: full-width rules between bands, vertical rules between columns, row rules in lists and groups.
- **Do** put a setting's title and description on the left and its control on the right.
- **Do** keep one filled Violet button per screen.
- **Do** use the app's controls (FLSegmentedControl, FLMenuPicker, FLSwitch, the field modifier, FLActionButtonStyle) so nothing shows up in the Mac's accent colour.
- **Do** give every colour a light and a dark value and check both, including the popover.
- **Do** say what a block guards, and that calls keep going, directly above Start.
- **Do** keep the amber needs-answer dot visible whenever a page needs the person's OK.

### Don't:
- **Don't** put content in cards or boxes. A callout that needs an answer is the only tinted container.
- **Don't** use white for a page or a window background.
- **Don't** change the canvas colour per page.
- **Don't** use a serif, or uppercase-and-tracked labels, for headings.
- **Don't** underline actions; a text button is violet text, nothing more.
- **Don't** use danger, rest or amber for decoration; they mean regret, rest and needs-an-answer.
- **Don't** cut content off under the header; fade it.
- **Don't** let a strict block start on Return, or make a running block's loudest control a way out.
- **Don't** greet a returning person with zeros or a lapsed streak; lead with what they last did.
- **Don't** hide a control at opacity 0; it drops out of the accessibility tree. Use a trace of opacity, switch off hit-testing, and show it whenever it has keyboard focus.
