# Push notification setup

The employee app includes Firebase Cloud Messaging token registration and foreground notification display. Firebase credentials are intentionally not committed.

## Firebase project configuration

1. Create or select the organisation's Firebase project.
2. Register the Android application using the exact Android application ID from `android/app/build.gradle`.
3. Register the iOS application using the exact iOS bundle identifier.
4. Enable Firebase Cloud Messaging.
5. Configure APNs authentication for the iOS application and enable Push Notifications capability in the Apple developer profile.
6. Supply the Firebase app values at build time. Do not commit them to source control or print service-account secrets in CI logs.

Build example:

```bash
flutter build apk --release \
  --dart-define=DEMO_MODE=false \
  --dart-define=API_BASE_URL=https://api.example.com/api/v1 \
  --dart-define=FIREBASE_API_KEY=<firebase-api-key> \
  --dart-define=FIREBASE_APP_ID=<firebase-app-id> \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=<sender-id> \
  --dart-define=FIREBASE_PROJECT_ID=<project-id>

flutter build ios --release \
  --dart-define=DEMO_MODE=false \
  --dart-define=API_BASE_URL=https://api.example.com/api/v1 \
  --dart-define=FIREBASE_API_KEY=<firebase-api-key> \
  --dart-define=FIREBASE_APP_ID=<firebase-ios-app-id> \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=<sender-id> \
  --dart-define=FIREBASE_PROJECT_ID=<project-id> \
  --dart-define=FIREBASE_IOS_BUNDLE_ID=<ios-bundle-id>
```

The Firebase API key and app ID are client configuration values, not service-account credentials. Keep service-account private keys only in the backend notification provider's secret manager.

## Runtime behavior

- If Firebase configuration is absent, the app continues to work and skips push registration.
- After employee login/session restore, the app requests OS notification permission, obtains the FCM token and registers it with `POST /devices/push-token`.
- Token refresh updates the same device registration.
- Foreground notifications are displayed using the local notifications plugin.
- Disabling push notifications in Privacy revokes the current device token. The backend also suppresses webhook notification delivery for employees whose push preference is disabled.
- Sign-out revokes the current device registration.

Background delivery still requires a configured backend provider/webhook integration with FCM/APNs credentials. Android and iOS builds must be validated with the organisation's Firebase and APNs configuration before release.
