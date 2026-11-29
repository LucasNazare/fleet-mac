#!/usr/bin/env bash
# Build fleet.app and install it into /Applications (fleet.yml's deployCommand runs this
# after each Ship). The running fleet keeps the old version until you quit and reopen it.
set -euo pipefail
cd "$(dirname "$0")/.."
source "$HOME/.cargo/env" 2>/dev/null || true

npm run tauri build -- --bundles app
APP="src-tauri/target/release/bundle/macos/fleet.app"
DST="/Applications/fleet.app"

# Never write over the running bundle in place: copy next to it, then swap with renames
# (a running app keeps working after its bundle is renamed).
rm -rf "$DST.new" "$DST.old"
ditto "$APP" "$DST.new"
[ ! -e "$DST" ] || mv "$DST" "$DST.old"
mv "$DST.new" "$DST"
# fleet.app.old (the version still running) is removed by the next install.
echo "Installed $(defaults read "$DST/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo fleet) at $DST. Quit and reopen fleet to run it."
