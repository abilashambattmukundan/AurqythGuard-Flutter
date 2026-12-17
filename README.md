# AurqythGuard Flutter

Native Flutter employee application for AurqythGuard.

This repository contains the mobile employee experience. It follows the visual design system of AurqythGuard-Frontend and consumes the shared AurqythGuard API. The app is not a WebView wrapper.

## Development
Flutter stable is required. Run:
```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

## Architecture
Feature-first Flutter application with Riverpod, GoRouter, Dio, secure session handling, local encrypted persistence, offline attendance outbox, and API-backed employee workflows.

## Security
Backend authorization is authoritative. Location collection is limited to explicitly configured work windows and disclosed attendance/visit actions. The app must not silently track employees outside authorized work periods. Offline events are queued securely and synchronized with idempotency keys.
