# BB Academy

The Flutter app (Android + iOS) for parents of BB Academy students: Reached Home
each evening, attendance, performance, tests, behaviour, discipline, fees and
receipts. It talks only to the existing `bb_tution_management.mobile_api` backend.
See [API_NOTES.md](API_NOTES.md) for how the app reads that API and where it
differs from the original brief.

## Requirements

- Flutter 3.50+ (Dart 3.14). Material and Cupertino come from the `material_ui` and
  `cupertino_ui` packages.
- Android: JDK 17 and an Android SDK with platform 36.
- iOS: Xcode 26 and CocoaPods. The minimum iOS version is **15.0**.

```sh
flutter pub get
flutter gen-l10n          # also runs automatically on build
flutter analyze
flutter test              # unit, widget, golden and flow tests (74)
```

## Staff sign-in

The Login screen has a **Parent / Staff** switch. Staff sign in with their desk
(Frappe User) username, email or mobile and their desk password. The account must
have one of these roles: Teacher, Receptionist, Attendance Manager or System Manager.
Site config `parent_app.staff_roles` can change that list. The token is sent in
`X-Staff-Token` (`mobile_api/staff.py`).

The staff screen: choose a standard and batch, tap **Class Started** and then
**Class Ended**. Once a class is ended, its parents can tap Reached Home. The board
shows each student as reached (with the time and how many minutes after class
ended), not reached, overdue or absent. It has a call button for each parent and
refreshes every 30 s. Earlier days can be opened from the calendar icon.

Server-side, Reached Home now opens when staff end the class (`Class Session`), not
from the Batch Timing timetable. To go back to the timetable rule, set
`parent_app.reached_home_gate = "timing"`.

## Configuration

Build-time values, passed with `--dart-define`:

| Name | Default | Notes |
|---|---|---|
| `API_BASE_URL` | `https://bbacademy.dreamtechsolution.com` | Must be HTTPS. Release builds block cleartext. |
| `FLAVOR` | `prod` | `dev` or `prod`. Use the same value as `--flavor`. |
| `PRIVACY_POLICY_URL` | placeholder | **Needed from the academy.** |
| `APP_STORE_URL` | placeholder id | Set once the App Store record exists. Used by the update screens. The Play link is built from the package name. |

### Flavors

| | Android `--flavor` | App id | Name |
|---|---|---|---|
| dev | `dev` | `com.bbacademy.parent.dev` | BB Academy (dev) |
| prod | `prod` | `com.bbacademy.parent` | BB Academy |

```sh
flutter run --flavor dev --dart-define=FLAVOR=dev --dart-define=API_BASE_URL=https://staging.example.com
```

**iOS schemes have not been created yet:** they need Xcode. In Xcode, duplicate the
Runner build configurations as `Debug-dev`/`Release-dev` and `Debug-prod`/`Release-prod`,
add `dev` and `prod` schemes, and set `PRODUCT_BUNDLE_IDENTIFIER` to
`com.bbacademy.parent.dev` for the dev configurations. Until then, build iOS without
`--flavor`. The app is then the prod bundle id, and the API is chosen by `--dart-define`.

## Release builds

### Android (.aab for Play)

1. Create an upload keystore once (keep it, and its passwords, outside the repo):
   `keytool -genkey -v -keystore ~/bb-parent-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Create `android/key.properties` (git-ignored):
   ```properties
   storeFile=/home/you/bb-parent-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```
   Without this file, release builds are signed with the debug key and cannot be
   uploaded to Play.
3. Build:
   ```sh
   flutter build appbundle --flavor prod --release --dart-define=FLAVOR=prod
   ```
   The bundle is written to `build/app/outputs/bundle/prodRelease/`.

R8 shrinking is on (`android/app/proguard-rules.pro`). Bump `version:` in `pubspec.yaml`
for every upload.

### iOS (.ipa for App Store / TestFlight)

1. Open `ios/Runner.xcworkspace`, select the Runner target, and under *Signing &
   Capabilities* choose the academy's Apple team.
2. Build: `flutter build ipa --release --dart-define=FLAVOR=prod`, then upload with
   Xcode Organizer or Transporter.

## Tests

- `test/core`: the error parser (including Frappe's double-encoded `_server_messages`),
  every model against full, empty and wrong-typed payloads, version comparison,
  style→colour mapping, IST handling and formatters.
- `test/widgets`: the Reached Home card in each state (pending, overdue, not_yet,
  confirmed, not_applicable, missed, busy).
- `test/goldens`: Home with one and two children, light and dark, at 360 px wide.
  Regenerate with `flutter test --update-goldens test/goldens`. Goldens depend on the
  font renderer, so regenerate them on the CI machine's OS.
- `test/flows`: login → Home → Reached Home → Fees → download receipt; wrong password;
  forced password change; signing out on a 401. All run against a fake Dio adapter.
- `integration_test/app_test.dart` runs the same happy path on a device:
  `flutter test integration_test --flavor dev`.

## Project layout

```
lib/
  app/        theme, router, app root
  core/       api client + error parsing, storage, cache, notifications, location, widgets
  features/   auth, splash, shell, home, reached_home, home_location, academics,
              attendance, performance, tests, behaviour, discipline, fees, profile, settings,
              staff (class start/end + Reached Home board)
  l10n/       app_en.arb, app_ta.arb (+ generated code)
```

Data loading: each screen reads a cached copy first, then refreshes it from the
server. A failed refresh keeps the last data and shows "Last updated …".

## Privacy and security

- The parent token is stored only in the Keychain/Keystore (`flutter_secure_storage`)
  and sent only in the `X-Parent-Token` header. It is never logged. Network logging
  happens in debug builds only and leaves out headers and bodies.
- Release builds block cleartext HTTP. Android backups are off.
- Location is requested only when it is used (Reached Home or Set home location), after
  an explainer screen. The app never requests background location.
- No analytics, crash-reporting or ad SDKs.
- Signing out clears the token, the cached data, cached photos, downloaded receipts and
  scheduled reminders.

## Needed from the academy before release

- [ ] Production base URL confirmed (default: `https://bbacademy.dreamtechsolution.com`) and a staging URL
- [ ] Firebase project files, for push in phase 2 (`google-services.json`, `GoogleService-Info.plist`)
- [ ] Apple Developer team, and the App Store Connect app record
- [ ] Google Play Console account
- [ ] App icon and splash artwork (the current `assets/images/*` are placeholders), then run
      `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`
- [ ] Privacy policy URL
- [ ] A test parent login for store review and QA
- [ ] Review of the Tamil translations by a native speaker (`lib/l10n/app_ta.arb`)
