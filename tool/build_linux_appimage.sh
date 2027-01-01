#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd -- "$script_dir/.." && pwd)
cd "$repo_root"
source "$script_dir/build_common.sh"

resolve_build_version
if [[ "${SKIP_PUB_GET:-false}" != "true" ]]; then
    flutter pub get
fi
flutter build linux --no-pub --release --build-name="$BUILD_NAME" --build-number="$BUILD_NUMBER"

artifact_dir=build/artifacts
mkdir -p "$artifact_dir"
artifact_path="$artifact_dir/regulate-${BUILD_NAME}-x86_64.AppImage"
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/regulate-appimage.XXXXXX")
trap 'rm -rf "$work_dir"' EXIT

app_dir="$work_dir/AppDir"
mkdir -p \
    "$app_dir/usr/bin" \
    "$app_dir/usr/share/applications" \
    "$app_dir/usr/share/icons/hicolor/512x512/apps"
cp -a build/linux/x64/release/bundle/. "$app_dir/usr/bin/"
cp linux/runner/resources/regulate.png "$app_dir/regulate.png"
cp linux/runner/resources/regulate.png "$app_dir/usr/share/icons/hicolor/512x512/apps/regulate.png"
cp packaging/linux/regulate.desktop "$app_dir/usr/share/applications/regulate.desktop"
cp packaging/linux/regulate.desktop "$app_dir/regulate.desktop"
chmod 0755 "$app_dir/usr/bin/regulate"

appimagetool="$work_dir/appimagetool"
curl --fail --location --silent --show-error \
    https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage \
    --output "$appimagetool"
chmod 0755 "$appimagetool"

temporary_artifact="$work_dir/regulate.AppImage"
APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 "$appimagetool" "$app_dir" "$temporary_artifact"
mv -f "$temporary_artifact" "$artifact_path"
printf 'Built %s\n' "$artifact_path"
