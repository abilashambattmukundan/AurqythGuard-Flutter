# Flutter employee application traceability

This matrix describes the current mobile client and the backend contracts actually present in `AurqythGuard-backend`. A UI route is not considered integrated unless its endpoint exists and enforces employee/tenant authorization.

| Employee capability | Mobile route | Implemented backend contract |
|---|---|---|
| Sign-in / inline MFA / refresh / logout | /login, /profile | POST /identity/login, POST /identity/refresh, POST /identity/logout |
| Employee identity | /profile | GET /identity/me |
| Employee attendance history | /attendance | GET /attendance/me |
| GPS attendance event | /attendance | POST /attendance/events |
| Offline attendance event | /attendance | POST /attendance/events with OfflineSync source and idempotency key |
| QR attendance redemption | /attendance | POST /attendance/qr-redeem |
| Attendance correction history/submission | /leave | GET /attendance/corrections/me, POST /attendance/corrections |
| Leave history/submission | /leave | GET /leave/me, POST /leave |
| Employee tasks and status | /tasks | GET /tasks/me, PATCH /tasks/{taskId}/status |
| Employee visits and lifecycle | /visits | GET /visits/me, PATCH /visits/{visitId} (start/complete) |
| Expense claim history/submission | /expenses | GET /expenses/me, POST /expenses |
| Published payroll records | /payslips | GET /payroll/me |
| Employee documents and download | /documents | GET /documents/me, GET /documents/{documentId} |
| Device registration/revocation | not yet surfaced | POST /devices, DELETE /devices/{deviceId} |
| Schedules | /schedules | GET /schedules is permission:schedule.manage; GET /employees/{employeeId}/schedules requires employee.read; no dedicated self-service schedule endpoint |
| Dashboard | /home | GET /dashboard/overview |

## Backend capabilities not currently exposed
Customer discovery and CRM, customer OTP/QR verification, visit evidence upload, task campaigns and attachments, route/territory planning, support tickets, notification inbox and push-token registration, work-mode employee policy, shift/break self-service, schedule exceptions, employee-facing reimbursement statements, PDF payslip download, e-signature, onboarding progress, privacy preference APIs, daily reports and productivity analytics are not present in the current backend endpoint map. The Flutter client must not call guessed URLs or present mock success for these capabilities.

## Authorization boundary
Flutter uses application-managed employee authentication only. Administrator accounts use Entra authentication in the web application. The backend remains authoritative for tenant, employee, branch, role, permission, schedule and resource authorization. UI visibility and offline display checks are never a security boundary.
