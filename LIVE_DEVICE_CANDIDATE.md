# Arise 0.3.0+3 — Live device integration candidate

## Status and provenance

This is a source-only development candidate based on `Arise-Monarch-Protocol-0.2.0-source.zip`, not an APK. The original 0.2.0 Android playtest passed its scoped physical-device smoke checks. No Dart/Flutter/JDK/Android SDK toolchain was present in the selected PC environment, so the new dependencies have not been resolved, the old lockfile remains in the archive pending `flutter pub get`, and neither static analysis, Flutter tests, compilation, installation nor real sensor validation has occurred for this increment. No GitHub push was made; the main branch did not expose the extracted Flutter source paths at inspection. Preserve the original APK, source archive, and its tested progress.

## New paths

Open **Live camera & sensors (preview)** on the local quest screen. Each live tool is also reachable by its own route; the original simulation screens stay clearly labeled.

| Tool | Proposed actual behavior | Limits |
|---|---|---|
| Workout movement tracking | User-started live camera, local ML Kit landmark detection, confidence gating and elbow/knee cycle counting, stop/restart | Experimental 2D motion estimate, not a verified rep or safety assessment; no auto set rejection and no quest reward changes. Incompatible frames and uncertain joints pause/disarm the count. |
| Food photo log | Rear camera capture followed by user-entered meal label; temporary image shown in session | No AI food identification, portions or calorie estimates. Up to six photos in memory; cleared when leaving or backgrounding. Camera plugin's temporary file is deleted after capture; cleanup on interruption/process death must be validated. |
| Body assessment & BMI | Front camera for framing of nine major landmarks, plus separate entered measured height (cm) and weight (kg) calculator | BMI = kg / (m²), not measured or inferred from camera appearance; no disease or body-fat inference. No health targets or diagnostic classifications. |
| Phone motion | Foreground accelerometer and gyroscope streams, real values or unavailable state | Phone motion only, never medical readings, steps or calories inferred. Stop on background or manual stop. |
| Health Connect | Request one selected Android record type at a time, read-only; show latest accessible steps, heart rate, blood oxygen, systolic/diastolic BP, sleep session, or active energy record with source, recorded interval, units, recording method | Historical data from compatible sources, not a live sensor feed. No invented values, writes, persistent health cache or automatic decisions. No wearable required for phone motion/camera, but certain Health Connect categories may have no data without an authorized source. Apple Health reading is not enabled. |

## Safety and privacy boundaries

Adults-only private development preview. Camera and motion subscriptions are opt-in per use and stop when leaving/backgrounding. Audio recording is disabled. Health Connect reads are foreground and read-only, per category; permission revocation is through Android system settings. No cloud upload, background data collection, advertising, model training or medical decision logic is introduced. Values are displayed in-memory and not stored in the existing quest ledger; the photo preview is session-only. The user can cancel any permission and use the existing offline quests. Verify privacy implementation, ephemeral cleanup, and platform behavior before expanding processing or deploying. A production privacy notice, legal/safety review and secure storage/export/deletion design remain outstanding.

## Build gate (Android first)

Install a provisioned stable Flutter toolchain compatible with the project's Dart 3.14.3 constraint, JDK 17, Android SDK with compile/target support, and accepted SDK licenses. Resolve the pinned new package versions before making or signing a new APK. In the `mobile` directory:

```sh
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

Do not claim a pass until each command completes. Commit the regenerated lockfile only after successful resolution. Preserve package ID and debug signing compatibility with the prior APK; if the signing identity changed, use a separate device/profile rather than uninstalling and destroying existing test progress. Do not distribute a debug build as a production app.

The current Android ADB tool is not sufficient to compile a Flutter project. Android permissions and activity rationale are declared in the source but must be verified after a rebuilt APK. iOS source and camera permission strings remain present, but Xcode and device validation are still required. The pinned ML Kit 1.0.3 Flutter wrapper uses SwiftPM; on a provisioned macOS host, follow its documented 64-bit iOS 15+ setup, and include its four required pose resource bundles from the specified `d-date/google-mlkit-swiftpm` v9.0.3 release in Xcode Runner Copy Bundle Resources. Runner linker flags have been added; bundle files have not been downloaded or embedded. Apple Health reads remain deliberately unavailable.

## Device test matrix

1. **Permission minimization:** install on disposable test profile, continue offline play without any sensor permissions; start camera, deny and allow when prompted; ensure no microphone request. Background app, return, navigate across screens and confirm camera indicator stops. Rotate front/back camera framing; stream must not crash or count invalid format.
2. **Movement:** stationary subject/occluded joints/multiple people/low light cannot create accepted count; test extension–flexion–extension only with consenting testers and independently labeled movement; confirm no reward changes, pause handling, counter reset, and no penalties for uncertain tracking. Validate with varied devices and accessibility needs before claiming accuracy.
3. **Body & BMI:** frame without saving photo; enter known values (70 kg, 175 cm → about 22.9), reject zero, negative, nonfinite and missing values; clear inputs. Ensure result is explicitly calculated from measurements, not camera-derived; no automatic diet or exercise prescription.
4. **Food:** capture a consenting sample object, manually label, delete, clear and leave/background; test six-entry cap and interruption cleanup; ensure no automatic nutrition values and no retained private image files after normal flow. No photos or medical data in public evidence.
5. **Phone motion:** start/stop while phone rests, and verify changes during safe ordinary movement; test absent sensor/error and no foreground callbacks after pause. Use correct m/s² and rad/s labels, not fitness measurements.
6. **Health Connect:** no data and denied permissions produce unavailable/empty state, not zero; grant one category, verify source/unit/time/recording method; compare authorized synthetic records from a private test profile; revoke it and re-read; no network uploads, writes, or background polling. BP, SpO₂ and heart rate may be absent on a phone without a compatible source.
7. **Regression:** rerun original 0.2.0 smoke tests on a compatible signed update; verify preserved progress, rank, rewards, demo isolation and offline quest flow. Review privacy, accessibility and full runtime behavior on Android and iOS separately before tester delivery.

## Primary references

- Flutter camera: https://pub.dev/packages/camera ; Android Camera2 opt-in: https://pub.dev/packages/camera_android
- Google ML Kit Pose Detection: https://developers.google.com/ml-kit/vision/pose-detection ; Flutter wrapper setup: https://pub.dev/packages/google_mlkit_pose_detection ; input frame conversion: https://pub.dev/packages/google_mlkit_commons
- Motion plugin: https://pub.dev/packages/sensors_plus ; health permission and record adapter: https://pub.dev/packages/health
- BMI calculation and limits: https://www.cdc.gov/BMI/about/index.html

## Isolated CI build
The branch `ci/arise-0.3.0-live-sensors` is intended for a gated GitHub Actions build only. Its workflow checks out the Flutter revision recorded in the original project metadata, resolves Dart packages, performs analysis and tests, builds a universal debug APK and records APK metadata and a SHA-256 checksum. If any gate fails, no APK is published. It uses a separate debug application ID `dev.monarchprotocol.monarch_protocol.sensorpreview` and app label Arise Sensor Preview so the existing 0.2.0 installation and progress are not overwritten. This means the sensor preview starts with its own separate progress. This is not a production release. The original application ID remains unchanged for non-CI builds. Hardware and privacy tests must still be performed after a successful build. No iOS build is claimed.