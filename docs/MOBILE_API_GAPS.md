# Mobile API integration gaps

The Flutter employee client now uses the backend's native mobile authentication contract. The remaining items below are API capabilities that still require backend implementation or a separately agreed contract.

## Implemented authentication and session contract

- `POST /api/v1/identity/login` requires `tenantCode`, `email`, `password` and optional `mfaCode`. MFA is verified in the same login request; there is no two-step `/identity/mfa/verify` endpoint.
- The Flutter client sends `X-Client-Type: mobile`. The API returns a short-lived `accessToken` and a rotating JSON `refreshToken`; the client stores both only in platform secure storage.
- `POST /api/v1/identity/refresh` accepts `{ "refreshToken": "..." }`, rotates the refresh token and returns a new access/refresh token pair.
- `POST /api/v1/identity/logout` revokes the supplied refresh token and clears the server session.
- `GET /api/v1/identity/me` validates the AurqythGuard access token and returns the authoritative employee, tenant, branch, role and permission identity.
- The mobile application is for employees and other non-administrator accounts. Company Owner, Company Admin, HR Admin and FieldGuard Super Admin must use the Entra-authenticated web application; backend password login rejects those roles.
- The client retries one failed authenticated request after a successful refresh. Failed or replayed refresh clears the local session.

## Remaining authentication and device trust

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

- Do not mark end-to-end integration complete until the backend implements and tests the remaining contracts above.
- Client-side schedule checks and navigation gates are UX controls only. The backend must enforce authorization, time windows, tenant/branch scope, geofence validation and event integrity.
- Do not enable background location collection. Location is requested for an explicit, authorized attendance or visit action only.