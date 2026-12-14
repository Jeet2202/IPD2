# 7. Flutter app (`oops/`)

Package name `oops`, display name **Ally**. One codebase for customers and
workers; the role chosen on the first screen ("I'm a Customer / I'm a Worker")
decides the flow.

## Layout (`oops/lib/`)

| Folder | Contents |
|--------|----------|
| `main.dart` | Entry; loads env config, routes. |
| `app/routes/` | `app_router.dart` / `app_routes.dart` — named routes. |
| `app/theme/` | `AppColors`, theme. Prefer `AppColors.*` over raw colours. |
| `config/` | `environment.dart` (API base URL), `demo_mode.dart` (sample-data switch). |
| `customer/` | Customer features: `home`, `categories`, `normal_booking`, `inspection_booking`, `bookings`, `quotations`, `payment`, `reviews`, `profile`, `support`, `onboarding`, `authentication`, `wallet`, `refer_earn`, ... |
| `worker/` | Worker features: `dashboard`, `marketplace`, `applications`, `jobs`, `work`, `quotations`, `earnings`, `verification`, `profile`, `onboarding`, ... |
| `services/` | API clients (`api_service.dart` base, `booking_service`, `quotation_service`, `marketplace_service`, `auth_service`, `socket_service`, `push_notification_service`, `razorpay_service`, ...). |
| `models/` | Data models (`service_model.dart`, ...). |
| `widgets/` | Shared widgets (`category_grid.dart`, `network_image_x`, ...). |
| `shared/utils/` | Helpers (e.g. `price_text.dart`). |
| `l10n/app_translations.dart` | English / Hindi / Marathi strings. Use `'key'.tr(context)`. |

Key packages: `http`, `flutter_dotenv`, `shared_preferences`, `socket_io_client`,
`firebase_messaging`, `razorpay_flutter`, `geolocator`, `flutter_map` /
`mapbox_maps_flutter`, `lucide_icons_flutter` (icons), `flutter_tts`.

## Backend URL

See [02-local-setup.md](02-local-setup.md): `--dart-define=API_BASE_URL` beats
`oops/.env.*`. Emulator default is `http://10.0.2.2:8000/api/v1`.

## DEMO_DATA switch — read this before trusting what you see

`lib/config/demo_mode.dart`: `DemoMode.enabled` is **true by default**.

When on, screens with no real backend data show clearly *sample* figures:
service ratings and review counts (★4.3–4.9 on service cards come from a hash
of the service name, **not from real reviews**), worker wallet, payouts and
earnings when there are no finished jobs.

When off (`--dart-define=DEMO_DATA=false`) those places show an honest empty /
"coming soon" state and never invent numbers.

Use `DEMO_DATA=false` for anything that is not a presentation, and when
verifying that real data flows through.

## UI conventions (from the UI waves)

- Calm, flat design: Lucide line icons, neutral slate for category icons,
  white bordered cards with soft shadow, compact buttons/text.
- Avoid `Row`s that can overflow on 320–360 dp wide screens or with Hindi /
  Marathi labels and large text. Use `Flexible`/`Expanded`, or
  `FittedBox(fit: BoxFit.scaleDown)` for button groups (see
  `customer/onboarding/onboarding_widgets.dart`). The debug overflow stripe
  ("RIGHT OVERFLOWED BY N PIXELS") is a bug to fix.
- Service cards (`customer/home/home_screen.dart::_buildServiceCard`): equal
  heights per row (`IntrinsicHeight`), title up to 3 lines, a trailing
  `(...)` in a service name is shown as a small note, `PriceText.clean`
  prints "Price on request" for ₹0 and collapses `₹100 – ₹100` to `₹100`.
- Strings must exist in en/hi/mr in `app_translations.dart`.

## Running / building

```bash
flutter pub get
flutter run -d <device>                     # debug, demo data ON
flutter analyze lib test                    # existing warnings in app_router.dart are known
flutter test                                # widget tests under oops/test/
flutter build apk --debug --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api/v1
```

Hot reload from a background `flutter run` process: send `SIGUSR1` to the
`flutter_tools ... run` process (`kill -USR1 <pid>`); hot restart is `SIGUSR2`.

## Tests

`oops/test/` has widget tests such as `category_grid_test.dart`,
`onboarding_nav_test.dart` (no overflow at 280/320/360 dp), `price_text_test.dart`.
Add an overflow test for any new row-heavy widget.

## Known platform notes

- Android: JDK 17–21 for Gradle; release APK cannot reach `http://` backends.
- iOS/macOS: first build adds Swift Package Manager integration and Podfiles —
  generated, do not commit.
- Firebase/FCM is wired in code but needs real credentials to deliver push.
