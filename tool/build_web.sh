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
flutter build web --no-pub --release --build-name="$BUILD_NAME" --build-number="$BUILD_NUMBER"

artifact_dir=build/artifacts
mkdir -p "$artifact_dir"
artifact_path="$artifact_dir/regulate-web-${BUILD_NAME}.zip"
temporary_dir=$(mktemp -d "${TMPDIR:-/tmp}/regulate-web.XXXXXX")
trap 'rm -rf "$temporary_dir"' EXIT
temporary_artifact="$temporary_dir/regulate-web.zip"
(cd build/web && zip -qr "$temporary_artifact" .)
mv -f "$temporary_artifact" "$artifact_path"
printf 'Built %s\n' "$artifact_path"
