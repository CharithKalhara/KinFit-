# Kinfit

Kinfit is a Flutter app for privacy-conscious movement coaching. Pose estimation
uses Google's MediaPipe Pose Landmarker model on device. The app is an early
development build, not a medical device.

## Download for Android

[Download the latest KinFit APK](https://github.com/CharithKalhara/KinFit-Android_IOS/releases/latest/download/KinFit.apk)

GitHub Actions builds a signed APK on each push to `main` and publishes it to
[Releases](https://github.com/CharithKalhara/KinFit-Android_IOS/releases).
You can also run **Build and publish Android APK** manually from the Actions tab.
An existing installation signed with an Android debug key must be removed
before installing the first distribution build. Uninstalling removes local app data.

## Run locally

1. Install Flutter 3.44 or newer, an Android toolchain, and target Android 9 / API 28 or later. iOS builds target iOS 15 or later and require macOS with Xcode.
2. From this directory run `flutter pub get`.
3. The MediaPipe Pose Landmarker Full model is bundled at
   `assets/mediapipe/pose_landmarker_full.task` and verified against its
   SHA-256 checksum. Pose inference runs on device. Google reports higher
   landmark accuracy than Lite; Full keeps CPU performance suitable for
   real-time coaching compared with the heavier variant.
4. Run `flutter run` on an Android device or emulator. Camera access is asked
   only when a user opens workout preparation.

## Firebase authentication setup

Firebase email/password sign-in, account creation, password reset, and
sign-out are implemented for project `kinfit-c9066`. The Android and iOS app IDs
are both `com.kinfit.kinfit`. Platform options are generated in
`lib/firebase_options.dart`; Android's Google Services configuration is in
`android/app/google-services.json`.

Enable Email/Password under Firebase Console > Authentication > Sign-in method
to allow account creation and sign-in. Do not add Firebase service-account keys
to the app repository.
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
- [x] On-device MediaPipe Full model and camera inference pipeline
- [x] Skeleton visualization, confidence gating, movement counting, local history
- [x] Core movement unit tests
- [x] Firebase email/password authentication, registration, reset, and sign-out
- [ ] Implement Firebase profile sync/account deletion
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


follow the setup above before account sign-in can connect to project
`kinfit-c9066`. Profile sync remains unimplemented. Exercise angle thresholds
are documented coaching defaults; validate
them with representative device positions before relying on them. The app does
not make medical or injury-risk determinations. iOS builds require Xcode on
macOS and cannot be validated from Windows.

## Getting Started

`flutter analyze`, `flutter test`, and `flutter build apk --debug` currently
pass. Android requires API 28 or newer for the bundled MediaPipe runtime; iOS
is configured for 15 or newer. Live camera, orientation, inference speed, and
count thresholds still need testing on physical devices.
