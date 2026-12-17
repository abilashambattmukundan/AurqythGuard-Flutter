# AurqythGuard Flutter

Native Flutter employee application for AurqythGuard. This app shares the dark navy, cyan/turquoise, violet and glass-panel design language of the AurqythGuard React frontend; it is not a WebView.

## Current application areas
- Secure employee sign-in using tenant code, email, password and optional inline MFA; rotating access/refresh sessions in platform secure storage.
- Optional OS biometric unlock for a saved session.
- Role-scoped employee shell and work-window gate.
- GPS attendance check-in/check-out, optional QR challenge scan, office policy display and secure-storage offline outbox with ordered idempotent replay.
- Visits, tasks, routes, field activity, schedules, leave/break records and daily reports.
- Leave, permission, resignation and proof-backed expense requests.
- Payslip downloads, employee documents/e-sign consent and support tickets.
- Notifications, onboarding progress, privacy information and employee profile.

The app is built around the Field Employee scope in the web navigation registry. Company administration, HR approval queues, customer portal and platform super-admin workflows remain in their respective web applications.

## Technology
- Flutter stable / Dart
- Riverpod, GoRouter and Dio
- Flutter Secure Storage
- Geolocator, Connectivity Plus and Mobile Scanner
- Local Authentication and File Picker

## Setup
1. Install Flutter stable and Android Studio / Xcode.
2. Clone this repository.
3. Run `flutter pub get`.
4. Run with your backend URL:

```sh
flutter run --dart-define=DEMO_MODE=false --dart-define=API_BASE_URL=https://YOUR-API-HOST/api/v1
```

5. Validate with `flutter analyze --fatal-warnings`, `flutter test`, `flutter build apk --debug` and `flutter build ios --simulator --no-codesign` on macOS.

The CI workflow generates missing native scaffolding and persists Android/iOS project files on the development branch. Never commit signing keys, API credentials or production secrets.

## Authentication boundary
- This employee app uses application-managed authentication only; it does not initiate Microsoft Entra login.
- Company Owner, Company Admin, HR Admin and FieldGuard Super Admin authenticate through the Entra-enabled web application.
- The mobile client sends `X-Client-Type: mobile`, persists the API refresh token securely, rotates it after 401 responses and revokes it on sign-out.

## Backend integration
See [docs/FEATURE_TRACEABILITY.md](docs/FEATURE_TRACEABILITY.md) and [docs/MOBILE_API_GAPS.md](docs/MOBILE_API_GAPS.md). The API URL default is a placeholder; always provide the actual environment URL with `--dart-define`.

## Privacy and security boundaries
- No long-lived access token is stored in plain preferences.
- Attendance outbox is stored using the platform secure-storage facility; replay preserves event order and idempotency keys.
- Location is requested only for explicit attendance/visit actions; no always-on location permission is declared.
- Work-window UI gating is not a security boundary. The backend must enforce schedule and tenant policy.
- The app does not disable other phone apps or claim device-wide control outside its own application.
