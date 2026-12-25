<p align="center">
  <img src="docs/images/icon.png" width="96" height="96" alt="Quietwhile app icon">
</p>

<h1 align="center">Quietwhile</h1>

<p align="center">
  <strong>Your friends are on the call. Quietwhile lets you stay.</strong><br>
  A native macOS focus app that guards apps and websites during focus blocks, without ending your Discord call.
</p>

<p align="center">
  <a href="https://quietwhile.app">Website</a> ·
  <a href="https://www.orlandoascanio.com/products/quietwhile">Demo video</a> ·
  macOS 14+ · Swift, SwiftUI, AppKit · MIT
</p>

![Quietwhile's Focus page with a block running: a countdown ring, the goal, the guarded apps, and the last seven days](docs/images/focus.png)

| Dark mode | A break, with something to do |
|---|---|
| ![Quietwhile in dark mode](docs/images/focus-dark.png) | ![A Quietwhile break suggesting the 20-20-20 rule](docs/images/break.png) |

Quietwhile lives in the menu bar and runs focus and break blocks. When you open a guarded app during focus, **Guard Screen** hides it and shows a full-screen "Not now." The app keeps running in the background, so a Discord call can carry on. 

No account and no cloud. The only thing that goes online is the update check.

> **Status:** early build. [Download the signed, notarized DMG](https://github.com/orlandoascanio/LockInApp/releases/latest/download/Quietwhile.dmg) from the latest release, or build it from source below.

## Features

- **Focus and break timer** with `25 / 5`, `50 / 10`, and custom durations, a goal and category per block, and a check-in on each break. Every fourth break is a long one.
- **+5 minutes** on a focus block or a break.
- **The notch island**: when a block or a break ends, the notch opens with what's next.
- **Guarded apps**: Guard Screen, Hide Only, or Quit App, set globally or per app.
- **Guarded websites**, without a browser extension (see below).
- **Strict mode**: a block you can't back out of.
- **Schedules**: focus that starts itself, such as weekdays from 9:00 to 12:00.
- **Global keyboard shortcuts** to start, stop, and skip from any app.
- **Break suggestions**: stretch, water, 20-20-20 for your eyes, a walk, push-ups, and more.
- **Autopilot**: if a finished break goes unanswered, Quietwhile takes the screen back, counts down, and starts the next block.
- **Widget** for the desktop and Notification Center.
- **Shortcuts actions and a Focus filter**.
- **Light and dark appearance**, following macOS or your own choice.
- **Stats**: analytics, insights into how focus goes for you, and a history you can export as CSV or JSON.
- **A floating HUD** that keeps the countdown above every window, and **Sparkle auto-updates** in release builds.

## Websites

Add sites on **Blocked › Websites**, either a whole site (`youtube.com`, which covers `m.youtube.com` too) or a section (`reddit.com/r/all`). Pasting a full link blocks its whole site.

During focus, while a supported browser is frontmost, Quietwhile asks it for the current tab's address about once a second through Apple Events. If the address is guarded, Quietwhile replaces the page with its own "Not now" page. When focus ends, tabs it replaced go back to the address they were on. Quietwhile never reads page contents or history. There's no extension, no `/etc/hosts` edit, and no network filter.

Works in Safari, Chrome, Arc, Brave, Edge, Vivaldi, Opera, and Chromium. macOS asks once per browser whether Quietwhile may control it. If you said no, the Websites tab shows a link to **Privacy & Security › Automation**. Firefox has no scripting access to its tabs, so it can't be covered this way.

## Strict mode

Turn it on for every block in **Settings › Strict mode**, or per schedule. During a strict focus block:

- **End**, **Skip**, and **Allow 5 minutes** are gone from the guard screen, the HUD, the menu bar, the shortcuts, Shortcuts actions, and the widget.
- You can add to the Blocked list but not remove from it, switch anything off, or loosen the guarding behavior.
- **Quitting is refused**, whether from ⌘Q, the Dock, or a script. Logging out, restarting, or shutting down still works, and the block picks up afterwards if there's time left.
- **If Quietwhile is force-quit, it reopens and carries on.** A small launch agent in `~/Library/LaunchAgents` runs only while a strict block is active and relaunches Quietwhile if it disappears. Quietwhile removes the agent when nothing can start a strict block any more.

The **emergency exit** asks you to type a sentence exactly, then waits (2 minutes by default). The block is logged as cancelled. Breaks are never strict.

## Schedules

Create them on the **Schedules** page: pick days, a start and end time (overnight windows work), and optionally make them strict. With none yet, the page offers three to start from. The first block is announced a minute ahead, with **Start now**, **In 10 minutes** and **Skip today**; after it, each break rolls straight into the next block. When you end a session inside a window, choose **Resume in 30 Minutes** or **Done for Today**. **Resume** on the Schedules page takes it up again sooner. A block still running when the window closes gets to finish.

Schedules only run while Quietwhile is open, so turn on **Open Quietwhile at login** (in Settings, or from the prompt on the Schedules page).

## Keyboard shortcuts

These work from any app and need no Accessibility permission. Change or clear them in **Settings › Shortcuts**.

| Action | Default |
|---|---|
| Start focus | ⌃⌥⌘S |
| End session | ⌃⌥⌘E |
| Skip to break | ⌃⌥⌘N |
| Add 5 minutes | ⌃⌥⌘= |
| Show Quietwhile | ⌃⌥⌘O |

Skip ends focus early and starts the break. The block is logged with the minutes you actually worked, and under a minute counts as cancelled. During a break, skip starts the next block.

## When time is up

When a block or a break ends, the notch opens with what's next: the break and a suggestion for it, or **Start focus**, **+5 min break**, and **End cycle**. A minute before focus ends it offers five more minutes. It never takes keyboard focus. On a Mac without a notch it drops from the top of the menu bar. Turn it off in **Settings › When time is up** to get a window at the end of each break instead. Focus ending and break ending each have their own sound.

## Breaks

Every fourth block of a run ends in a 15-minute break instead of the usual one. **Settings › Long break** changes how often and how long, or turns it off.

Each break suggests one thing to do: rest your eyes (20-20-20), drink water, stretch, walk (on breaks of 5 minutes or more), breathe, reset your posture, or do push-ups or squats. The suggestion appears in the break notification, on the Focus page, and in the HUD. Choose which kinds appear in Settings. There's also an optional silent 20-20-20 reminder every 20 minutes inside long focus blocks.

## Stats

The **Stats** tab has three views:

- **Analytics**: focus time over 7, 30, or 90 days, a year, or dates you choose.
- **Insights**: what pulls you away and how far into a block, when focus holds, which block lengths you finish, and what came of your goals. It can also show which apps and websites were in front during focus. That part is off until you turn it on, and keeps only totals.
- **History**: every block, grouped by day.

All of it is worked out on your Mac from your own blocks. Reaches and focus time can be cleared from Insights.

## Widget

Add it from the desktop's **Edit Widgets** menu or from Notification Center. It comes in small and medium sizes and shows the time left (live), your goal, today's focus, your streak, the week, and the next schedule. Its button starts, stops, or skips. During a strict block it shows **Locked** instead.

## Shortcuts and Focus modes

Quietwhile adds **Start Focus** (with optional minutes and strict), **Stop Focus**, **Skip to Next Phase**, **Add Five Minutes**, and **Get Focus Status** to the Shortcuts app and Spotlight.

To tie Quietwhile to a macOS Focus, go to **System Settings › Focus**, pick a Focus, then **Focus Filters › Add Filter › Quietwhile**. Turn on **Start a focus block**, and optionally **Use strict mode** and **End the block when this Focus turns off**.

## Requirements

- macOS 14 or newer
- Xcode (the app, its widget, and its App Intents build through an Xcode project)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

## Build and run

Run the core tests (timer, persistence, blocking rules, schedules, strict mode, website matching):

```bash
swift test
```

Build `build/Quietwhile.app`, signed with whichever certificate you have for the project's team (Apple Development if there is one, otherwise Developer ID):

```bash
Scripts/build_app.sh
```

Build it and put it in `/Applications`:

```bash
Scripts/install_app.sh
```

To open the project in Xcode, generate it first. `Quietwhile.xcodeproj` is generated from `project.yml` and not committed.

```bash
xcodegen generate && open Quietwhile.xcodeproj
```

To try a build against throwaway data instead of your real settings and history, run it with `QUIETWHILE_DATA_DIR`:

```bash
QUIETWHILE_DATA_DIR=/tmp/quietwhile-test build/Quietwhile.app/Contents/MacOS/Quietwhile
```

## Releases

`Scripts/release.sh` archives with Developer ID, builds a DMG, notarizes and staples it, signs it for Sparkle, and writes `appcast.xml`. One-time setup (a Developer ID certificate, notarization credentials, and a Sparkle key) is in [Scripts/release/README.md](Scripts/release/README.md). Builds without a Sparkle key simply have no updater.

Every release must attach three files: the versioned DMG, `Quietwhile.dmg` (the same DMG without the version in its name), and `appcast.xml`. The download buttons on [quietwhile.app](https://quietwhile.app) and [orlandoascanio.com/products/quietwhile](https://www.orlandoascanio.com/products/quietwhile) point at `releases/latest/download/Quietwhile.dmg`, so a release without `Quietwhile.dmg` makes them 404. Push the tag first.

```bash
git push origin main vX.Y.Z
gh release create vX.Y.Z build/release/Quietwhile-X.Y.Z.dmg build/release/Quietwhile.dmg build/release/appcast.xml --title "Quietwhile X.Y.Z" --notes-file build/release/Quietwhile-X.Y.Z.md
```

## Blocking behavior

Quietwhile observes macOS app activation events. During focus, if a guarded app becomes active, Quietwhile reacts immediately.

- **Guard Screen**: hides the app, shows the guard overlay, and lets the app keep running in the background.
- **Hide Only**: hides the app without showing the guard overlay.
- **Quit App**: asks the app to quit. This only happens when selected explicitly.

Guarding only runs during focus. It stops during break, break-ended, idle, completed, and cancelled states.

Protected apps are never hidden or quit and cannot be added: Finder, Dock, System Settings / System Preferences, Terminal, loginwindow, WindowServer, and Quietwhile itself.

## Storage

Quietwhile stores everything locally in `~/Library/Application Support/Quietwhile/`:

- `config.json`: settings, blocked apps and sites, schedules
- `session-state.json`: the running block, if any
- `session-history.jsonl`: one line per block
- `block-activity.json`: today's guard counts
- `reach-log.jsonl`: each time a guarded app or site was reached for, for Insights
- `focus-time.jsonl`: seconds per app and website in each block, only if you turn that on in Insights
- `break-activity.json`: break suggestions made and done
- `onboarding-progress.json`: first-use dates and counts (see [docs/onboarding.md](docs/onboarding.md))

The widget reads a small snapshot in the app-group container (`~/Library/Group Containers/VW98Z8698B.com.lockin.shared/`). Config and session state use atomic writes. If either becomes invalid, Quietwhile keeps a timestamped `.invalid-*` copy and recovers with safe defaults. Configs from older builds load as-is, including goals and categories from the old Stream settings.

## Project layout

```text
project.yml          XcodeGen spec for the app and widget targets
Package.swift        FocusLockCore and its tests, and the UIConcepts gallery
FocusLock/
├── App/             AppKit shell, controller, notch island, hotkeys, intents, watchdog, updater
├── UI/              SwiftUI pages
├── Widget/          WidgetKit extension
├── Core/            Timer, storage, blocking, website guard
├── Models/          Config, sessions, schedules, strict mode, suggestions, insights
├── Supporting/      Info.plist and entitlements (generated from project.yml)
└── Tests/
Scripts/             Build, install, and release
site/                quietwhile.app, built with Astro
docs/                Screenshots and notes on first use
UIConcepts/          Early design mockups, not part of the app
```

The core logic lives in `FocusLockCore` so timer recovery, persistence, blocking rules, schedules, strict mode, and website matching can be tested without launching the UI.

## Stream mode

The study/work-with-me streaming features (audience window, chat wall, Twitch connection) were removed to keep Quietwhile focused on solo work. The last version with them is on the `archive/stream` branch and the `stream-final` tag.

## License

[MIT](LICENSE).

The website logos are from [Simple Icons](https://simpleicons.org) (CC0). They are trademarks of their owners, shown only to identify the sites, and don't imply any endorsement.

## Known limitations

- Website guarding covers the frontmost browser tab in the browsers listed above, not Firefox and not other apps' web views.
- Quit App mode uses normal app termination, not force quit.
- Strict mode is strong friction, not a cage: someone determined can still unload the launch agent from Terminal or restart the Mac.
