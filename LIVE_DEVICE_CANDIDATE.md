# Arise 0.3.0+3 — Live device integration candidate

## Status and provenance

This Android development candidate derives from the original 0.2.0 playtest source. GitHub Actions run [50378569655](https://github.com/dashmilan37-png/Arise/actions/runs/50378569655), attempt 2, built commit `2a98eacbe90401f76195d1a2499dbce254828ebf` with Flutter 3.50.3: dependency resolution, zero static-analysis issues, all 15 Flutter tests, and a universal debug APK passed. The uploaded artifact ZIP SHA-256 was `012a2fb45388a63fde62c61dff2dfc1f1c583628b2bab09de1064532bd9e3106`. APK SHA-256: `9cae491b9ad733fb651178d19f368a35ee0d5fe6b1072304ce53be85eb816052`. The exact resolved lockfile came from that verified artifact. This is a separate CI branch; main was not changed. The preview uses API 37 to compile, target API 36 and minimum API 26; Android 14 is within that range.

Physical test on a Moto G73 5G (Android 14, API 34): installed 0.3.0+3 alongside 0.2.0+2, launched, reached the live tools and relaunched. The earlier app version remained unchanged. The tester manually reported live accelerometer and gyroscope readings and rear-camera food photo logging working. ADB verified the body and Health Connect disclaimers. BMI and stop-control assertions were inconclusive because the first harness hid the failing step and asserted camera stopping even when the camera test was skipped. Front camera, workout low-confidence handling and Health Connect permission/data access were skipped, not passed. A corrected retest harness is prepared; hardware accuracy, lifecycle, privacy, broader device coverage and release readiness remain unverified. No raw photos or health records are included in this evidence. Do not distribute the debug preview as production software.

### Targeted retest (Android 14)

The second physical test recorded five automated passes, three manual passes, two initial manual failures and one inconclusive automation check. The BMI control could not be located by UIAutomator; manual entry of the synthetic 175 cm / 70 kg fixture produced 22.9 and clearing succeeded. Front camera preview/framing and workout-camera low-confidence handling passed by manual observation; the camera stop label and control passed ADB verification. The motion failure was clarified by the tester: values continued to vary while the phone was resting (expected for a raw accelerometer including gravity), but both cards displayed Stopped after tapping Stop sensors. This is a clarified manual pass for foreground motion and its stop UI, not an independent native lifecycle verification. Health Connect status remained unresolved; no actual step record has been confirmed. These observations do not establish pose accuracy, medical capability, continuous background measurement or production readiness.

### 0.3.1+4 Health Connect handoff fix (candidate)

A subsequent targeted ADB diagnostic established that the Android 14 device advertises both step sensor features, SDK extension 24 and a granted `READ_STEPS` permission. The 0.3.0 app nevertheless repeated the permission handoff on every read. The UI reported that permission had finished before the foreground read, and a retry returned the same status. No step record was verified.

The 0.3.1 code checks the current read grant before opening the permission activity. For a new permission request, it waits up to five seconds for Flutter to resume after the callback and rechecks the actual read grant. It never starts a record query while backgrounded and discards stale/interrupted results. New SDK-independent regression tests cover existing and new grants, denial, interrupted handoff, unavailable or empty data, and cancellation/backgrounding. The wording on the raw-motion screen now explains gravity and normal variation at rest. No new permission, backend service, or health write was added. This candidate required CI and physical validation.

The CI debug build has a new side-by-side ID `dev.monarchprotocol.monarch_protocol.sensorpreview031` and label Arise Sensor Preview 0.3.1 to avoid debug-signature conflicts and preserve both prior installations. The original non-CI application ID remains unchanged. [CI run 50521603148](https://github.com/dashmilan37-png/Arise/actions/runs/50521603148) successfully resolved the lockfile, analyzed with zero issues, passed all 22 tests and built the universal debug APK. The tester installed it beside 0.2.0 and 0.3.0, confirmed the existing versions remained unchanged, and launched it. The first 0.3.1 Health Connect test started with READ_STEPS not granted. The tester confirmed allowing Steps access, but the checking state remained visible. Automated detection was inconclusive, and the preview relaunched. The actual grant after returning and any record are not independently confirmed. A bounded diagnostic with metadata-label checks, status polling, and a post-read permission snapshot is prepared for a cold-launch retest.

**Cold-launch retest, 20 December 2026 (Moto G73 5G, Android 14):** ADB independently detected READ_STEPS granted before and after the query. The tester observed a historical record with source and recorded time, and confirmed no repeated Android permission prompt. Both are manual passes. Automated UI status classification was inconclusive (the safe label was not located); the tester's observations do not independently verify record values or accuracy. Relaunch passed, and no raw health data was captured. The existing-grant path therefore has a credible device-level functional pass by manual observation. The first-grant loading issue and denial/revocation tests remain open.

### 0.3.2+5 Health Connect resilience fix (source candidate)

The pending candidate allows a permission handoff to finish when either the native callback arrives or the app returns to the foreground after actually losing focus during the permission request. Neither event proves access; the existing gate verifies the actual grant again before querying. It displays distinct stages and bounds the permission response to 45 seconds and other operations to 12 seconds apiece (foreground return already has a 5-second limit). A timed-out chain cannot publish a late record or proceed to another stage. The user is instructed to close and relaunch before retrying, rather than being left indefinitely in a loading state. Added synthetic tests cover missing callbacks, foreground return after grant/denial, permission-check timeouts and late record completion. This is a proposed resilience change, not proof of the original native root cause or successful Health Connect reading. Flutter is unavailable on the local test host; CI and a real-device test are required. Separate Android CI package `dev.monarchprotocol.monarch_protocol.sensorpreview032` preserves the previous installs and their progress. No extra permissions, background access, writes, or health-value logging are added.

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
The branch `ci/arise-0.3.0-live-sensors` is intended for a gated GitHub Actions build only. Its workflow checks out the Flutter revision recorded in the original project metadata, resolves Dart packages, performs analysis and tests, builds a universal debug APK and records APK metadata and a SHA-256 checksum. If any gate fails, no APK is published. The 0.3.0 build used the separate debug ID `dev.monarchprotocol.monarch_protocol.sensorpreview`; 0.3.1 used `dev.monarchprotocol.monarch_protocol.sensorpreview031`, and 0.3.2 uses `dev.monarchprotocol.monarch_protocol.sensorpreview032`. Each preview starts with its own separate progress, preserving earlier installations. This is not a production release. The original application ID remains unchanged for non-CI builds. Hardware and privacy tests must still be performed after a successful build. No iOS build is claimed.
