# Flutter employee application traceability

This is the employee mobile scope. Company administration, HR approval queues, customer portal and platform super-admin controls remain in their respective web applications.

| Employee capability | Mobile route | API contract |
|---|---|---|
| Secure sign-in and inline MFA | /login | POST /identity/login (tenantCode, email, password, optional mfaCode); POST /identity/refresh; POST /identity/logout |
| Employee identity/profile | /profile | GET /identity/me |
| Permission-scoped navigation | app shell | GET /identity/me/navigation |
| Optional biometric session unlock | /profile, /splash | OS local authentication + secure storage preference |
| Work-window policy | all employee routes | GET /work-mode/policy |
| Attendance and GPS | /attendance | GET /attendance/me, POST /attendance/check-in, POST /attendance/check-out |
| Office policy | /attendance | GET /hr/office-location/employee |
| Offline attendance queue | /attendance | Secure local queue; idempotent replay to attendance endpoints |
| Customer visits | /visits | GET /visits |
| Customer discovery | /visits | GET /customers/discovery |
| Visit lifecycle and evidence | /visits | GET /visits/lifecycle, GET /visits/evidence |
| Dynamic QR/OTP challenges | /visits | GET /verification/challenges |
| Tasks and campaigns | /tasks | GET /tasks, GET /campaigns |
| Routes and territories | /routes | GET /routes |
| Field activity | /activity | GET /locations/activity |
| Published shifts | /schedules | GET /schedules |
| Leave and break records | /leave | GET /attendance/leave |
| Schedule and attendance exceptions | /leave | GET /schedules/exceptions, GET /attendance/exceptions |
| Attendance corrections | /leave | GET /attendance/corrections |
| Leave, permission, resignation, claims | /requests | GET/POST /hr/requests/me |
| Claim proof attachment | /requests | Multipart POST /hr/requests/me |
| Expense claims and reimbursements | /expenses | GET /expenses, GET /expenses/reimbursements |
| Payslips | /payslips | GET /hr/payroll/payslips/me, GET /hr/payroll/payslips/{id}/download |
| Employee documents and e-sign consent | /documents | GET /hr/documents/me, POST /hr/documents/{id}/sign |
| Helpdesk | /support | GET/POST /support/tickets/me |
| Notifications | /notifications | GET /notifications |
| Daily work reports and productivity | /daily-reports | GET /reports/daily, GET /analytics/productivity, GET /hr/analytics/performance |
| Onboarding status | /onboarding | GET /hr/onboarding |
| Privacy information | /privacy | GET /privacy |

## Integration gaps
See [MOBILE_API_GAPS.md](MOBILE_API_GAPS.md). Key gaps are signed offline policy verification, device binding/PIN, visit/task command APIs, attendance correction submission, push registration and visit evidence upload. Native mobile bearer-token authentication and rotating refresh sessions are implemented; administrators use Entra through the web application. Read-only data views do not imply that the corresponding field action is complete.

## Authentication provider boundary
The Flutter employee application uses application-managed tenant-code/email/password authentication with optional MFA. It sends `X-Client-Type: mobile` and stores the rotating access/refresh token pair only in platform secure storage. Administrator roles authenticate through the Entra-enabled web application and are rejected by the backend's password login endpoint.

## Authorization
The backend is the authorization boundary. Client-side role visibility and work-window gating are presentation controls only. Every operation must enforce user, tenant, branch, schedule and resource permissions server-side.
