#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd -- "$script_dir/.." && pwd)
cd "$repo_root"

./tool/build_android.sh
./tool/build_linux_appimage.sh
./tool/build_web.sh

printf 'All release builds completed successfully.\n'
