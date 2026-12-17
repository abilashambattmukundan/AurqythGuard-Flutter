# Flutter employee application traceability

This is the employee mobile scope. Company administration, HR approval queues, customer portal and platform super-admin controls remain in their respective web applications.

| Employee capability | Mobile route | API contract |
|---|---|---|
| Secure sign-in and MFA | /login | POST /identity/login, POST /identity/mfa/verify |
| Employee identity/profile | /profile | GET /identity/me |
| Optional biometric session unlock | /profile, /splash | OS local authentication + secure storage preference |
| Work-window policy | all employee routes | GET /work-mode/policy |
| Attendance and GPS | /attendance | GET /attendance/me, POST /attendance/check-in, POST /attendance/check-out |
| Office policy | /attendance | GET /hr/office-location/employee |
| Offline attendance queue | /attendance | Secure local queue; idempotent replay to attendance endpoints |
| Customer visits | /visits | GET /visits |
| Tasks and campaigns | /tasks | GET /tasks |
| Routes and territories | /routes | GET /routes |
| Field activity | /activity | GET /locations/activity |
| Published shifts | /schedules | GET /schedules |
| Leave and break records | /leave | GET /attendance/leave |
| Leave, permission, resignation, claims | /requests | GET/POST /hr/requests/me |
| Claim proof attachment | /requests | Multipart POST /hr/requests/me |
| Payslips | /payslips | GET /hr/payroll/payslips/me, GET /hr/payroll/payslips/{id}/download |
| Employee documents and e-sign consent | /documents | GET /hr/documents/me, POST /hr/documents/{id}/sign |
| Helpdesk | /support | GET/POST /support/tickets/me |
| Notifications | /notifications | GET /notifications |
| Daily work reports | /daily-reports | GET /reports/daily |
| Onboarding status | /onboarding | GET /hr/onboarding |
| Expenses | /expenses | GET /expenses |
| Privacy information | /privacy | GET /privacy |

## Integration gaps
See [MOBILE_API_GAPS.md](MOBILE_API_GAPS.md). In particular, native bearer-token authentication, signed offline policy verification, device binding/PIN, visit/task command APIs, attendance corrections, push registration and evidence upload need backend contracts before end-to-end release validation.

## Authorization
The backend is the authorization boundary. Client-side role visibility and work-window gating are presentation controls only. Every operation must enforce user, tenant, branch, schedule and resource permissions server-side.
