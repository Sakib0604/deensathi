#!/usr/bin/env bash
# Builds the web app (PWA) with its offline copy:
#
#   tool/release/build_web.sh staging|prod [base path, default /]
#
# The result is build/web-app-<flavor>/, ready to upload to any static host.
# The admin panel is a different build and must not go through this.
set -euo pipefail
cd "$(dirname "$0")/../.."

flavor=${1:-}
base=${2:-/}
if [[ $flavor != staging && $flavor != prod ]] || [[ $base != /* || $base != */ ]]; then
  sed -n '2,8p' "$0" | cut -c3- >&2
  exit 64
fi

out=build/web-app-$flavor
rm -rf "$out"
# The drawing engine comes with the app instead of from Google's server, so
# it works offline and Google doesn't see every visit through it.
flutter build web --release --no-web-resources-cdn --base-href "$base" \
  -t "lib/main_$flavor.dart" -o "$out"
python3 tool/web/finish_build.py "$out"
echo "Built $out"
