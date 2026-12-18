# Delivery phases

Each phase depends on the previous acceptance gate. No calendar commitments.

0. Foundation — mobile shell and test harness, local API, documentation. Verify builds on provisioned hosts.
1. Identity and trust — isolated Firebase environments, Authentication, Firestore ownership rules, Functions, consent, export and deletion. Gate on emulator isolation and deletion tests.
2. Training core — awakening, BMI, clinician-reviewed movement library, conservative plan engine, offline logs, ranks, skills, quests and reward ledger. Gate on safety and replay tests.
3. Device feedback — HealthKit and Health Connect, compatible wearables, recovery, on-device camera and rep verification. Gate on real-device accuracy, privacy and graceful fallback.
4. Coaching — nutrition and hydration logs, meal planning, optional AI food and body assessments, voice and text assistant. Gate on model evaluation, abuse testing and professional review.
5. Game and social — original animated artwork, inventory, encounters, guilds, multiplayer, rankings and FCM. Gate on accessibility, moderation and anti-cheat tests.
6. Release — store subscriptions, restore and entitlement verification, security audit, localization, staged rollout and rollback drill. Require signed Android and iOS builds, privacy disclosures and device QA.
