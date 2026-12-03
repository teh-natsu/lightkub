#!/usr/bin/env bash
# Stage the LightKub Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.lightkub-nightly"
mv "$stage/bin/lightkub" "$stage/bin/.lightkub-nightly/lightkub"
mv "$stage/bin/lightkub-cli" "$stage/bin/.lightkub-nightly/lightkub-cli"
cp "$here/nightly-arch-launch.sh" "$stage/bin/lightkub"
cp "$here/nightly-arch-launch.sh" "$stage/bin/lightkub-cli"
chmod 755 "$stage/bin/lightkub" "$stage/bin/lightkub-cli"

# Leave share/ at the canonical io.github.teh_natsu.lightkub IDs so arch-package.sh derives
# io.github.teh_natsu.lightkub.nightly and performs the nightly renames cleanly without double-suffixing.
# Swap the hicolor icon content to the Nightly badge under the canonical name so arch-package.sh
# renames it to io.github.teh_natsu.lightkub.nightly.png.
app_id=io.github.teh_natsu.lightkub
if [ -d "$stage/share/icons/hicolor" ]; then
  nightly_icon="$here/../../assets/app-icon/lightkub-nightly.png"
  if [ -f "$nightly_icon" ]; then
    rm -rf "$stage/share/icons/hicolor"
    install -Dm644 "$nightly_icon" "$stage/share/icons/hicolor/256x256/apps/$app_id.png"
  fi
fi
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
