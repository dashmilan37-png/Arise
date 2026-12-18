# System architecture

## Current runtime

Flutter runs a local presentation preview. ProviderScope owns GoRouter, the simulated service repository and an in-memory Session notifier. Screen enumerates 23 routes. The splash leads to sample authentication and awakening or directly to the dashboard. The shell handles navigation and shared layouts. Presentation fixtures and page-local state drive scanner, workout and chat examples. They do not provide inference or training prescriptions. Replace fixtures with feature repositories when implementing each workflow.

Rank is a pure Dart enum. Warrior paints rank-specific geometry or registered image assets. Flutter tweens and CustomPainter drive transitions and energy rings. MediaQuery combines device and session motion settings. No authentication, persistence, network requests or permissions are required. AI_BASE_URL remains reserved.

The independent Python FastAPI process serves GET /healthz only. Liveness says nothing about downstream readiness. Firestore rules deny all client access and have not been deployed.

## Module boundaries

Keep features under mobile/lib/features/<feature>. Presentation owns widgets and Riverpod UI state. Domain owns pure Dart entities, use cases and repository contracts. Data implements those contracts and maps SDK types into validated domain values. Compose providers and routes in the app layer. Override providers in tests. Keep platform code behind adapters. Split authentication, training, progression, verification, health, nutrition, coaching, community and billing as their workflows arrive.

## Planned integration contracts

- Firebase Authentication supplies short-lived ID tokens. Use auth state for GoRouter redirects and enforce authorization independently in every service. Firestore stores private player documents under users/{uid} and separate redacted social projections. Cloud Functions validate completion evidence, update the reward ledger and derive public scores in transactions. Only trusted servers may write entitlements or balances.
- A local encrypted outbox will store owner, operation ID, schema version and timestamp with each pending log. Reconcile on reconnect using immutable event IDs. Reject duplicates, surface conflicts and discard stale operations after account deletion. Cache last approved plans. Mark provisional rewards until server confirmation.
- HealthKit and Health Connect adapters normalize provenance, timestamps and units. Deduplicate by source record identity. Native camera frames feed a bounded local pose pipeline. Keep confidence separate from form correctness. Drop stale frames and release sensors when backgrounded.
- FastAPI will verify Firebase tokens and consent, enforce size and rate limits and call server-only AI providers with deadlines. Validate typed suggestions against reviewed exercise and nutrition constraints before display. Provide deterministic fallback for outages. Models cannot write rewards or change safety limits.
- Cloud Functions will dispatch generic FCM messages to opted-in devices and validate store receipts and revocations. Never trust client purchase flags. Separate staging and production projects, service identities and logs.

## Release validation

Test domain logic with deterministic clocks and fixtures, widgets with provider overrides and multiple viewport sizes, Firebase policies in emulators, API contracts with ASGI tests and platform channels on physical devices. Record SDK versions and signed build provenance. Roll out sensitive integrations behind independently reversible flags.

## Offline play candidate (not yet verified)

`features/play/domain/progress.dart` derives XP, shards and rank from an immutable daily ledger rather than incrementing a mutable reward balance. `data/progress_store.dart` maps that ledger to a platform channel, and `presentation/play_screen.dart` saves before displaying earned XP. Android uses AtomicFile in noBackupFilesDir; iOS uses an atomic write in a backup-excluded Application Support directory. No credentials or measured health data are collected. This is local-only, not anti-cheat or cross-device sync, and not a validated encrypted health datastore. The old demo remains available as a separate route. Format, analysis, platform compilation and runtime checks are outstanding.
