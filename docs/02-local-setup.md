# 2. Local setup

Never commit `.env` files or secrets. `backend/.env` is git-ignored; copy
`backend/.env.example` to create it and ask the project owner for the shared
dev values (MongoDB URI, JWT secret). **Do not paste secrets into docs, issues,
PRs or chat.**

## Backend

Requires **Python 3.11** exactly (`pyproject.toml` pins `==3.11.*`).

```bash
cd backend
python3.11 -m venv venv            # or: uv venv --python 3.11 venv
source venv/bin/activate
pip install -r requirements.txt
pip install pytest-asyncio          # needed by the tests; not in requirements.txt
cp .env.example .env                # then fill in the values (see table)
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Check: `curl localhost:8000/health` → 200. API docs: `http://localhost:8000/docs`.

`--host 0.0.0.0` matters: a phone on the same WiFi reaches the backend through
your computer's LAN IP only if it listens on all interfaces.

### Backend environment variables (`backend/.env`)

Names only — values come from the owner.

| Variable | Purpose |
|----------|---------|
| `ENVIRONMENT` | `development` / `staging` / `production`. Controls docs UI and some validation. |
| `MONGODB_URI`, `MONGODB_DATABASE` | Database connection. **Dev points at shared Atlas.** |
| `JWT_SECRET_KEY` (required), `JWT_ALGORITHM`, `JWT_ISSUER`, `JWT_AUDIENCE`, `JWT_ACCESS_TOKEN_EXPIRE_MINUTES`, `JWT_REFRESH_TOKEN_EXPIRE_DAYS` | Token signing. The app will not start without a valid secret. |
| `ALLOWED_ORIGINS`, `TRUSTED_HOSTS` | CORS / host header allow-lists. |
| `EMAIL_PROVIDER` (`brevo`), `BREVO_API_KEY`, `SENDER_EMAIL`, `SENDER_NAME` | **Required for OTP emails** (Brevo REST API over HTTPS). `SENDER_EMAIL` must be a verified sender in Brevo. |
| `OTP_LENGTH`, `OTP_EXPIRY_MINUTES`, `OTP_MAX_ATTEMPTS`, `OTP_MAX_RESEND`, `OTP_RESEND_COOLDOWN_SECONDS` | OTP tuning (defaults 6 / 5 / 5 / 3 / 60). |
| `FIREBASE_CREDENTIALS_PATH` | FCM push. Unset in dev → push disabled, in-app list still works. |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, `RAZORPAY_WEBHOOK_SECRET` | Payments. |
| `RATE_LIMIT_ENABLED` | Global rate limit; off by default (needs Redis). |

Environment variables override `.env`. This is how you point a *second*
backend instance with different email settings for testing without editing
`.env` (see [09-testing.md](09-testing.md)).

## Flutter app (`oops/`)

```bash
cd oops
flutter pub get
flutter devices
flutter run -d <device-id>
```

**Android builds need JDK 17–21.** Gradle 8.14 fails on Java 27
(`Java/Gradle incompatibility`). Fix once:
`flutter config --jdk-dir=<path to a JDK 21>`.

### Telling the app where the backend is

`lib/config/environment.dart` reads `API_BASE_URL` from, in priority order:

1. `--dart-define=API_BASE_URL=...` (wins)
2. the active env file `oops/.env.development` / `.env.staging` / `.env.production`

All three env files currently point at `http://10.0.2.2:8000/api/v1`, which is
**the Android emulator's alias for the host machine's `localhost`**. Per target:

| Where the app runs | `API_BASE_URL` |
|--------------------|----------------|
| Android emulator | `http://10.0.2.2:8000/api/v1` (default, nothing to do) |
| Real phone on same WiFi | `http://<your-computer-LAN-IP>:8000/api/v1` via `--dart-define` |
| iOS simulator / macOS / web | `http://localhost:8000/api/v1` via `--dart-define` |

The app rejects `localhost`/`127.0.0.1` on Android with a clear error.

### Building an APK for a real phone

```bash
flutter build apk --debug \
  --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api/v1
# output: oops/build/app/outputs/flutter-apk/app-debug.apk
```

Use a **debug** APK for plain-HTTP dev backends: cleartext HTTP is only allowed
by `android/app/src/debug/AndroidManifest.xml`. A *release* APK cannot call
`http://` — it needs an HTTPS backend (or an explicit network-security config).
The phone and computer must be on the same network and the backend must be
running; the LAN IP changes when you change networks (rebuild the APK then).
The release build is signed with the debug key (see `android/app/build.gradle.kts`).

Pass `--dart-define=DEMO_DATA=false` for a build that shows no sample data
([07-flutter-app.md](07-flutter-app.md)).

## Admin panel (`admin/`)

```bash
cd admin
npm install
npm run dev        # http://localhost:5173
```

API base: `VITE_API_URL` (default `http://localhost:8000/api/v1`). The panel
needs a **real admin account** — there is no dev bypass any more
([08-admin-panel.md](08-admin-panel.md)).

## AI service (`ai-service/`)

Python 3.12+, `pip install -r requirements.txt`, copy `.env.example` to `.env`,
`uvicorn app.main:app --reload` (choose a port that does not clash with the
backend on 8000 and set `VITE_AI_SERVICE_URL` / the app's AI config
accordingly).

## Generated files you should not commit

Running Flutter on iOS/macOS rewrites `oops/ios/**` and `oops/macos/**`
(`Podfile`, `*.xcconfig`, `project.pbxproj`, `swiftpm/` folders). Those diffs are
tooling noise: leave them out of commits.
