# Development checklist

## Android pose reliability 0.4.1+10 (separate branch)
- [x] Record failed 0.4.0 elbow count (6 manual, 0 estimated) and follow-up tester observation of fleeting recognition that stops without increasing the count. Exact cause unconfirmed; keep 0.4.0 and earlier packages intact.
- [x] Implement elbow-only two-sample/150 ms dwell and single bounded partial landmark dropout suspension; preserve confident phase evidence requirements, strict complete-pose loss, geometry, invalid timestamps, lifecycle and other-profile safeguards.
- [x] Add transient phase evidence and retained last interruption label, reset on new session/profile/side or explicit reset; no images or records stored, no XP changes.
- [x] Add regression source for short/late/repeated dropout, low likelihood, invalid/missing data, phase dwell, no hidden counts, interruption/reset and unchanged other profile requirements; add widget check for the diagnostics label.
- [ ] Run locked dependency resolution, static analysis, all Flutter tests, native Android regression task and isolated universal APK build in CI; locally Flutter/Dart/Java unavailable.
- [ ] Verify 0.4.1+10 side-by-side installation and retest counts/false positives and all lifecycle gates voluntarily; compare actual/estimated cycles and coarse interruption reason. No proven accuracy until verified on devices.

## Android pose preview 0.4.0+9 (separate branch)
- [x] Preserve verified 0.3.5+8 baseline, previous package IDs and existing iOS source by branching from e4eebc0.
- [x] Research ML Kit pose landmarks, in-frame likelihood, stream detection, angle heuristics and classifier limitations; use original deterministic profile-specific geometry and monotonic dwell tracking instead of unvalidated learned classification.
- [x] Implement user-selected elbow bend, wall push-up and supported chair-rise profiles; multi-joint visibility gates, phase stability, stale frame cancellation, reset and interruption handling, neutral feedback and no automated rewards or form judgment.
- [x] Add synthetic regression source for all profiles and UI selector without camera; cover wrong geometry, partial cycles, occlusion, confidence, noisy/late/non-monotonic frames, timeout, reset and lifecycle interruption.
- [x] CI run 52303342772 at 4b08680: locked dependency resolution, zero analyzer issues, 51 Flutter tests, universal debug APK and native navigation regression task passed. Artifact ZIP and embedded APK hash independently verified locally; all three expected ABIs present.
- [x] Install separate 0.4.0+9 on Moto G73/API 34; tester-provided installer output confirms original and prior preview package versions unchanged and new app launched.
- [x] Initial device smoke checks: camera starts, absent/uncertain pose, stillness, interruption/reset and profile change manually passed (28 December 2026). Three movement accuracy trials and camera stop/background skipped; no full UAT pass. See POSE_TRACKING_CANDIDATE.md.
- [x] Follow-up tester observation: camera stopped correctly and did not restart automatically. Manual pass; original CSV skip preserved, no separate ADB confirmation. Three movement trials remain inconclusive.
- [ ] Investigate genuine elbow-bend undercount: tester manually counted 6 cycles; app estimate 0 (absolute error 6, manual failure). Determine whether framing/confidence, profile geometry, dwell/phase recognition or frame timing caused rejection; add targeted synthetic tests and retest before claiming accuracy. Other two movement profiles remain skipped.
- [ ] Run deliberate device accuracy and uncertainty tests on consenting users in controlled settings; verify camera permission/stop/background and health/game regressions; obtain exercise safety review. No validated safe-form or injury-prevention claim.
- [ ] Complete broader multi-device and iOS testing, accessibility, privacy and production gates.

## Android Health Connect 0.3.5+8 candidate
- [x] Tester reported 0.3.4 archive and package verification, side-by-side installation, fallback launch and manual-grant record retrieval passed; direct manage-access navigation failed.
- [x] Tester ADB confirmed HEALTH_HOME_SETTINGS resolves to the Google controller and starts with NEW_TASK on Moto G73/API 34; HEALTH_CONNECT_SETTINGS did not resolve. The source already used HOME, so exact failure cause is not proven.
- [x] Implement external-task routing with provider/generic/system fallbacks, foreground departure watchdog and permission-only return refresh; add JVM routing and Dart state regressions. No new data scope or stored records.
- [x] CI run 51925964069 at 9843120: dependency resolution, zero analyzer issues, 34 Flutter tests, universal debug APK and native navigation test task passed. ZIP and embedded APK independently hash-verified locally; ARM64, ARMv7 and x86-64 confirmed by CI badging.
- [x] Install separate 0.3.5+8 on Moto G73/API 34; user-provided ADB output confirms all earlier package versions unchanged. ADB independently confirmed direct Health Connect settings foreground and denied read without grant.
- [x] Tester reported successful permission refresh and historical Steps record with source/time. First revocation attempt invalid (ADB grant still true); after deliberate consented revoke, tester reported false and denial with no stale record. Exact false output not separately pasted; same-process continuity remains unverified.
- [x] Manual device checks: live workout camera, missing-landmark/no false count, camera shutdown and privacy indicator, synthetic BMI calculation/clear, motion sensors start/stop, session photo capture/label/clear, body framing, recovery/bonus reward, offline persistence, duplicate reward prevention and reversible demo penalty isolation.
- [ ] Deliberate movement cycle accuracy was skipped; actual exercise-form verification remains unimplemented. Validate temporary-file cleanup, broader sensor accuracy, Health Connect other record types and same-process lifecycle, no-record/timeout paths, fallback path in v0.3.5, accessibility and multi-device UAT.
- [ ] Complete iOS and production release validation.


