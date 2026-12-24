#!/usr/bin/env bash
# Build, sign with Developer ID, notarize, and package Quietwhile as a DMG, then
# sign it for Sparkle and write the appcast.
#
#   Scripts/release.sh            # version from the latest vX.Y.Z tag
#
# One-time setup (see Scripts/release/README.md):
#   1. A "Developer ID Application" certificate in your keychain.
#   2. xcrun notarytool store-credentials LockIn-Notary --apple-id <you> --team-id VW98Z8698B
#   3. Scripts/release/setup_sparkle.sh
#
# Output lands in build/release/: Quietwhile-<version>.dmg and appcast.xml. Upload
# both to a GitHub release; the app's feed points at the latest release.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="Quietwhile"
TEAM_ID="VW98Z8698B"
NOTARY_PROFILE="${NOTARY_PROFILE:-LockIn-Notary}"
REPO="orlandoascanio/LockInApp"
OUT="$ROOT_DIR/build/release"
ARCHIVE="$OUT/$APP_NAME.xcarchive"
DERIVED="$ROOT_DIR/build/DerivedData"

cd "$ROOT_DIR"

fail() { echo "✗ $*" >&2; exit 1; }
step() { echo; echo "▸ $*"; }

# --- Preflight: fail before a long build, not after it ---------------------

[[ -z "$(git status --porcelain)" ]] || fail "Commit or stash your changes first — a release should match a commit."
TAG="$(git describe --tags --exact-match --match 'v[0-9]*' 2>/dev/null)" \
    || fail "HEAD has no vX.Y.Z tag. Tag it first: git tag v0.2.0"
VERSION="${TAG#v}"
BUILD_NUMBER="$(git rev-list --count HEAD)"
COMMIT="$(git rev-parse --short HEAD)"
NOTES="$(awk -v version="$VERSION" '/^## /{found = ($2 == version); next} found' CHANGELOG.md)"
[[ -n "${NOTES//[[:space:]]/}" ]] \
    || fail "CHANGELOG.md has nothing under '## $VERSION'. People see that text when the app offers them the update."

IDENTITY="$(security find-identity -v -p codesigning | grep "Developer ID Application: .*($TEAM_ID)" | head -1 | awk '{print $2}')"
[[ -n "$IDENTITY" ]] \
    || fail "No 'Developer ID Application' certificate for team $TEAM_ID. Create one at developer.apple.com › Certificates."
xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1 \
    || fail "No notarytool profile '$NOTARY_PROFILE'. Run: xcrun notarytool store-credentials $NOTARY_PROFILE --apple-id <your Apple ID> --team-id $TEAM_ID"
grep -q 'SPARKLE_PUBLIC_KEY: ""' project.yml \
    && fail "Sparkle isn't set up, so this release could never update itself. Run Scripts/release/setup_sparkle.sh"

rm -rf "$OUT"
mkdir -p "$OUT"
xcodegen generate --quiet

# --- Archive and export -----------------------------------------------------

step "Archiving $APP_NAME $VERSION ($BUILD_NUMBER)"
xcodebuild archive \
    -project "$APP_NAME.xcodeproj" \
    -scheme "$APP_NAME" \
    -configuration Release \
    -derivedDataPath "$DERIVED" \
    -archivePath "$ARCHIVE" \
    -destination 'generic/platform=macOS' \
    MARKETING_VERSION="$VERSION" \
    CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
    QUIETWHILE_SOURCE_COMMIT="$COMMIT" \
    CODE_SIGN_IDENTITY="Developer ID Application" \
    OTHER_CODE_SIGN_FLAGS="--timestamp" \
    | grep -E "error:|ARCHIVE (SUCCEEDED|FAILED)" || true
[[ -d "$ARCHIVE" ]] || fail "Archive failed."

step "Exporting with Developer ID"
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE" \
    -exportPath "$OUT/export" \
    -exportOptionsPlist "$ROOT_DIR/Scripts/release/ExportOptions.plist" \
    | grep -E "error:|EXPORT (SUCCEEDED|FAILED)" || true
APP="$OUT/export/$APP_NAME.app"
[[ -d "$APP" ]] || fail "Export failed."
codesign --verify --deep --strict --verbose=2 "$APP"

# --- DMG --------------------------------------------------------------------

step "Building the DMG"
DMG="$OUT/$APP_NAME-$VERSION.dmg"
STAGING="$OUT/dmg"
mkdir -p "$STAGING"
cp -R "$APP" "$STAGING/"
ln -s /Applications "$STAGING/Applications"
hdiutil create -volname "$APP_NAME $VERSION" -srcfolder "$STAGING" -ov -format UDZO "$DMG" >/dev/null
codesign --sign "$IDENTITY" --timestamp "$DMG"

# --- Notarize ---------------------------------------------------------------

step "Notarizing (usually a few minutes)"
xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG"
spctl --assess --type open --context context:primary-signature -v "$DMG"

# --- Sparkle ----------------------------------------------------------------

step "Signing for Sparkle and writing the appcast"
# A copy with no version in its name, so a website can link to
# releases/latest/download/Quietwhile.dmg and never need editing. It's made after
# the appcast: generate_appcast would list a second DMG as a second update.
STABLE_DMG="$OUT/$APP_NAME.dmg"
rm -f "$STABLE_DMG"
SPARKLE_BIN="$(find "$DERIVED/SourcePackages/artifacts" -type d -path '*Sparkle/bin' | head -1)"
[[ -x "$SPARKLE_BIN/generate_appcast" ]] || fail "Sparkle's tools weren't found in $DERIVED/SourcePackages."
# Named after the DMG, so generate_appcast takes it as this version's notes.
NOTES_FILE="$OUT/$APP_NAME-$VERSION.md"
printf '%s\n' "$NOTES" > "$NOTES_FILE"
"$SPARKLE_BIN/generate_appcast" \
    --embed-release-notes \
    --full-release-notes-url "https://github.com/$REPO/releases" \
    --download-url-prefix "https://github.com/$REPO/releases/download/$TAG/" \
    -o "$OUT/appcast.xml" \
    "$OUT"

cp "$DMG" "$STABLE_DMG"
rm -rf "$STAGING" "$OUT/export"
echo
echo "✓ $DMG"
echo "✓ $STABLE_DMG"
echo "✓ $OUT/appcast.xml"
echo
echo "Next: push the tag, then create the GitHub release $TAG with all three files."
echo "Pushing first keeps gh from tagging whatever main is on GitHub instead of this build."
echo "  git push origin main $TAG"
echo "  gh release create $TAG \"$DMG\" \"$STABLE_DMG\" \"$OUT/appcast.xml\" --title \"$APP_NAME $VERSION\" --notes-file \"$NOTES_FILE\""
