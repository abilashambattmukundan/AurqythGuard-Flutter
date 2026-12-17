# Mobile API integration gaps

This document is reconciled against the current backend route map. It distinguishes working contracts from unsupported product capabilities so the mobile client does not silently call guessed endpoints.

## Implemented native session contract
- POST /api/v1/identity/login accepts tenantCode, email, password and optional inline mfaCode.
- The mobile client sends X-Client-Type: mobile and receives a JSON accessToken/refreshToken pair.
- POST /api/v1/identity/refresh accepts { refreshToken } and rotates the token pair.
- POST /api/v1/identity/logout revokes the refresh token.
- GET /api/v1/identity/me returns the authoritative employee identity.
- Administrator roles use the Entra-authenticated web application; Flutter remains an employee client.

## Implemented employee contracts
- Attendance: GET /attendance/me; POST /attendance/events; POST /attendance/sync; POST /attendance/qr-challenges; POST /attendance/qr-redeem; GET/POST /attendance/corrections/me and /attendance/corrections.
- Leave: GET /leave/me; POST /leave.
- Tasks: GET /tasks/me; PATCH /tasks/{taskId}/status.
- Visits: GET /visits/me; PATCH /visits/{visitId} with start or complete action.
- Expenses: GET /expenses/me; POST /expenses.
- Payroll: GET /payroll/me (published records only).
- Documents: GET /documents/me; GET /documents/{documentId}; DELETE /documents/{documentId} (manager permission).
- Devices: POST /devices; GET /devices (employee.read); DELETE /devices/{deviceId}.

## Required client behavior
- Attendance events must use EventType (CheckIn, CheckOut, BreakStart, BreakEnd), OccurredAt, Source (Gps, Qr, Pin, Manager, OfflineSync), IdempotencyKey and optional GPS coordinates/accuracy.
- QR redemption requires BranchId, Token, IdempotencyKey and OccurredAt. QR challenges are single-use and expire server-side.
- Offline attendance must preserve order and idempotency keys. The current single-event endpoint supports OfflineSync source; batch sync is also available for 1–50 events and returns per-event outcomes.
- Employee self-service collection routes must use /me endpoints, not manager collection endpoints.
- Refresh token rotation and retry must remain single-flight; failed/replayed refresh must clear the local session.
- Device enrollment and PIN/attestation trust are not yet integrated in Flutter. Biometric unlock is local OS protection, not server authentication.

## Backend work still required before all product features can be called complete
Customer discovery/CRM, customer verification OTP/QR, visit evidence upload, task campaigns/checklists/attachments, route/territory planning, support tickets, notification inbox and push-token registration, signed offline work-mode policy, shift/break self-service, schedule exceptions, reimbursements, PDF payslips, e-signature, onboarding, privacy preference APIs, daily reporting and productivity analytics are not exposed by the current backend route map. Do not invent endpoints or simulate server success for these capabilities.

## Release gates
- Verify each mobile request/response against the backend contract and test authorization for employee, tenant and branch isolation.
- Validate online and offline attendance replay, QR single-use behavior, refresh rotation, device lifecycle and API error recovery.
- Complete Android and iOS builds and tests on the same final commit.
- End-to-end integration requires a deployed API and test employee/tenant data. It cannot be proven by static analysis or a demo interceptor.
- Do not enable background location collection; request location only for explicit attendance or visit actions.