## Android-first live-device candidate 0.3.0+3
- [x] Add isolated live-tool routes, camera permission, foreground motion streams, experimental pose-cycle algorithm, and BMI arithmetic from entered measurements (source candidate).
- [x] Add temporary manually labelled food photo session and read-only Android Health Connect permissions/rationale (source candidate).
- [x] Add deterministic domain test source for missing landmarks, repetition hysteresis, and BMI arithmetic.
- [x] Resolve and retain the exact dependency lockfile from successful CI run 50378569655; analyzer and all 15 Flutter tests passed.
- [ ] Run the formatting gate before production release (not checked by this candidate CI workflow).
- [x] Build and install a separate 0.3.0+3 debug APK on Moto G73, API 34; original 0.2.0+2 installation preserved.
- [x] Targeted physical retest: synthetic BMI manual result and clearing, front-camera framing and workout low-confidence handling manually passed; ADB verified camera stop control. Tester clarified both motion cards stopped on request (manual pass).
- [ ] Diagnose Health Connect status, verify source records when present, and validate permission denial/revocation, full lifecycle and photo cleanup. BMI input automation remains inconclusive; manual observation is not independent verification.
- [x] Targeted Health Connect diagnosis: READ_STEPS already granted but repeated permission activity returns before foreground; no health record verified.
- [x] Build and install 0.3.1+4 grant-first foreground handoff fix (CI run 50521603148, zero analyzer issues, 22 tests passed). Original and 0.3.0 installations preserved.
- [x] Complete the 0.3.1 already-granted cold-launch Health Connect diagnostic: ADB confirmed READ_STEPS granted before and after. Tester observed a historical record with source and time and no repeated permission prompt (both manual passes); status UI automation remained inconclusive. No raw record retained.
- [x] Build 0.3.2+5 with permission-return recovery, grant recheck, stage-specific deadlines and late-result regression tests. CI run 50524162198 passed dependency resolution, analysis (zero issues), 26 tests, universal debug APK build and upload. Downloaded ZIP and embedded APK SHA-256 and package metadata verified.
- [x] Install and launch separate 0.3.2+5 preview; original 0.2.0, 0.3.0 and 0.3.1 package versions confirmed unchanged.
- [x] Retest first grant (ADB false → true). Tester reported continued loading; UI automation inconclusive. First-grant read failed by manual observation. Cold-launch already-granted retest then passed ADB historical status and source/time label checks; no repeated permission prompt (manual pass).
- [x] Build 0.3.3+6 with Android permission management separate from an explicit foreground read: CI run 50527567135 (commit a59151f) resolved dependencies, passed analysis (zero issues), all 25 tests, universal debug APK build and artifact upload.
- [x] Verify downloaded artifact ZIP and embedded APK integrity: archive SHA-256 matched GitHub Actions, APK SHA-256 matched the manifest; verified isolated package 0.3.3+6, min SDK 26, target SDK 36, arm64-v8a / armeabi-v7a / x86_64.
- [x] Install and launch separate 0.3.3+6 preview on Moto G73 / API 34; tester-supplied ADB installer output confirms 0.2.0, 0.3.0, 0.3.1 and 0.3.2 installations unchanged.
- [x] Initial 0.3.3 test: ADB confirmed READ_STEPS absent; automatic control lookup stopped before a no-access read. No first-grant outcome tested. Updated local harness supports manually tapping the exact controls without relaunching, and checks same-process settings return; PowerShell parser and synthetic fixtures passed.
- [x] 0.3.3 no-access read boundary (Moto G73, API 34): manually tapped Read latest record, automation detected explicit Denied status and verified READ_STEPS false before and after. Permission-management and authorized read skipped because an invalid prompt response was entered; harness now re-prompts invalid choices.
- [x] 0.3.3 already-granted Steps retest (Moto G73, API 34): permission true before and after; manually tapped Read latest record, automated Historical status and Source/Recorded metadata labels passed. No repeated permission prompt (manual pass), return to offline play passed. No raw health values retained.
- [x] Revocation verified on 0.3.3: READ_STEPS true to false (retest 20261220-012604-739); app nodes were absent after revocation; preview relaunched. This establishes permission removal but not a subsequent no-access read or first-grant flow.
- [x] 0.3.3 first-grant attempt 20261220-013011-239 started with confirmed READ_STEPS false. Tester reported tapping Manage Health Connect access but no settings opened; permission remained false, same-process return inconclusive, authorized read skipped. Native settings launch failure is a manual finding, not proof of exact Android internals.
- [x] Prepare 0.3.4+7 candidate with Jetpack-documented Android 14+ Health Connect home settings action, ordinary Android Settings fallback, explicit fallback control and truthful status guidance. Three regression test cases cover fallback guidance. No additional permissions or health writes.
- [ ] Run CI for 0.3.4+7, verify APK and install separately, then verify that the settings control actually opens, grant Steps and read a historical record in the same process.
- [ ] Validate a first-time user-managed grant and same-process authorized read after settings return, plus post-revocation no-access, timeout and empty paths on-device. No new data access scope.
- [x] Diagnose 0.3.3 CI run 50527300532 (commit 0b62415): locked dependencies succeeded; static analysis stopped on one redundant Dart typed-data import after adding Flutter services. Remove the redundant import and rerun all gates; no APK from this run.
- [ ] Complete iOS ML Kit resource-bundle setup and device validation; Apple Health remains disabled in this preview.
- [ ] Validate pose accuracy, data privacy, accessibility, device compatibility and safety before use by real testers. No sensor data may alter rewards until independently reviewed.

