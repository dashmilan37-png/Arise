#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../mobile"
command -v flutter >/dev/null || { echo 'Flutter SDK missing'; exit 127; }
command -v dart >/dev/null || { echo 'Dart SDK missing'; exit 127; }
flutter --version
flutter doctor -v
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
apk=build/app/outputs/flutter-apk/app-debug.apk
test -s "$apk"
if command -v sha256sum >/dev/null; then sha256sum "$apk"; else shasum -a 256 "$apk"; fi
printf 'APK: %s/%s\n' "$PWD" "$apk"
printf 'Device smoke and UAT still required; see TESTER_CHECKLIST.md.\n'
