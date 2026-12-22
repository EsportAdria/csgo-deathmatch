#!/usr/bin/env bash
# Builds the release zip a CS:GO server installs from the panel.
# Usage: scripts/build-release.sh <sourcemod dir> <version> <output dir>
# <sourcemod dir> is addons/sourcemod of a SourceMod 1.12 package.
set -euo pipefail
sm=$(realpath "$1") version=$2; mkdir -p "$3"; out=$(realpath "$3")
root=$(realpath "$(dirname "$0")/..")
stage=$(mktemp -d); trap 'rm -rf "$stage"' EXIT
base=$stage/addons/sourcemod
mkdir -p "$base"/{plugins,scripting,configs}
cd "$root/scripting"
"$sm/scripting/spcomp64" deathmatch.sp -i include -i . -i "$sm/scripting/include" -o "$base/plugins/deathmatch.smx"
cp -r deathmatch.sp deathmatch include "$base/scripting/"
cp -r "$root/translations" "$base/"
cp -r "$root/configs/deathmatch" "$base/configs/"
# The map and time based loader is not shipped, so its config is not either.
rm "$base/configs/deathmatch/config_loader.ini"
cp "$root/LICENSE" "$base/scripting/deathmatch/LICENSE"
find "$stage" -exec touch -d "@$(git -C "$root" log -1 --format=%ct)" {} +
zip=$out/csgo-deathmatch-$version.zip; rm -f "$zip"
cd "$stage" && find addons -type f | LC_ALL=C sort | zip -q -X "$zip" -@
sha256sum "$zip"; stat -c %s "$zip"
