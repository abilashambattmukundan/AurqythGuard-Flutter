# Mobile API integration gaps

The Flutter client is being implemented against the shared web API contract. These items are not yet specified sufficiently in that contract and must be agreed with the backend before production release.

## Authentication and device trust
- Native mobile login must issue a short-lived bearer token (or document a mobile cookie/XSRF mechanism); the current web contract only describes HttpOnly cookie sessions.
- Refresh-token rotation, revocation, expiry, device/session logout and account recovery contracts.
- Device enrollment/binding with device identifier, platform, app version, attestation/trust status, approval, loss and revocation lifecycle.
- Employee PIN enrollment, secure server-side hash verification, rate limits, lockout and recovery.
- Biometric unlock is local OS authentication protecting an already-issued session; it is not a replacement for server authentication.

## Work schedule and attendance
- Signed offline work-mode policy schema including employee/tenant scope, timezone, shift dates, weekdays, start/end, breaks, policy version, issued/expiry timestamps and signature verification key/algorithm.
- Explicit offline attendance acceptance rules, trusted timestamp policy, GPS accuracy limits, idempotency retention and conflict responses.
- Server-side schedule, branch geofence, shift, break, overtime and duplicate check-in validation.
- Employee attendance history and correction submission endpoints.
- Break start/end and permission-window APIs.

## Visits and task execution
- Visit lifecycle commands: start visit, pause/resume, complete visit and submit outcome.
- Customer QR challenge issuance/verification, dynamic expiry, OTP fallback and customer confirmation.
- Visit evidence upload (camera/photo/document), evidence metadata, upload retry and integrity hash.
- Task detail and status transition commands, comments, checklists and attachments.
- Daily report create/update/submit endpoints.
- Customer discovery/duplicate review workflows if included in the employee role.

## Messaging and files
- Push token registration, rotation and revocation for Android/iOS; notification deep-link payload schema.
- Document preview/download endpoint and attachment size/type limits.
- Claim proof upload contract, malware scanning status and retry/idempotency behaviour.
- Pagination, filtering, sorting, correlation IDs and a standard validation/error response schema for all mobile collections.

## Release gates
- Do not mark end-to-end integration complete until the backend implements and tests these contracts.
- Client-side schedule checks and navigation gates are UX controls only. The backend must enforce authorization, time windows, tenant/branch scope, geofence validation and event integrity.
- Do not enable background location collection. Location is requested for an explicit, authorized attendance or visit action only.
