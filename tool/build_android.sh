#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd -- "$script_dir/.." && pwd)
cd "$repo_root"
source "$script_dir/build_common.sh"

if [[ "${GITHUB_ACTIONS:-}" == "true" && -z "${GRADLE_USER_HOME:-}" ]]; then
    export GRADLE_USER_HOME="$HOME/.gradle-regulate"
fi
GRADLE_USER_HOME="${GRADLE_USER_HOME:-$HOME/.gradle}"
export GRADLE_USER_HOME
if ! mkdir -p "$GRADLE_USER_HOME/wrapper/dists" || [[ ! -w "$GRADLE_USER_HOME/wrapper/dists" ]]; then
    echo "Gradle wrapper cache is not writable: $GRADLE_USER_HOME/wrapper/dists" >&2
    exit 1
fi
printf 'Using Gradle cache at %s\n' "$GRADLE_USER_HOME"

resolve_build_version
if [[ "${SKIP_PUB_GET:-false}" != "true" ]]; then
    flutter pub get
fi

if [[ -n "${ANDROID_KEYSTORE_BASE64:-}" ]]; then
    : "${ANDROID_KEYSTORE_PASSWORD:?ANDROID_KEYSTORE_PASSWORD is required with ANDROID_KEYSTORE_BASE64}"
    : "${ANDROID_KEY_ALIAS:?ANDROID_KEY_ALIAS is required with ANDROID_KEYSTORE_BASE64}"

    keystore_path=$(mktemp "${TMPDIR:-/tmp}/regulate-upload-key.XXXXXX")
    trap 'rm -f "$keystore_path"' EXIT
    printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$keystore_path"
    chmod 600 "$keystore_path"
    export ANDROID_KEYSTORE_PATH="$keystore_path"
fi

flutter build apk --no-pub --release --build-name="$BUILD_NAME" --build-number="$BUILD_NUMBER"

artifact_dir=build/artifacts
mkdir -p "$artifact_dir"
artifact_path="$artifact_dir/regulate-${BUILD_NAME}-android.apk"
cp build/app/outputs/flutter-apk/app-release.apk "$artifact_path"
printf 'Built %s\n' "$artifact_path"
