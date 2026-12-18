# CiSy – Cycle Sync

CiSy is a period-tracking mobile app in the style of Clue. Users sign up with email and password, log their period days in a scrollable calendar and see where they are in their cycle on a dashboard.

The project has two repositories:

| Repository | Content |
|---|---|
| `cisy-mobile` | Flutter app (this repository) |
| `cisy-api` | FastAPI backend with PostgreSQL, run with Docker |

Authentication is handled by [Clerk](https://clerk.com). Passwords and emails are stored only in Clerk. The backend stores the profile (name, birth date, country) and the period days, keyed by the Clerk user id.

---

## Contents

1. [Target platforms](#target-platforms)
2. [Required tools and versions](#required-tools-and-versions)
3. [Clerk setup](#clerk-setup)
4. [Running the backend](#running-the-backend)
5. [Running the mobile app](#running-the-mobile-app)
6. [Environment variables](#environment-variables)
7. [Testing the app](#testing-the-app)
8. [API overview](#api-overview)
9. [Project structure](#project-structure)
10. [Known limitations](#known-limitations)
11. [Troubleshooting](#troubleshooting)

---

## Target platforms

| Platform | Status |
|---|---|
| Android (emulator) | Main development and test platform |
| iOS (simulator) | Builds and runs |

The app was tested on:

- Android emulator: Pixel, `sdk gphone16k arm64`
- iOS simulator: iPhone 18 Pro, iOS 27.3

---

## Required tools and versions

### Mobile app

| Tool | Version | Notes |
|---|---|---|
| Flutter | 3.50.1 (stable) | `flutter --version` |
| Dart | 3.14 | Comes with Flutter |
| Android Studio | Recent version | Android SDK and an Android emulator |
| Xcode | 27.3 | Only for iOS. Includes the iOS simulator |
| CocoaPods | Recent version | Only for iOS. `brew install cocoapods` |

Dart package versions are locked in `pubspec.lock`. `clerk_flutter` and `clerk_auth` are pinned to exact versions in `pubspec.yaml` because the Clerk Flutter SDK is still in beta.

### Backend

| Tool | Version | Notes |
|---|---|---|
| Docker | Recent version with Docker Compose v2 | `docker compose version` |
| Python | 3.14 | Only needed for editor support. The backend runs inside Docker |

The Docker setup uses:

- `python:3.14-slim` for the API
- `postgres:17-alpine` for the database

Python package versions are pinned in `requirements.txt` of `cisy-api`.

---

## Clerk setup

 Create a user directly in the app with Sign up (see [Testing the app](#testing-the-app)).

The app and the backend only need three public values of this Clerk application:

| Value | Used in | Variable |
|---|---|---|
| Publishable key | Mobile app, `env.json` | `CLERK_PUBLISHABLE_KEY` |
| Frontend API URL | Backend, `.env` | `CLERK_ISSUER` |
| JWKS URL | Backend, `.env` | `CLERK_JWKS_URL` |

These values are not secret. They are already filled in `env.example.json` (mobile) and `.env.example` (backend), so copying the example files is enough.

The Clerk secret key is not used by either project.

---

## Running the backend

The backend has to run before the app is used, otherwise the calendar and profile can't be loaded.

### 1. Clone

```bash
git clone https://github.com/CiSy-Cycle-Sync/cisy-api.git
cd cisy-api
```

### 2. Create `.env`

Copy the example file and fill in the values:

```bash
cp .env.example .env
```

Example `.env` (no real secrets):

```env
POSTGRES_USER=cisy
POSTGRES_PASSWORD=change-me
POSTGRES_DB=cisy
POSTGRES_HOST=localhost
POSTGRES_PORT=5432

CLERK_ISSUER=https://example-123.clerk.accounts.dev
CLERK_JWKS_URL=https://example-123.clerk.accounts.dev/.well-known/jwks.json
```

`POSTGRES_HOST` is overridden to `db` inside Docker by `docker-compose.yml`, so `localhost` is fine here.

### 3. Start

```bash
docker compose up -d --build
docker compose ps
```

Both containers should be running:

```
cisy-api-api-1   ...   Up
cisy-api-db-1    ...   Up (healthy)
```

On every start the API container first runs the database migrations (`alembic upgrade head`) and then starts the server with `--reload`.

### 4. Check

- Health check: <http://localhost:8000/api/v1/health>
- API docs (Swagger): <http://localhost:8000/docs>
---

## Running the mobile app

### 1. Clone and install packages

```bash
git clone https://github.com/CiSy-Cycle-Sync/cisy-mobile.git
cd cisy-mobile
flutter pub get
```

### 2. Create `env.json`

`env.json` is in `.gitignore`. Copy the example file:

```bash
cp env.example.json env.json
```

Example `env.json`:

```json
{
  "CLERK_PUBLISHABLE_KEY": "pk_test_xxx"
}
```

### 3. Run on the Android emulator

Start an emulator from Android Studio (Device Manager), then:

```bash
flutter devices
flutter run --dart-define-from-file=env.json -d <emulator id>
```

The app reaches the backend at `http://10.0.2.2:8000`, which is the host machine as seen from the Android emulator.

### 4. Run on the iOS simulator

List and boot a simulator:

```bash
xcrun simctl list devices available
xcrun simctl boot <device id>
flutter run --dart-define-from-file=env.json -d <device id>
```

The app reaches the backend at `http://localhost:8000`. `ios/Runner/Info.plist` allows local http (`NSAllowsLocalNetworking`).

### Mobile app (`env.json`, passed with `--dart-define-from-file`)

| Variable | Required | Description | Where to get it |
|---|---|---|---|
| `CLERK_PUBLISHABLE_KEY` | Yes | Identifies the Clerk application | Clerk dashboard → Configure → Developer → Publishable key |
| `API_BASE_URL` | No | Backend URL. Default: `http://10.0.2.2:8000` on Android, `http://localhost:8000` on iOS | The machine running the backend |

### Backend (`.env` in `cisy-api`)

| Variable | Required | Description | Where to get it |
|---|---|---|---|
| `POSTGRES_USER` | Yes | Database user, created on first start | Choose any value |
| `POSTGRES_PASSWORD` | Yes | Database password | Choose any value |
| `POSTGRES_DB` | Yes | Database name | Choose any value |
| `POSTGRES_HOST` | No | Database host. Default `localhost`, set to `db` inside Docker | – |
| `POSTGRES_PORT` | No | Database port. Default `5432` | – |
| `CLERK_ISSUER` | Yes | Expected `iss` claim of the Clerk tokens. No trailing slash | Clerk dashboard → Configure → Developer → Frontend API URL |
| `CLERK_JWKS_URL` | Yes | Public keys used to verify the Clerk tokens | Clerk dashboard → Configure → Developer → JWKS URL |

If the database values are changed after the first start, delete the volume with `docker compose down -v`, because PostgreSQL creates the user only once.

---

## Testing the app

### Test accounts

Clerk development instances accept test emails that contain `+clerk_test`. No real email is sent and the verification code is always **424242**.

Example: `jane+clerk_test@example.com`

Passwords must have at least 8 characters. Clerk also rejects passwords that appear in known data breaches (for example `12345678...`), so use something like `Cisy-test-2026!`.

### Suggested walkthrough

1. Start the backend, then the app.
2. Go through the onboarding pages and choose **Sign up**.
3. Enter name, birth date, country, a `+clerk_test` email and a password, then enter `424242`.
4. The calendar opens. Tap **Edit**, mark some period days and save.
5. Open the dashboard from the calendar to see the cycle ring and average cycle length (needs at least two logged periods).
6. Open **Profile**: name, birth date, country and email are shown. Edit and save, then restart the app to see that the changes were stored.
7. **Change password** from the profile, then log out and log in with the new password.
8. Sign up a second user and check that the first user's data is not visible.

### Backend tests with Postman

`cisy-api` contains a Postman collection (`CiSy API.postman_collection.json`). All endpoints except the health check need `Authorization: Bearer <Clerk session token>`. Clerk session tokens are only valid for about 60 seconds, so testing through the app is easier.

---

## API overview

Base URL: `http://localhost:8000/api/v1`

| Method | Path | Description | Responses |
|---|---|---|---|
| GET | `/health` | Health check | 200 |
| GET | `/users/me` | Profile of the signed-in user | 200, 401, 404 |
| POST | `/users/me` | Create the profile after sign up | 201, 401, 409, 422 |
| PUT | `/users/me` | Update name, birth date and country | 200, 401, 404, 422 |
| GET | `/period-days?from=&to=` | Logged period days, optional date range | 200, 400, 401 |
| PUT | `/period-days/{day}` | Add a period day (`YYYY-MM-DD`) | 204, 401 |
| DELETE | `/period-days/{day}` | Remove a period day | 204, 401 |
| GET | `/cycle-stats?today=` | Cycle statistics for the dashboard | 200, 401 |

The user id is never sent in the body or URL. It is always taken from the verified Clerk token.

Example body for `POST /users/me`:

```json
{
  "fullname": "Jane Doe",
  "birthdate": "2000-05-14",
  "country": "DE"
}
```

---

## Project structure

### Mobile (`cisy-mobile`)

The app follows Flutter's recommended app architecture (MVVM): views listen to `ChangeNotifier` view models, view models use repositories, repositories use services.

```
lib/
├── main.dart                  # Clerk, repositories and view models are created here
├── app.dart                   # MaterialApp.router, theme
├── routing/                   # go_router routes and login redirect
├── data/
│   ├── models/                # UserProfile, ...
│   ├── repositories/          # AuthRepository (Clerk), ProfileRepository, PeriodRepository
│   └── services/api_client.dart  # HTTP client, adds the Bearer token
└── ui/
    ├── auth/                  # Login, sign up, email code step
    ├── onboarding/            # Welcome and cycle phase pages
    ├── calendar/              # Scrollable calendar, period logging
    ├── dashboard/             # Cycle ring, average cycle length
    ├── profile/               # Profile, change password
    └── core/                  # Theme, colors, shared widgets
```

## Known limitations

- **Device Trust is turned off in Clerk.** With Device Trust on, Clerk asks for an extra email code when someone signs in from a new device. The app does not have a screen for this second step yet, so sign-in would fail. It has to be turned back on, together with that screen, before a real release.
- **Profile can be missing after sign up.** The profile is created with `POST /users/me` right after the email code is verified. If this request fails (for example when the backend is not running), the account exists in Clerk but has no profile, and the profile tab shows "Profile could not be loaded". A "complete your profile" screen is planned. For testing, make sure the backend runs before signing up.
- **No "Forgot password".** The link on the login screen is not connected yet. Passwords can only be changed while signed in.
- **Email and password sign-in only.** Google and Apple sign-in are not implemented.
- **Email can't be changed** in the app, because it is the account identity in Clerk.
- **No foreign key between `period_days` and `users`.** Old test data used made-up user ids. Linking the tables is planned in a separate migration.
- **Simplified cycle model.** Phases on the dashboard are based on a 28-day cycle. Predictions are not personalised yet.
- **Onboarding layout.** On some screen sizes the text on the luteal phase page overlaps the "Let's Sync!" button.
- **Local development only.** The backend is not deployed. It runs over plain http on the local machine.
- **iOS on a physical device is not configured.** The bundle id is still the Flutter default and no signing team is set.
- **macOS desktop is not supported.** A macOS build fails because the passkeys plugin used by Clerk needs macOS 13.5 or newer. Choose an Android or iOS device when `flutter run` asks.
- **Clerk Flutter SDK is in beta.** Breaking changes are possible, which is why its version is pinned.
- **Short-lived tokens.** Clerk session tokens expire after about 60 seconds. The app fetches a fresh token for every request, but manual API testing with Postman needs a fresh token each time.

---

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| "Email or password is incorrect" although the password is right | Device Trust is still on in Clerk, or the password is in a known data breach. See [Clerk setup](#clerk-setup) and [Testing the app](#testing-the-app). |
| Sign-in stays stuck after changing Clerk settings | An unfinished sign-in attempt is cached on the device. Clear the app storage (Android: App info → Storage → Clear storage) or reinstall the app. |
| "Your period days couldn't be loaded" / "Profile could not be loaded" | The backend is not running or not reachable. Check `docker compose ps` and `docker compose logs api`. |
| Backend log shows `401` | `CLERK_ISSUER` or `CLERK_JWKS_URL` is wrong. The issuer must match the Frontend API URL exactly, without a trailing slash. Recreate the container after changing `.env`. |
| Backend log shows `404` for `/users/me` | The user has no profile (see [Known limitations](#known-limitations)). Sign up with a new test email. |
| `connect ECONNREFUSED 127.0.0.1:8000` | The API container failed to start. Check `docker compose logs api --tail 50`. |
| `flutter run` only offers macOS or Chrome | No emulator or simulator is running. Start one first (see [Running the mobile app](#running-the-mobile-app)). |
| `pod: command not found` | Install CocoaPods: `brew install cocoapods` |
