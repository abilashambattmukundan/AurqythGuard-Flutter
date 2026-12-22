# Flutter ↔ backend contract closure

This document records the contract boundary for the native employee, manager and field-operations client. The web application remains the comprehensive tenant/platform administration experience; Flutter must not duplicate platform-owner controls.

## Canonical baseline
- Flutter implementation baseline: `feature/mobile-auth-contract` (PR #2).
- Backend contracts are checked against `AurqythGuard-backend/main`, not the historical backend PR #10 reference in the Flutter PR description.
- All protected APIs remain authoritative for tenant, branch, employee and permission checks. Client-side navigation is presentation only.

## Verified mobile API routes on backend main

| Capability | Route | Flutter responsibility | Contract notes |
|---|---|---|---|
| Employee schedule | `GET /api/v1/schedules/me` | Read schedule and exceptions | Employee-scoped |
| Attendance exceptions | `GET /api/v1/attendance/exceptions/me` | Employee exception history | Employee-scoped |
| Approved reimbursements | `GET /api/v1/reimbursements/me` | Employee reimbursement view | Approved claims only |
| Assigned CRM leads | `GET /api/v1/crm/leads/me` | Assigned lead list | Employee-scoped |
| Lead follow-up | `POST /api/v1/crm/leads/{leadId}/follow-ups/me` | Schedule follow-up | Lead must belong to employee |
| Visit location | `POST /api/v1/visits/me/{visitId}/location` | Explicit location evidence | Backend route exists; capture only on explicit visit action |
| Visit evidence | `POST /api/v1/visits/me/{visitId}/evidence` | Upload evidence | Multipart; storage/retention controls remain deployment requirements |
| Visit evidence download | `GET /api/v1/visits/me/{visitId}/evidence/{evidenceId}` | Download evidence | Employee/tenant scoped |
| Expense evidence | `POST /api/v1/expenses/me/{expenseId}/evidence` | Upload receipt | Upload is separate from claim; expose retry/reconciliation |
| Expense evidence download | `GET /api/v1/expenses/me/{expenseId}/evidence/{evidenceId}` | Download receipt | Employee/tenant scoped |
| Manager mobile workspace | `GET /api/v1/mobile/admin/{category}` | Read assigned work items | Requires `request.manage` |
| Manager assign work | `POST /api/v1/mobile/admin` | Assign employee work | Requires `request.manage` |
| Manager transition | `PATCH /api/v1/mobile/admin/{category}/{id}` | Transition assigned work | Requires `request.manage`; invalid transitions return conflict |
| Employee requests | `GET/POST /api/v1/requests/me` | Submit and track requests | Employee-scoped |
| Manager request inbox | `GET /api/v1/requests` | Review employee requests | Requires `request.manage`; page/pageSize |
| Manager decision | `POST /api/v1/requests/{requestId}/resolve` | Approve/reject with note | Requires `request.manage`; one-time resolution |
| Manager assignment queue | `GET /api/v1/mobile/admin/{category}?employeeId={id}` | View selected employee's assigned workflows | Requires `request.manage`; branch-scoped after backend scope closure |
| Manager assignment create | `POST /api/v1/mobile/admin` | Assign category/title/description/payload to an active employee | Requires `request.manage`; backend validates target employee branch access |
| Manager assignment transition | `PATCH /api/v1/mobile/admin/{category}/{id}` | Move assigned work through supported statuses | Requires `request.manage`; backend validates item branch access and transition rules |
| Manager schedule overview | `GET /api/v1/schedules` | Read weekly schedules across permitted branches | Requires `schedule.manage`; backend resolves branch scope |
| Manager schedule creation | `POST /api/v1/schedules` | Create a weekly schedule for an active employee | Requires `schedule.manage`; backend validates employee, branch, timezone and branch access |
| Manager dashboard | `GET /api/v1/dashboard/overview` | Read workforce counts, check-ins, visits trend and pending leave/correction counts | Backend resolves tenant and branch scope; team-wide metrics require `employee.read` |
| Manager schedule exceptions | `GET/POST /api/v1/schedule-exceptions` | List and create day-off, shift-override and unavailability records | Requires `schedule.manage`; new exceptions enter Pending review; backend validates employee, tenant and branch scope |
| Amend schedule exception | `PUT /api/v1/schedule-exceptions/{exceptionId}` | Edit date/type/reason/times while Pending | Requires `schedule.manage`; tenant and branch scoped; approved/rejected/cancelled records are immutable |
| Review schedule exception | `POST /api/v1/schedule-exceptions/{exceptionId}/review` | Approve or reject with optional note | Requires `schedule.manage`; Pending only; writes audit entry |
| Cancel schedule exception | `POST /api/v1/schedule-exceptions/{exceptionId}/cancel` | Cancel Pending or Approved exception with reason | Requires `schedule.manage`; tenant and branch scoped; writes audit entry |
| Attendance correction review | `GET/POST /api/v1/attendance/corrections`, `/attendance/corrections/{correctionId}/review` | Review submitted correction with decision note | Requires `attendance.review`; branch-scoped; request body `{ approve, note }` |
| Leave review | `GET/POST /api/v1/leave`, `/leave/{leaveId}/review` | Review submitted leave with decision note | Requires `leave.review`; branch-scoped; request body `{ approve, note }`; only `Submitted` can be reviewed |
| Publish employee notification | `POST /api/v1/notifications` | Manager communication | Requires `employee.manage` |
| Customer email challenge | `POST /api/v1/customer-verifications/challenges` | Email possession challenge | Rate limited; not legal identity verification |
| Customer email verify | `POST /api/v1/customer-verifications/{id}/verify` | Complete email challenge | Rate limited |
| Document acknowledgement | `POST /api/v1/documents/me/{documentId}/acknowledge` | Acknowledge document version | Not a certificate-backed digital signature |
| Privacy preferences | `GET/PUT /api/v1/privacy/me` | Read/update preferences | Employee-scoped |
| Push token | `POST /api/v1/devices/push-token` | Register device token | Provider delivery needs Firebase/APNs and server credentials |
| Push devices | `GET/DELETE /api/v1/devices/push-token/me` | View/revoke device registration | Employee-scoped |

## Contract gaps and follow-up
1. **Navigation contract:** backend has no dedicated employee navigation/permission manifest. A hard-coded module list is not authorization. Add a versioned server-derived capability response before relying on role-specific navigation.
2. **Manager role context:** request, attendance-correction and leave review routes are permission-gated. Mobile-admin list/create/transition branch isolation and the complete schedule-exception lifecycle are implemented on backend PR #56, but remain unavailable on backend main until that PR is merged. The current schedule-exception endpoints use `schedule.manage` for both management and review; a distinct `schedule.review` grant and role-matrix migration are still open. Expand branch-scoped operational analytics after the authenticated multi-branch contract tests are in place.
3. **Attendance offline replay:** in-process queue mutations are now serialized and duplicate idempotency keys are ignored. Multi-process coordination, crash-safe replay and PostgreSQL idempotency still require integration tests; secure storage is not a transactional database.
4. **Evidence lifecycle:** upload success/failure, malware scan state, retention, object storage and retry/reconciliation need explicit states. Do not claim evidence is attached when upload failed.
5. **Visit command contract:** verify allowed transition names and state machine from backend implementation before sending actions.
6. **CRM:** employee lead and follow-up APIs are not a full customer/campaign administration contract.
7. **Platform controls:** tenant onboarding, subscriptions, billing, payment provider administration, security telemetry and platform-wide compliance remain web-first.
8. **Signing:** employee acknowledgement is not a legally qualified electronic signature. Signing provider lifecycle and template governance remain web-first.
9. **Push delivery:** token registration does not prove APNs/FCM delivery. Validate provider credentials, lifecycle and telemetry.

## Staged mobile scope
- **Stage 0 — Contract and security:** endpoint inventory, production-safe configuration, auth refresh/revocation, permission-derived navigation and read-only CI permissions.
- **Stage 1 — Employee foundation:** attendance/offline replay, schedules, leave, expenses/evidence, visits and employee requests.
- **Stage 2 — Manager operations:** request approvals, attendance-correction and leave review queues, employee work assignment/status transitions, and schedule exception create/edit/review/cancel flows are implemented in Flutter. Assignment branch isolation and the schedule-exception lifecycle depend on backend PR #56; separate `schedule.review` permission and expanded operational analytics remain open.
- **Stage 3 — Field operations:** CRM lead follow-up, visit evidence, route execution, location evidence and offline recovery.
- **Stage 4 — Workforce insights:** role-tailored dashboards and reports, with export only where supported by backend.
- **Stage 5 — Release hardening:** Android/iOS builds, permission audit, API contract tests, PostgreSQL integration and provider acceptance tests.

## Validation policy
A green Flutter static-analysis/test run does not prove backend compatibility. Release acceptance requires Flutter analyze/tests, Android build, iOS simulator build, backend unit/integration tests, and authenticated integration tests against a migrated backend environment. Never merge or deploy based only on a generated demo build.
