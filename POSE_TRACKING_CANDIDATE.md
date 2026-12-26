# Arise 0.4.0+9 — movement recognition preview

**Status:** implementation on the separate `ci/arise-0.4.0-pose` candidate. CI compilation and hardware accuracy are pending. No clinical, injury prevention, safe form, automatic exercise recognition or sensor-verified reward claims.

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
