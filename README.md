# Monarch Protocol

> **0.4.1+10 pose reliability candidate (source; CI and device retest pending).** The 0.4.0 Moto G73 elbow trial recorded 6 manual cycles and 0 estimates; the tester described recognition briefly appearing then stopping. The exact rejection cause remains unproven. On a fresh side-by-side package `sensorpreview041`, elbow phase recognition now uses two confident observations with at least 150 ms dwell and may briefly suspend existing evidence through a single partial-landmark dropout with a maximum 450 ms interval to the next confident observation. No uncertain frame counts, no posture/angle/confidence thresholds were lowered, and prolonged, invalid, absent or incompatible input still cancels partial cycles. Wall-push-up and chair-rise phase requirements are unchanged. Session-only phase evidence and last interruption reason support diagnosis after the camera stops; no sensor estimate changes rewards. See [POSE_TRACKING_RELIABILITY_CANDIDATE.md](POSE_TRACKING_RELIABILITY_CANDIDATE.md). Android CI branch: `ci/arise-0.4.1-pose`; iOS source retained, no iOS build validated.

> **0.4.0+9 exercise-specific pose preview (CI passed; installed on Android 14; partial device smoke test).** Select a gentle elbow bend, wall push-up or supported chair-rise profile and a visible side before opening the camera. On-device landmark geometry and monotonic capture-time phase dwell estimate complete start-end-start movement cycles. Missing landmarks, unsuitable profile geometry, interrupted/late frames and resets discard only the partial cycle. Feedback concerns framing and recognizable movement, not verified form, injury risk or fitness clearance. A wall/chair is not detected; use optional manual/recovery paths. No videos, images, pose values or counts are persisted by workout tracking, and sensor estimates never award XP. Separate Android debug package `sensorpreview040` preserves earlier installations; it does not migrate their local ledgers. [CI run 52303342772](https://github.com/dashmilan37-png/Arise/actions/runs/52303342772) passed 51 Flutter tests, static analysis and native navigation regression checks; its archive and embedded APK were independently hash-verified. Camera start, uncertainty, stillness, interruption/reset, profile change and follow-up camera shutdown/no automatic restart manually passed on Moto G73. The follow-up elbow-bend trial failed; the other two movement trials remain inconclusive. Accuracy and broader lifecycle/privacy acceptance remain pending. iOS source retained; CI targets Android only. See [POSE_TRACKING_CANDIDATE.md](POSE_TRACKING_CANDIDATE.md) for research, design and device acceptance criteria.

**Device follow-up:** the first deliberate elbow bend trial failed: 6 manually observed cycles, 0 estimated. The other two profiles remain untested. Recognition accuracy is not accepted; exact cause is pending targeted diagnostics. The v0.3.5 baseline remains at branch `ci/arise-0.3.0-live-sensors`, documentation commit `e4eebc0`, verified APK build `9843120`; v0.4.0 is developed on `ci/arise-0.4.0-pose`.

> **0.3.5+8 Android Health Connect navigation candidate (CI and targeted Android device tests passed; limited tester handoff).** On Moto G73 Android 14, 0.3.4 installed and retrieved records after a manual grant, but direct navigation failed. ADB resolved and launched the public HEALTH_HOME_SETTINGS action. 0.3.5 tries the verified controller then the generic action in an external task, falls back to Android Settings if launch fails or no departure is observed, and checks the selected permission on return without reading records. Return via Back or Recents; explicitly tap Read latest record. Separate debug package `sensorpreview035` preserves earlier installations; it does not migrate their local ledgers. GitHub Actions run [51925964069](https://github.com/dashmilan37-png/Arise/actions/runs/51925964069) built the verified universal debug APK (34 Flutter tests, native navigation regression task, zero analysis issues). Moto G73 Android 14 direct navigation passed with ADB foreground evidence; tester confirmed successful permission refresh and historical Steps read, camera, motion, BMI, session photo and offline RPG checks. Movement accuracy was skipped, some lifecycle and privacy checks remain unverified, and no production-signed or iOS build has been validated.


> **0.3.4+7 Android Health Connect settings-launch fix (source candidate; build and hardware verification pending).** The 0.3.3 direct permission management button did not visibly open settings on Moto G73 5G (manual fail). 0.3.4 switches to the SDK-documented Health Connect home action and offers an explicit Android Settings fallback. Permission checks and foreground record reads remain separate.
>
> **0.3.3+6 Health Connect separate permission flow (CI, artifact verification, installation, denied read and already-granted historical record passed; first-grant handoff pending).** 0.3.2+5 built, installed and passed an automated already-granted historical record check on Moto G73 5G. The first-grant callback/loading issue remained. This candidate separates Android permission management from explicit record reading. See the evidence and remaining gates below.
> See [LIVE_DEVICE_CANDIDATE.md](LIVE_DEVICE_CANDIDATE.md) for the implemented
> opt-in camera, motion, body/BMI, and Android Health Connect paths, build
> requirements, privacy constraints, and physical-device test gates. The old
> 0.2.0 playtest and its separate simulation routes are retained.

Offline RPG interface preview for Android and iOS. The original guest interface is simulated; a separate opt-in device preview and local quest ledger are available. Live camera, motion and historical Health Connect readings have separate permission and validation boundaries. The FastAPI service is optional.

## Mobile

Generated with Flutter 3.50.3 and Dart 3.14.3. The dev.monarchprotocol organization is provisional. Replace it before store registration. Install stable Flutter with bundled Dart on PATH. Use a configured Android SDK with accepted licenses, JDK 17 and an emulator or device. The live-sensor candidate requires compile SDK 37 and minimum runtime SDK 26 (Android 8.0) for health 14.0.0; Android 14 and newer remain within its supported runtime range. iOS requires macOS, Xcode, simulator runtimes and any dependency manager requested by Flutter Doctor. Configure signing for physical iPhones.

```sh
cd mobile
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Run checks from mobile.

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
# On macOS
flutter build ios --simulator
```

For the isolated v0.4.0 debug package, build on branch `ci/arise-0.4.0-pose` with `ARISE_CI_SIDE_BY_SIDE=true` (PowerShell: `$env:ARISE_CI_SIDE_BY_SIDE='true'`). The branch workflow verifies package identity, universal ABIs, checksum, Flutter and native Android test tasks before uploading the candidate.

## Local API

Use Python 3.12. Start from the project root in a POSIX shell.

```sh
cd backend
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements-dev.txt
python -m ruff format --check .
python -m ruff check .
python -m compileall -q app tests
python -m unittest discover -v
python -m uvicorn app.main:app --host 127.0.0.1 --port 8000
```

In another terminal run `curl http://127.0.0.1:8000/healthz`. Expect HTTP 200 and `{"status":"ok"}`. No model or database is contacted.

## Configuration

No variables are required today. Copy .env.example to an ignored .env for future local use. Export trusted values in the shell. Pass only public configuration to Flutter via `--dart-define=AI_BASE_URL="$AI_BASE_URL"` once a client exists. The app does not load environment files. Never put secrets in build defines, assets or source.

Firebase is unconnected. Before enabling it, register owned bundle identifiers in separate development and production projects. Configure FlutterFire for each environment, test Authentication and Firestore against emulators, then add trusted Functions and FCM with platform credentials. The local firebase/firebase.json points to deny-all rules. Do not deploy them over an existing project.

Read PRODUCT_SPEC.md for future behavior, ARCHITECTURE.md for boundaries, SECURITY.md for release constraints and ROADMAP.md and TASKS.md for sequencing.

## Exploring the interface

Use **Enter System** for sample sign-in or registration and an awakening focus, or **Explore as guest** to open the dashboard. Use the menu to reach every module. Open **View attributes** to preview E through SS. Selecting a higher rank shows promotion feedback. Profile settings include reduced motion. OS animation preferences also disable custom effects.

Try recovery on the daily quest, a weekly check-in, claiming the Dawn Cache, and toggling the cosmetic title penalty. These are in-memory previews. Returning to the splash keeps the current demo state. Restarting the app clears it. Scanners use illustrations only. Chat uses local keyword replies. Do not enter personal data.

### Character artwork

Kael is an original procedural placeholder drawn in Flutter in mobile/lib/features/system/presentation/warrior.dart. The geometry, skyline, companions and particle effects are project originals. Flutter supplies the Material icons. No external character artwork is bundled.

For licensed replacements, obtain redistribution and animation rights, record the artist, source, license and permitted territories, and register the approved image files under flutter.assets in mobile/pubspec.yaml. Set characterAssets in warrior.dart to map each Rank to its asset path, for example `Rank.e: 'assets/characters/e.webp'`. Leave unlicensed entries empty. Use centered portraits with safe margins for cover cropping. Verify every rank on phones and tablets with reduced motion enabled and disabled.

## Offline playtest candidate (0.2.0+2; unverified)

A new `/play` route starts a local beginner playtest, using original rank portraits and preserving all old routes as a separate simulation. The daily and bonus ledger is saved with native app-private atomic files; no account, sensors, real health measurements, cloud or dependency additions. Rank is cosmetic. Real integration, exercise safety review and device validation remain required. See BETA_PLAN.md, HANDOFF.md and TESTER_CHECKLIST.md.

On a provisioned Flutter/Android host run `dart format lib test` from mobile, then `./scripts/check_android_beta.sh` from the root. This candidate has not passed those commands. Do not commit generated outputs or use the debug APK for store distribution.
