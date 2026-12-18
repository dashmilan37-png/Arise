# Security and privacy requirements

The demo contains synthetic service labels only. No credentials, accounts, measurements or photos are required. The API has no authentication and is intended for loopback development only. Firestore rules are local deny-all defaults. Admin SDK access bypasses these rules.

## Before processing real data

- Document each purpose, legal basis, jurisdiction, minimum age, processor, retention deadline and deletion mechanism. Obtain separate revocable consent for sensors, microphone, photos, cloud processing and sharing. Provide manual alternatives. Stop reads and queued uploads on revocation.
- Minimize collection. Keep video frames ephemeral and local. Strip photo metadata and delete temporary uploads after inference. Prohibit health advertising, model training on user records and sensitive lock-screen notifications. Audit third-party retention.
- Require TLS, verified issuer/audience/expiry and owner checks, least-privileged service accounts, rate limiting and input validation. Enforce Firestore field allowlists and test cross-user denial. Verify app integrity as an additional abuse control.
- Keep server credentials in a secret manager. Treat mobile build defines as public. Exclude local environment files, signing keys and credentials from source control. Use Keychain or Android Keystore for local encryption keys. Isolate caches per account and erase on logout.
- Provide export and in-app deletion. Reauthenticate, revoke sessions, block writes, cancel jobs and purge subcollections, blobs, social projections, device tokens, processor copies and local caches. Retry failures idempotently and confirm completion. Document backup expiry, legal exceptions and separate subscription cancellation.
- Redact logs, crash reports and traces. Review dependencies and test restore procedures. For incidents isolate affected services, revoke credentials, preserve minimal audit evidence and assess notification obligations. Establish a private reporting contact before launch. Never include personal records in public issues.
