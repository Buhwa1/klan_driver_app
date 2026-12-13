# Klan Driver App

An Android app, built with Flutter, that shows Klan Logistics drivers how they are performing against the business's targets. It is designed for low-cost phones and unreliable networks.

## Install

Download `app-release.apk` from the latest GitHub Release and sign in with the driver account supplied separately. The first sign-in needs a connection.

## Features

- **Dashboard:** driver details, overall score, and each area's measures with targets, bands and notices.
- **At a glance:** "On target / Off target" badges (icon, colour and words) and a count of measures off target.
- **Records:** the records behind each area, paged, newest first.
- **Offline:** saved data is shown when the network or server fails.
- **Freshness:** shows when the data is from and when it was last synced.
- **Sessions:** automatic token refresh, sign-out, and return to sign-in when a session ends.

## Technology

| Technology | Purpose |
|---|---|
| Flutter / Dart | Android application |
| Riverpod | State management and dependency injection |
| Dio | HTTP client and interceptors |
| GoRouter | Navigation |
| flutter_secure_storage | Token storage |
| path_provider | Location for saved data |
| connectivity_plus | Offline indicator |

## Structure

```text
lib/
├── app/          # app, router, theme
├── core/         # network, storage, errors, constants, utils
├── features/
│   ├── auth/         # data, domain, presentation
│   └── dashboard/    # data, presentation
└── main.dart
```

## Decisions and why

- **Flutter:** quick to build a reliable Android app in one weekend.
- **Feature folders with data sources and repositories:** API access stays out of the UI and can be tested.
- **JSON files instead of a database:** the data is small and read as whole responses.
- **Targets come from the API:** the app holds no thresholds, and uses each measure's `direction`.
- **One shared token refresh:** refresh tokens rotate, and using one twice ends the session.

## Security

- HTTPS only; tokens are in secure storage and the password is never stored.
- A rejected refresh signs the driver out; a network failure keeps the session.
- Saved data is cleared on sign-out and before a new sign-in.
- Signing keys and passwords are not committed to the repository.

## Offline and network handling

Each successful response is saved, with records stored by area and page. The saved copy is used after timeouts, connection errors, rate limiting (429) and server errors. The offline indicator reflects the network interface, not whether the internet is reachable.

## API

Base URL: `https://cms.klanlogistics.com:8443/test/v1`

| Endpoint | Purpose |
|---|---|
| `POST /auth/login` | Sign in |
| `POST /auth/refresh` | Rotate tokens |
| `POST /auth/logout` | End the session |
| `GET /me` | Driver details |
| `GET /me/performance` | Scores, measures and targets |
| `GET /me/{area}/records` | Paged records |

### How unclear points are handled

- Percentages arrive as fractions, so they are multiplied by 100.
- Times are shown on Kampala time (UTC+3). Dates are anonymised by the API.
- Missing values show as N/A, with the API's `notice` where given.
- If a refresh response is lost on a bad network, the old token is already used up and the driver must sign in again.

## Build and run

Needs Flutter (stable), the Android SDK and Java 17.

```bash
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk --release   # needs android/key.properties
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. To use another server, add `--dart-define=API_BASE_URL=https://host/v1`.

## CI/CD

GitHub Actions analyses and tests pushes to `main` and pull requests. A `v*` tag also builds a signed APK and publishes it as a GitHub Release.

| Secret | Description |
|---|---|
| `KEYSTORE_BASE64` | Base64-encoded signing keystore (key alias `release`) |
| `KEYSTORE_PASSWORD` | Password for the keystore and key |

Tests cover value and time formatting, the target rule, token refresh and the sign-in screen.

## Known limits

- Saved data is in app-private storage but not encrypted.
- Records are available offline only for pages already opened.
- Saved data is used only after a request fails, so a weak network can mean a wait.

## With more time

- Show saved data first, then refresh in the background and on reconnect.
- Retry with backoff, and test against `/me/performance/unstable`.
- Encrypt saved data, pin the certificate and filter records by date.
- Cache and integration tests, crash reporting and local languages.