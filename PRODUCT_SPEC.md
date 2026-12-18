# Monarch Protocol • product requirements

Working title for an Android and iOS fitness RPG. Help a sedentary beginner build toward advanced calisthenics through consistent practice, technique mastery and recovery. Use original geometry, typography, sounds and characters for a futuristic system interface. Keep a provenance and license record for each asset.

## Foundation boundary

Only an offline demo shell, simulated repository, navigation, service liveness and development scaffolding belong to phase zero. Everything below is a future requirement. Validate age eligibility, local law, exercise protocols and nutrition advice with qualified reviewers before rollout.

## Player journey and acceptance criteria

1. **Identity.** Register, verify, sign in, recover access and sign out with Firebase Authentication. Preserve a player's authorized progress across devices. Support in-app deletion with reauthentication.
2. **Awakening.** Gather goals, experience, equipment, ability, scheduling constraints, injuries and accessibility needs. Permit skipped optional questions. Start new athletes with low-impact, supported movements and an easy baseline assessment. Route concerning symptoms or limitations to appropriate professional guidance before demanding activity.
3. **Body assessment.** Validate units and positive inputs. Calculate adult BMI as kilograms divided by squared height in metres. Explain limitations including muscle mass. Never infer BMI from photos. Optional consent-based AI observations must have uncertainty and correction. Never present these as diagnoses or infer health from appearance alone.
4. **Training.** Build personalized sessions with warmup, technique cues, effort targets, alternatives, rests and cooldown. Progress a single variable after repeated comfortable, controlled sessions. Regress or schedule recovery after fatigue, pain or poor form. Missing wearable data must allow conservative manual planning.
5. **Progression.** Track levels 1–100 and ordered ranks E, D, C, B, A, S, SS. Publish thresholds, cap levels and require mastery gates for advanced skills regardless of XP. Branch skill trees for push, pull, core and legs with prerequisites and accessible alternatives.
6. **Quests.** Daily and weekly objectives respect local time and travel. Hidden quests reward discoveries. Emergency quests are optional, dismissible game events with safe alternatives and no medical messaging. Recovery can satisfy consistency goals.
7. **Economy.** Award XP, virtual currency and achievements once per eligible completion. Display pending bonuses until validation and explain reversals. Bound virtual punishments to reversible cosmetic effects. Never prescribe punishment exercise, food restriction or loss of paid items. Exempt illness, rest and device failures.
8. **Verification.** Request camera access at use. Process pose locally by default, guide framing, count complete repetitions in real time and provide actionable posture cues. Offer corrective cues, rest and retry options for suspected poor form. Pause uncertain tracking without penalties; do not invalidate sets due to tracking failure. Allow manual logs marked unverified. Test across devices, mobility ranges, skin tones, clothing and lighting.
9. **Health.** Read heart rate, blood pressure and SpO2 only from compatible, authorized sources. Show source, units, time and stale state. Distinguish simulated, measured, estimated and self-reported values. Never invent missing readings. Sleep and subjective fatigue inform explainable recovery suggestions. Stop exercise for concerning symptoms and direct urgent cases to local emergency services.
10. **Nutrition.** Log water, calorie intake and estimated expenditure with editable units and deduplication. Offer opt-in photo recognition with candidate foods, portion confirmation and uncertainty. Support Indian regional and international meals, allergies, dietary practices, cost and substitutions. Avoid extreme targets and require review for sensitive populations.
11. **Assistant.** Offer text and optional push-to-talk with visible microphone state, transcript correction and accessible text equivalents. Ground suggestions in approved guidance and consented context. Decline diagnosis and escalate unsafe requests.
12. **Game world.** Evolving animated character backgrounds reflect milestones. Provide static reduced-motion equivalents. Scale dungeon challenges and boss battles to approved workloads. Inventory, equipment and virtual rewards must never override exercise limits.
13. **Community.** Opt-in guilds, multiplayer and leaderboards use pseudonyms, fair scoring and server validation. Include reporting, blocking and moderation. Exclude private health records and discourage volume competitions.
14. **Engagement and plans.** FCM reminders respect opt-in, quiet hours, time zones and revocation. Provide free core training and optional premium services with clear pricing, store-managed renewal, cancellation guidance and purchase restoration. Keep safety, privacy and deletion available to everyone.

## Quality gates

Support phones and tablets, dark mode, text scaling, semantic navigation, sufficient contrast and non-color indicators. Preserve approved plans and pending logs offline with visible sync state. Verify duplicate submissions, permission denial, interrupted sessions and deletion on both platforms. Monitor injury reports, false rep rejection, completion and recovery adherence with consent and minimal telemetry. Gate progression changes on safety review.

## Interface preview milestone

The offline interface previews the player journey ahead of live integrations. Rank selection is a visual preview and grants no progression. Sample accounts, health and nutrition displays, quest states, rewards and guild interactions are local demonstrations. Real-world capability gates above remain in force.
