# Local setup

1. Install the current Flutter stable SDK and Android Studio / Xcode.
2. Clone this repository and check out `development/flutter-app`.
3. Run `flutter pub get`.
4. Run the app with the backend URL supplied at build/run time:

```sh
flutter run --dart-define=DEMO_MODE=false --dart-define=API_BASE_URL=https://YOUR-API-HOST/api/v1
```

5. Validate with `flutter analyze --fatal-infos`, `flutter test` and `flutter build apk --debug`.

Never commit API credentials, signing keys, keystores, or production secrets. Configure Android signing and iOS provisioning through protected CI secrets before a release build.

## Platform permissions

- Location is requested only for explicit attendance / visit actions.
- Camera permission is used for QR scanning.
- Notification permission is requested only when notification delivery is enabled.
- No always-on/background location permission is declared.
- The backend remains authoritative for geofence, schedule, identity, device and role enforcement.

## API URL

The current default API URL is a placeholder. Always pass the actual environment URL using `--dart-define=API_BASE_URL=...` before testing against a backend.
