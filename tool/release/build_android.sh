#!/bin/sh
# Builds the Android app the way it is released: signed, shrunk, and with its
# code names obfuscated. Guide: docs/release.md.
#
#   tool/release/build_android.sh prod      # app bundle for Google Play
#   tool/release/build_android.sh staging   # APK to install on a phone
set -eu
cd "$(dirname "$0")/../.."

flavor=${1:-}
case "$flavor" in
  prod) kind=appbundle ;;
  staging) kind=apk ;;
  *) echo "Usage: $0 prod|staging" >&2; exit 2 ;;
esac

if [ "$flavor" = prod ] && [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "Commit your changes first, so this version can be built again." >&2
  exit 1
fi

version=$(sed -n 's/^version: *//p' pubspec.yaml)
# Needed to read crash reports of this version; keep the folder.
symbols="build/symbols/$flavor-$version"

flutter build "$kind" --release --flavor "$flavor" -t "lib/main_$flavor.dart" \
  --obfuscate --split-debug-info="$symbols"

app=$(sed -n 's/.*"mobilesdk_app_id": "\(.*\)".*/\1/p' "android/app/src/$flavor/google-services.json" | head -1)
echo
echo "Version $version. Before giving it to anyone, send its symbols to Crashlytics:"
echo "  firebase crashlytics:symbols:upload --app=$app $symbols"