## Foundation

- [x] Document product, architecture, security, phases and contributor instructions.
- [x] Add local FastAPI liveness endpoint, dependency files and ASGI test.
- [x] Add environment template, ignore sensitive files and stage deny-all Firestore rules.
- [x] Generate Android and iOS projects and connect the offline Flutter shell.
- [x] Verify formatting, analysis, unit and widget tests.
- [ ] Build and smoke test on Android and iOS.

## Future releases

- [ ] Confirm package identifiers, signing, supported OS versions and CI matrix.
- [ ] Configure Firebase Authentication, Firestore rules and emulator tests, Cloud Functions and FCM.
- [ ] Implement account lifecycle, consent, export, deletion and offline reconciliation.
- [ ] Review safety constraints and implement awakening, BMI, training and progression.
- [ ] Validate camera verification, rep counting, correction and set cancellation on devices.
- [ ] Validate wearable readings, sleep and recovery with permission and stale-data tests.
- [ ] Add hydration, calories, food recognition, regional plans and AI voice coaching.
- [ ] Add animated characters, equipment, dungeons and social play with moderation.
- [ ] Verify store subscriptions, accessibility, security, privacy and release readiness.

## Offline interface milestone

- [x] Connect splash, sample identity, awakening and System navigation.
- [x] Preview training, health, nutrition, scanners, scripted chat and RPG screens.
- [x] Draw seven original rank variants and five event effects with reduced-motion alternatives.
- [x] Exercise every route at 320 logical pixels and double text size.
- [ ] Validate final art licenses, screen readers, device performance and motion settings on Android and iOS.
- [ ] Replace local simulations with reviewed workflows in the release phases above.

## Offline playtest increment (implementation only; verification pending)
- [ ] Validate new local awakening, daily practice/recovery, once-only bonus, ledger save/restart, rank and erase flow with domain/widget/device tests.
- [ ] Verify native Android and iOS storage, day rollover, accessibility and no-backup behavior.
- [ ] Format new source, analyze, build Android APK and smoke-test before commit/push.
- [ ] Implement reviewed progressive training, persistent wellness data with consent/encryption, camera and wearable adapters. No device or UAT evidence yet.

- [x] Android CI run #3 (commit 21d9c6d): Flutter 3.50.3, dependency resolution, static analysis (zero issues), and all 15 tests passed.
- [x] Run #4 retry (commit 444e079): dependency resolution, static analysis (zero issues), and all 15 tests passed. API 37 compile SDK resolved the AAR metadata issue; Android manifest merger then identified that health 14.0.0 requires minimum SDK 26. No APK yet.
- [x] Run #5 retry (commit 2a98eac): compileSdk 37, minSdk 26, targetSdk 36. Resolution, analyze, 15 tests, universal APK build and artifact upload passed. APK checksum and separate app ID verified; installation and initial smoke checks passed on Android 14.
- [ ] Complete targeted physical retest and remaining sensor/permission/privacy gates. Do not claim confirmed posture accuracy or release readiness.
