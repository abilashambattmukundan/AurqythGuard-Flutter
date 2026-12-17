# Flutter employee application traceability

The Flutter feature branch targets the backend API additions in `AurqythGuard-backend` branch `feature/flutter-mobile-api-completion`. These branches must be integrated together before deploying mobile changes.

| Capability | Mobile route | Backend contract |
|---|---|---|
| Employee sign-in/MFA/refresh/logout | /login, /profile | POST /identity/login, /identity/refresh, /identity/logout; GET /identity/me |
| Attendance/GPS/offline/QR | /attendance | GET /attendance/me; POST /attendance/events, /attendance/sync, /attendance/qr-redeem |
| Attendance corrections/exceptions | /leave | GET/POST /attendance/corrections/me, /attendance/corrections; GET /attendance/exceptions/me |
| Leave | /leave | GET /leave/me; POST /leave |
| Weekly schedules/exceptions | /schedules | GET /schedules/me |
| Tasks/campaigns | /tasks | GET /tasks/me; PATCH /tasks/{taskId}/status; /mobile/campaigns |
| Visits and evidence | /visits | GET /visits/me; PATCH /visits/{visitId}; POST/GET /visits/me/{visitId}/evidence |
| CRM leads/follow-ups | /visits > Leads | GET /crm/leads/me; POST /crm/leads/{leadId}/follow-ups/me |
| Customer email OTP | /visits > Verification | POST /customer-verifications/challenges; POST /customer-verifications/{id}/verify |
| Customer discovery | /visits > Discovery | /mobile/customer-discovery |
| Route and territory records | /routes | /mobile/route-plans; /mobile/territory-assignments |
| Employee support tickets | /support | GET/POST /mobile/support-tickets |
| Employee requests | /requests | GET/POST /requests/me |
| Expenses/reimbursements | /expenses | GET/POST /expenses; GET /expenses/me; GET /reimbursements/me; POST/GET /expenses/me/{expenseId}/evidence |
| Published payslip and PDF | /payslips | GET /payroll/me; GET /payroll/me/{payrollId}/pdf |
| Documents/download/acknowledgement | /documents | GET /documents/me; GET /documents/{documentId}; POST /documents/me/{documentId}/acknowledge |
| Notifications/read state/push registration | /notifications, app session | GET /mobile/notifications; PATCH /mobile/notifications/{id}; POST/GET/DELETE /devices/push-token; manager POST /notifications |
| Onboarding | /onboarding | /mobile/onboarding |
| Privacy preferences | /privacy | GET/PUT /privacy/me |
| Daily reports/activity | /daily-reports, /activity | /mobile/daily-reports; /mobile/activity |
| Dashboard | /home | GET /dashboard/overview |

## Product boundaries still requiring separate work

- FCM token registration/rotation/revocation is integrated. Actual background FCM/APNs delivery requires the organisation Firebase project, APNs setup and backend provider/webhook credentials.
- Customer verification currently verifies email possession only; it is not legal identity verification, SMS/WhatsApp OTP or QR identity verification.
- Route/territory and campaign records do not implement route optimization, geospatial territory engines or a complete campaign execution engine.
- Visit evidence currently uses the backend's single-node document storage adapter; production requires private object storage, malware scanning, retention and deletion controls.
- Document acknowledgement is SHA-256 version-bound but is not a certified electronic signature.
- Payslip PDF is a summary of published payroll record values, not a statutory payroll engine or compliance calculation.
- Device attestation and server-verified employee PIN are not yet integrated. Biometric unlock remains local OS protection.

## Authorization boundary

Flutter uses application-managed employee authentication only. Administrator accounts use Entra authentication in the web application. Backend routes derive tenant and employee scope from the validated session; client-side visibility is never a security boundary.

## Release gates

After feature implementation is complete, run backend build/tests and Flutter analysis/tests, then validate API contracts against a deployed backend with tenant/employee fixtures. Test tenant isolation, token rotation, QR single-use, OTP expiry/replay, evidence authorization, offline attendance idempotency and notification outbox behavior. Complete Android and iOS builds on the same final Flutter commit.
