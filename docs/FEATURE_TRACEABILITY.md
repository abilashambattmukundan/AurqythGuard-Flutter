# Flutter employee application traceability

This is the employee mobile scope. Company administration, HR approval queues, customer portal and platform super-admin controls remain in their respective web applications.

| Employee capability | Mobile route | API contract |
|---|---|---|
| Secure sign-in and MFA | /login | POST /identity/login, POST /identity/mfa/verify |
| Employee identity/profile | /profile | GET /identity/me |
| Work-window policy | /attendance | GET /work-mode/policy |
| Attendance and GPS | /attendance | GET /attendance/me, POST /attendance/check-in, POST /attendance/check-out |
| Office policy | /attendance | GET /hr/office-location/employee |
| Offline attendance queue | /attendance | Secure local queue; idempotent replay to attendance endpoints |
| Customer visits | /visits | GET /visits |
| Tasks and campaigns | /tasks | GET /tasks |
| Routes and territories | /routes | GET /routes |
| Field activity | /activity | GET /locations/activity |
| Leave, permission, resignation, claims | /requests | GET/POST /hr/requests/me |
| Claim proof attachment | /requests | Multipart POST /hr/requests/me |
| Payslips | /payslips | GET /hr/payroll/payslips/me, GET /hr/payroll/payslips/{id}/download |
| Employee documents and e-sign consent | /documents | GET /hr/documents/me, POST /hr/documents/{id}/sign |
| Helpdesk | /support | GET/POST /support/tickets/me |
| Notifications | /notifications | GET /notifications |
| Daily work reports | /daily-reports | GET /reports/daily |
| Onboarding status | /onboarding | GET /hr/onboarding |
| Expenses | /expenses | GET /expenses |

## Integration gaps requiring backend confirmation

- Native mobile authentication must return a short-lived bearer token (or explicitly support secure cookie sessions in Flutter); the web contract currently documents cookie/XSRF sessions.
- Confirm exact work-mode policy fields, signature verification key/algorithm and signed offline policy format. Client-side time checks are only UX controls; the backend must enforce the policy.
- Confirm attendance idempotency contract and offline event acceptance rules, including whether stale GPS fixes may be replayed.
- Confirm QR challenge payload schema and server verification endpoint before enabling customer visit QR workflows.
- Confirm push notification registration endpoint and mobile device binding/enrollment endpoints.
- Confirm attachment size/type limits, document preview/download endpoints, pagination and error schema.
- Background work scheduling, app lifecycle restrictions and OS permission declarations must be completed and tested on physical Android/iOS devices.
