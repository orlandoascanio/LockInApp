# Shipping a Quietwhile release

Everything here is one-time setup except the last section.

## 1. Developer ID certificate

Notarization needs a **Developer ID Application** certificate. An
*Apple Development* one is fine for local builds but not for anything you hand
to someone else.

Xcode › Settings › Accounts › your team (VW98Z8698B) › Manage Certificates ›
**+** › Developer ID Application. Check it arrived:

```bash
security find-identity -v -p codesigning | grep "Developer ID Application"
```

## 2. Notarization credentials

Create an app-specific password at account.apple.com › Sign-In and Security ›
App-Specific Passwords, then store it in your keychain under a profile name
the release script knows. It prompts for the password, which then lives in
your keychain rather than in any file:

```bash
xcrun notarytool store-credentials LockIn-Notary --apple-id YOUR_APPLE_ID --team-id VW98Z8698B
```

## 3. Sparkle signing key

```bash
Scripts/release/setup_sparkle.sh
```

This creates the key updates are signed with (private half in your login
keychain — back it up) and writes the public half into `project.yml`. Commit
that change. Builds without a key simply have no updater.

The app looks for updates at
`https://github.com/orlandoascanio/LockInApp/releases/latest/download/appcast.xml`,
so the repository's releases have to be public for installed copies to see
them.

## 4. Each release

In `CHANGELOG.md`, rename `## Unreleased` to `## X.Y.Z (YYYY-MM-DD)` and commit
it. People see that section when the app offers them the update. Then:

```bash
git tag vX.Y.Z
Scripts/release.sh
git push origin main vX.Y.Z
gh release create vX.Y.Z build/release/Quietwhile-X.Y.Z.dmg build/release/Quietwhile.dmg build/release/appcast.xml --title "Quietwhile X.Y.Z" --notes-file build/release/Quietwhile-X.Y.Z.md
```

Push the tag before `gh release create`. Otherwise `gh` creates the tag on
whatever `main` is on GitHub, which may not be the commit the DMG was built
from.

`release.sh` refuses to run on uncommitted changes, an untagged commit, a
version with no section in `CHANGELOG.md`, or missing credentials, before it
spends any time building. It archives with Developer ID and a secure timestamp,
packages a DMG, notarizes and staples it, signs it for Sparkle, and writes
`appcast.xml` with the changelog section inside. The same section goes to
`Quietwhile-X.Y.Z.md`, which `--notes-file` uses as the GitHub release notes.

`Quietwhile.dmg` is the same DMG without the version in its name. Attaching it to
every release keeps
`https://github.com/orlandoascanio/LockInApp/releases/latest/download/Quietwhile.dmg`
pointing at the newest build, which is what the download buttons on
quietwhile.app and orlandoascanio.com/products/quietwhile use.
