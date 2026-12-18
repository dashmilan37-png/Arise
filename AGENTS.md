# Monarch Protocol development instructions

Inspect files and repository status before edits. Preserve unrelated work. Keep scope aligned with PRODUCT_SPEC.md and ROADMAP.md. Update TASKS.md and setup instructions with verified changes.

- Use stable Flutter and bundled Dart. Commit the app lockfile. Keep feature domains independent of Flutter, Riverpod and platform SDKs. Bind repositories through Riverpod and navigate using GoRouter.
- Default to explicit simulations until real adapters have credentials, consent and hardware tests. Never substitute fake measurements silently. Preserve offline and permission-denied paths.
- Follow SECURITY.md. Keep private keys off clients. Use original or licensed assets and document provenance. Avoid personal data in fixtures, logs and screenshots.
- Require safety review for training, diet and model changes. Recovery must remain valid. No punitive exertion. Test uncertainty, accessibility, large text, dark mode and reduced motion.
- Run README checks for affected components. Add regression tests for behavior changes. Report unavailable tools and failures explicitly. Never call an integration complete based on a mock. Do not deploy or sign builds without authorization.
