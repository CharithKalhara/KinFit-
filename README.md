# Kinfit

Kinfit is a Flutter app for privacy-conscious movement coaching. Pose estimation
uses Google's MediaPipe Pose Landmarker model on device. The app is an early
development build, not a medical device.

## Run locally

1. Install Flutter 3.44 or newer, an Android toolchain, and target Android 9 / API 28 or later. iOS builds target iOS 15 or later and require macOS with Xcode.
2. From this directory run `flutter pub get`.
3. The verified Pose Landmarker model is bundled at `assets/mediapipe/`.
   To re-bundle it after changing the MediaPipe model selection, run
   `dart run mediapipe_core:bundle_models`.
4. Run `flutter run` on an Android device or emulator. Camera access is asked
   only when a user opens workout preparation.
5. To connect account screens to a service, run with
   `--dart-define=API_BASE_URL=https://your-api-host/api/v1`.

## Implemented in this development slice

- Flutter foundation, Material 3 design tokens, Riverpod app scope and GoRouter.
- Splash, onboarding and General Fitness / Supported Movement mode choice.
- Dashboard, exercise list and instructions, local daily check-in, profile, and
  local workout history.
- Android/iOS camera permission declarations, live preview, local MediaPipe
  Pose Landmarker, normalized skeleton overlay, confidence gating, joint angle
  math, and configurable movement state rules for squats, knee raises and chair
  stands. The user explicitly starts the session after tracking is visible.
- Camera frames are not recorded or uploaded. Only the derived repetition count
  and duration are stored locally.
- Google documents that its native MediaPipe runtime sends task, performance,
  and app/device version usage metrics to Google; it does not send input images
  or landmarks. This is disclosed in onboarding and settings. Review the app's
  store privacy declarations and consent language before release.
- Validated login, registration, and password-reset screens; a centralized Dio
  client, secure token storage, and an environment-configured API boundary.
- Unit tests for joint angles and repetition state transitions.

## Completion checklist

- [x] New Flutter project and Android/iOS scaffolding
- [x] New brand theme and navigable first-run experience
- [x] Supported exercise instructions and local check-ins
- [x] On-device MediaPipe model bundling and camera inference pipeline
- [x] Skeleton visualization, confidence gating, movement counting, local history
- [x] Core movement unit tests
- [ ] Connect auth client to the actual Spring Boot contract; profile sync and
  account deletion remain unimplemented
- [ ] Configurable assessment feedback and separately reviewed stop-state rules
- [x] Dedicated 30-second chair stand test timer, count, and local result
- [ ] Skeleton-only playback and user-controlled sharing
- [x] Larger-text preference applied app-wide and voice preference persisted
- [x] Dashboard/auth form widget coverage and movement unit tests
- [x] Android debug APK build
- [ ] Android device/emulator validation and iOS device validation
- [ ] Release signing, store assets, and deployment guide
- [ ] Store privacy declarations and product privacy policy review

## Notes and limits

This repository does not include the Spring Boot service, credentials, or an
API contract. The auth screens and client are prepared, but requests require an
`API_BASE_URL` and the service must implement `/auth/login`, `/auth/register`,
and `/auth/forgot-password`, returning an `accessToken` (and optionally a
`refreshToken`) for successful login/registration. Account authentication and
cloud sync have not been verified. Exercise angle thresholds are documented coaching defaults; validate
them with representative device positions before relying on them. The app does
not make medical or injury-risk determinations. iOS builds require Xcode on
macOS and cannot be validated from Windows.

## Getting Started

`flutter analyze`, `flutter test`, and `flutter build apk --debug` currently
pass. Android requires API 28 or newer for the bundled MediaPipe runtime; iOS
is configured for 15 or newer. Live camera, orientation, inference speed, and
count thresholds still need testing on physical devices.
