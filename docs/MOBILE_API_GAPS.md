# Mobile API integration status

Employee self-service API contracts are implemented in the backend repository. The manager branch-scope and schedule-exception lifecycle additions are currently in backend PR #56 (`feature/mobile-admin-branch-scope`). Validate Flutter against that PR head for those manager workflows; those additions are not available on backend `main` until PR #56 is merged and deployed.

## Integrated employee contracts
- Session: POST /identity/login, /identity/refresh, /identity/logout; GET /identity/me.
- Attendance: GET /attendance/me; POST /attendance/events and /attendance/sync; POST /attendance/qr-redeem; GET/POST /attendance/corrections/me and /attendance/corrections; GET /attendance/exceptions/me.
- Leave: GET /leave/me; POST /leave.
- Tasks: GET /tasks/me; PATCH /tasks/{taskId}/status with Assigned -> Accepted -> InProgress -> Completed.
- Visits: GET /visits/me; PATCH /visits/{visitId}; POST /visits/me/{visitId}/location; POST /visits/me/{visitId}/evidence; GET /visits/me/{visitId}/evidence/{evidenceId}.
- CRM: GET /crm/leads/me; POST /crm/leads/{leadId}/follow-ups/me.
- Customer contact verification: POST /customer-verifications/challenges; POST /customer-verifications/{id}/verify. Email possession only; five-minute expiry and five attempts.
- Employee workspace records: GET/POST /mobile/{category}; PATCH /mobile/{category}/{id}. Supported categories include route-plans, territory-assignments, campaigns, support-tickets, onboarding, daily-reports, activity, customer-discovery and reimbursement-notes.
- Requests: GET/POST /requests/me.
- Schedule: GET /schedules/me; includes weekly schedule and published schedule exceptions.
- Expenses/reimbursements: GET/POST /expenses; GET /expenses/me; GET /reimbursements/me; POST/GET /expenses/me/{expenseId}/evidence/{evidenceId}.
- Payroll: GET /payroll/me; GET /payroll/me/{payrollId}/pdf. PDF is a summary of published record values, not a statutory payroll calculation engine.
- Documents: GET /documents/me; GET /documents/{documentId}; POST /documents/me/{documentId}/acknowledge. Acknowledgement is bound to file SHA-256, not a certificate-backed digital signature.
- Notifications: GET /mobile/notifications; PATCH /mobile/notifications/{id} to acknowledge. Manager publishing: POST /notifications (employee.manage), delivery via configured webhook. Push token: POST/GET/DELETE /devices/push-token*.
- Privacy: GET/PUT /privacy/me.

- Push token: POST /devices/push-token; GET /devices/push-token/me; DELETE /devices/push-token/me/{deviceId}. Tokens are encrypted at rest and never returned to the client. Tokens are encrypted with ASP.NET Data Protection and never returned to the mobile client.

## Backend manager contracts
- GET /mobile/admin/{category}, POST /mobile/admin and PATCH /mobile/admin/{category}/{id}, permission request.manage.
- Manager assignments are tenant-scoped and verify the target employee belongs to the same tenant.
- POST /notifications requires employee.manage and queues a notification outbox event.

## Capabilities that remain external or incomplete
- Native push token registration and FCM/APNs delivery require Firebase project configuration, native platform files and provider credentials; these are not fabricated by the client.
- Customer OTP is email possession verification only, not legal identity, SMS, WhatsApp or customer QR identity verification. A trusted email notification webhook must be configured.
- Route/territory and campaign endpoints are employee workflow records; they do not implement route optimization, map-matching, territory polygon engine or a full campaign management engine.
- Visit evidence storage currently uses the configured single-node document storage adapter; production requires private object storage, malware scanning, retention and deletion controls.
- Document acknowledgement is not a certified electronic signature.
- Payroll PDF is a generated summary of published records; statutory payroll, tax, deductions and compliance calculations remain outside this API.
- Biometric unlock is local OS protection only. Device attestation and employee PIN authentication require separate backend contracts.

## Release gates
- Run backend build/tests and Flutter analysis/tests after feature work is complete.
- Validate all API contracts against a deployed backend with tenant and employee fixtures.
- Test employee/tenant/branch isolation, token rotation, QR single-use, OTP expiry/replay, evidence upload/download authorization, offline attendance idempotency and notification outbox behavior.
- Complete Android and iOS builds on the same final Flutter commit.
- Do not enable background location collection; request location only for explicit attendance or visit actions.
