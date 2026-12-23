---
order: 2
title: "How to block Discord on a Mac without leaving the call"
h1: "How to block Discord on a Mac without leaving the call"
link: "Block Discord without leaving the call"
description: "Hide Discord instead of closing it and the voice call keeps going. How to do it with ⌘H, or with a free Mac app that stops you clicking back in."
answer: "Hide Discord instead of closing it: press ⌘H and the window goes away while the voice call carries on. To stop yourself clicking back in, guard it with Quietwhile, which hides Discord again each time you open it during a focus block."
checked: 2026-12-23
demo: true
---

## Why most blockers end the call

A Discord call lives inside the Discord app. A blocker that closes the app hangs up for you, and one that cuts off its connection does the same. Hiding is different. macOS takes the window away and the app keeps running, with its sound and your microphone still connected.

## Set it up

1. [Download Quietwhile](https://github.com/orlandoascanio/LockInApp/releases/latest/download/Quietwhile.dmg) and open it. It’s free, and there’s no account to make.
2. On the **Blocked** page, choose **Add app** and pick Discord.
3. Leave it on **Guard Screen**. Don’t pick Quit App, because that one ends the call.
4. Join your call in the Discord app.
5. Go to **Focus**, set a length, and press **Start focus**.

If you open Discord before the time is up, the screen says “Not now.” and your friends are still talking. If you need something in there, **Allow 5 minutes** opens it and then guards it again.

## Take the call in the app, not in a browser tab

This only works with the Discord app. In a browser, the call belongs to the tab. Quietwhile guards a website by replacing the page, so if discord.com is on your list, a call in that tab ends when you switch to it.

## Quiet the notifications too

A hidden app can still send notifications, and Quietwhile doesn’t turn Discord’s off. The simplest fix is a macOS Focus, such as Do Not Disturb. You can also have that Focus start your block. In **System Settings › Focus**, pick it, then add Quietwhile under **Focus Filters**.

## When this is the wrong fix

- **The talking is what distracts you.** Hiding the window won’t help. Leave the call, or mute it for one block.
- **You drift to Discord on your phone.** Quietwhile only covers your Mac.
- **You share your screen or use push to talk.** I haven’t tested every setup, so try yours with a friend first.
