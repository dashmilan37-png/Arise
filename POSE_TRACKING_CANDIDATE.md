# Arise 0.4.0+9 — movement recognition preview

**Status:** CI and side-by-side Android installation passed; initial device camera and uncertainty smoke tests and follow-up camera stop/background passed. The first deliberate gentle elbow bend trial failed (6 manually observed cycles, 0 camera estimates); other movement profiles remain inconclusive. Recognition accuracy is not accepted. No clinical, injury prevention, safe form, automatic exercise recognition or sensor-verified reward claims.

## Research and design

Primary developer sources reviewed 26 December 2026:

- [Google ML Kit pose detection overview](https://developers.google.com/ml-kit/vision/pose-detection/) — landmarks from a single detected person, in-frame likelihood, base versus accurate SDK, beta status and limited depth coordinates. ML Kit can choose the highest-confidence person; do not assume it reliably detects all people in frame.
- [ML Kit pose classification options](https://developers.google.com/ml-kit/vision/pose-detection/classifying-poses) — demonstrates pose-class alternatives, normalization, enter/exit thresholds, and 2D angle heuristics. Reliable trained classification needs a diverse, labelled dataset spanning perspectives and bodies; arbitrary lookup rules do not validate form.
- [ML Kit Android streaming setup](https://developers.google.com/ml-kit/vision/pose-detection/android) — real-time input and orientation guidance. Keep the already working local input adapter and base stream model. No new network, camera/health scope, dependencies, storage, or model download integration in this candidate.

**Decision:** use manually selected exercise profiles, interpretable 2D geometry, selected-side landmark likelihood, and temporal state. This is a local heuristic on the ML landmark output, not a new trained exercise classifier. The selected exercise or external support (wall/chair) cannot be verified from geometry alone. The app provides neutral framing and tracking feedback, and may decline to count a movement. The existing offline self-report/recovery routes remain available without camera. Do not force users to meet image-plane thresholds, and never use an uncertain camera decision to invalidate earned rewards or punish a user.

| Profile | Required selected-side joints | Geometry |
|---|---|---|
| Gentle elbow bend | shoulder, elbow, wrist, hip | Stable elbow extension/bend with upper-arm angle relative to torso within profile gate |
| Wall push-up preview | shoulder, elbow, wrist, hip, ankle | Elbow phase plus approximate torso/leg line and arm-to-torso recognition gate |
| Supported chair-rise preview | shoulder, hip, knee, ankle | Both knee and hip phases must agree |

Recognition thresholds in `exercise_tracking.dart` are initial engineering heuristics in image coordinates, **not prescribed ranges**, form standards, or readiness requirements. They are subject to device calibration and review across abilities. Avoid asking people to move into a threshold, to use weights, or to push through discomfort.

### Temporal and privacy boundary

- Each phase needs at least three observations and at least 250 ms of dwell; only a complete stable start/end/start sequence increments the session estimate.
- Stable end and subsequent start must be separated by a minimum elapsed time; delayed frame gaps, invalid time order, occluded or mismatched input and overly long partial cycles discard the partial movement. No count is increased by holding a pose.
- Use the monotonic frame-capture timestamp, not inference completion or the wall clock. Discard overly late native results; reset revisions prevent in-flight samples from contaminating a fresh count.
- Profile and side selections are locked during the camera session. Profile/side changes reset session count; explicit resets clear count; stop/background cancels partial state, keeps earlier completed estimates within the open session, and closes the camera.
- Workout frames and derived joint values are ephemeral; no upload or capture history. The existing session photo pathway remains separate and its deletion audit is still pending.
- No sensor-derived result affects the progression ledger. Status text distinguishes missing landmarks, inconclusive profile geometry, timing interruption and counted movement; it never displays an assertion that an individual's form is correct/unsafe or that the user must continue.

## Verification plan

### Automated checks

CI on `ci/arise-0.4.0-pose`: locked dependencies, Flutter analyze, all Flutter tests including the synthetic tracker and selector tests, universal debug build, native Health Connect navigation regression task, version/package/ABI verification and ZIP/APK hashes. New fixture data is synthetic joint geometry only; no real image or person data. Last validated baseline: Android 0.3.5+8 build commit 9843120, CI run 51925964069, documentation commit e4eebc0. Do not overwrite those artifacts or source branch.

### Recorded evidence — 28 December 2026

- [CI run 52303342772](https://github.com/dashmilan37-png/Arise/actions/runs/52303342772), build commit `4b086808b84e07ed4c39bbf4ef9f956db2239e93`: locked dependency resolution, zero analyzer issues, 51 Flutter tests, universal debug APK, native Android navigation regression task and artifact upload all passed. Artifact ID `18053068759`; ZIP SHA-256 `80554124e05971c6beb4dddcdd7464188b7d471411b06d520effaaa045aed726`; embedded APK SHA-256 `659e8bfc3468cad4c777a10de0baf69c2537b36d181ddab8842da26e8c97dfcf`. Independently verified locally against the GitHub digest and the embedded APK checksum. Android ABI metadata: arm64-v8a, armeabi-v7a, x86_64.
- User-provided installer output confirms distinct package `dev.monarchprotocol.monarch_protocol.sensorpreview040` version `0.4.0+9` installed and launched on Moto G73 5G/API 34. Original 0.2.0+2 and 0.3.0+3 through 0.3.5+8 package versions remained unchanged; the installer did not reset or uninstall them. No independent 0.4.0 ledger persistence/health regression was performed in this session.
- Local acceptance CSV `Arise-0.4.0-Pose-20261228-191844-464.csv`, SHA-256 `569dff083208a34263a5caaf747b66099c6dfea3c4b5a3b59b0d03bd798d4354`. Only coarse test status and device API/version were collected, no images or health values. One ADB-confirmed pass, five tester-observed manual passes, four inconclusive skipped checks, zero observed failures; this is not a full UAT pass.

| Check | Outcome |
|---|---|
| Device and version | PASS (ADB-confirmed in tester report) |
| Camera starts | MANUAL PASS |
| Absent/uncertain pose | MANUAL PASS |
| Stillness | MANUAL PASS |
| Interruption and reset | MANUAL PASS |
| Gentle elbow bend | INCONCLUSIVE — skipped |
| Wall push-up preview | INCONCLUSIVE — skipped |
| Supported chair-rise preview | INCONCLUSIVE — skipped |
| Camera stop/background | INCONCLUSIVE — skipped |
| Profile change | MANUAL PASS |

**Follow-up camera lifecycle test:** The tester reported that the camera stopped correctly and did not restart automatically. Record this as a MANUAL PASS for the previously skipped stop/background check; the original CSV remains unchanged and no additional ADB confirmation is claimed.

**Follow-up gentle elbow bend trial:** The tester manually counted 6 complete cycles, while the app displayed 0. MANUAL FAIL for this trial; absolute counting error 6, complete undercount in this trial. The original CSV remains unchanged; neither sensor telemetry nor an independently observed movement sequence was supplied. Updated cumulative device status: one ADB-confirmed pass, six manual passes, one manual failure and two inconclusive movement profiles. No broader accuracy estimate is justified.

**Triage:** The synthetic fixtures exercised idealized geometry, not physical-device throughput or user-specific framing. The code requires the selected shoulder, elbow, wrist and hip with confidence >= 0.75, a supporting image-plane angle <= 55 degrees, and stable start/end/start observations (start >= 150 degrees, end <= 100 degrees, three consecutive observations and >= 250 ms dwell). The stream throttles accepted capture timestamps to >= 150 ms apart and discards results/gaps over 1100 ms; any uncertain intermediate frame cancels the partial cycle. These engineering gates are plausible sources of undercount, but the failed trial alone does not identify which gate rejected it. Ask for the existing on-screen status and selected-side/framing information before deciding on a fix. Do not advise a user to force a range, lower confidence blindly, or treat the gates as form standards.

**Next gate:** investigate the observed elbow-bend undercount using non-image diagnostics, add targeted regressions and retest voluntarily before promoting a new candidate. Other optional known-count trials should record mismatches and skips, never force an angle or exercise. Broader lifecycle and privacy validation, iOS build/device validation, and the remaining 0.4.0 health, game, privacy and accessibility regression checks are pending. No source or APK change is implied by these documentation results.

### Controlled device protocol

1. Install only the verified `dev.monarchprotocol.monarch_protocol.sensorpreview040` package. Check old preview package versions remain unchanged. Verify app launches and offline ledger is separate; do not migrate, erase, or reset previous ledgers.
2. Select each profile and side before granting camera permission. Deny permission first on a new test installation if the tester consents, then choose to grant. Verify the camera stops on Stop, background or navigation away; no photos or health values in reports.
3. Point at an empty wall, partially occlude a harmless test position, introduce an unsuitable view, hold still, and pause. Expected: no fabricated repetitions; missing/uncertain status where appropriate, partial count discarded, completed estimates preserved. Do not infer a person switch or safe form from the model.
4. For consenting testers, compare a small number of manually counted, comfortable cycles against estimates in each profile separately. Let testers choose accessible alternatives or skip. Use supported stable environment only; never direct them to force angles or attempt exercises that are unsuitable. A test may be inconclusive if the selected view or range is not recognizable. No points/XP depend on the result.
5. Try incomplete movement, hold one phase, interruption/background, reset while detection is running, profile/side changes after stopping, and reopening. Confirm no phantom or double counts and no stale feedback. If the user experiences discomfort stop the test.
6. Repeat with different framing, clothing, visibility, camera positions, appropriate mobility ranges and consenting adult testers across more than one device. Record expected manual count, estimate, count error, false positives on no-movement/occlusion, and skipped/unrecognized cases. Use anonymized numerical summaries only; no personal images. Device/angle limitation and unrecognized cases must be reported, not hidden.
7. Regression-test Health Connect (denial, navigation, refresh, explicit historical read, revocation), BMI entry/clear, food photo session cleanup, body framing, phone motion stop, local rewards/offline persistence, and demo isolation. Validate iOS camera input/build on macOS before claiming support.
8. Exercise specialist safety review, accessibility (screen reader, larger text, alternative/manual route), usability and privacy review prior to promoting to a broader pilot.

**Release gate:** no clinical claims, verified form, sets cancelled or automatic exercise rewards until independently measured accuracy, uncertainty handling, varied data, accessibility and exercise safety review are accepted. Performance and recognition remain unknown until hardware tests. Keep the original 0.3.5 baseline and its distinct package untouched.
