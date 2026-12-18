# Internal Android playtest checklist — 0.2.0+2 candidate
**Not yet built or validated. Do not distribute until automated/build/device checks and safety/privacy review pass.** Record device model, Android version, build hash, date, tester pseudonym and actual result; never record health measurements or personal identifiers in public issues.

1. Install debug APK on a test phone (ADB: `adb install -r mobile/build/app/outputs/flutter-apk/app-debug.apk`). Launch. Check no permissions or account required and initial Rank E / 0 XP.
2. Awaken using either goal. Select recovery (or manually check all practice steps using simulated interaction, no exertion required). Confirm exactly +60 XP, +10 shards. Try repeated tapping; no additional daily reward.
3. Claim reflection bonus once: +15 XP and +5 shards. Close app forcefully, launch again; check 75 XP and 15 shards and no second claim. Repeat in airplane mode.
4. Verify next-day unlock on an isolated test device, and no double award if clock rolls back. Confirm expired gates do not remove XP. Three unique completions unlock Rank D; rank does not demand harder movements.
5. Verify preview shows simulated data, no permission requests and distinct progression. Return to local play. Try large text, screen reader and system reduced motion. Check navigation and no clipped controls.
6. Erase local progress after confirmation and restart; verify Rank E/0 XP and awakening. Test corrupted save and storage failure on an emulator or instrumented build; do not mark passed without evidence.
7. Test iOS separately with Xcode and a simulator/physical device. Test camera/health denial when actual adapters exist, not with fake data. Record UAT observations separately: enjoyment, clarity, confidence, recovery choice, whether they'd return tomorrow, accessibility and problems.
