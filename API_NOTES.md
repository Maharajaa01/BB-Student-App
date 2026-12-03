# API notes

These notes come from reading `bb_tution_management/mobile_api/*.py` and calling the
live server. **The backend was not changed.** They record where the real API differs
from the build brief, and how the app handles each difference.

## Transport

- Every call is `/api/method/bb_tution_management.mobile_api.<module>.<fn>`. The payload
  is in `message`. GETs take query parameters; POSTs send a JSON body.
- The token goes only in `X-Parent-Token`. The app never sends `Authorization`, because
  Frappe would read it as its own auth and reject the request.
- `auth.get_app_config` and `auth.login` are public: no token is sent, and a 401 or 403
  from them never triggers the "session expired" sign-out.

## Errors

| What the server does | What the app does |
|---|---|
| Validation errors (417) put the text in `_server_messages`: a JSON string holding a list of JSON strings. The text may contain HTML. | Decodes both layers, strips the HTML, and shows the text. |
| **A wrong password on login returns 401, not 417.** | A 401 from login shows the message on the login screen. It is not treated as an expired session. |
| **A 401 for an expired or revoked token has no `_server_messages`.** The text is only in `exception`, as `frappe.exceptions.AuthenticationError: Please sign in again.` | Falls back to `exception`, drops the class-name prefix, signs the parent out, and shows the text on Login. |
| 403 when a child is no longer linked to the parent | Shows the message and refreshes the children list. |
| 429 on login (rate limit) | Disables Sign in for 60 seconds. |
| **5xx responses include a full Python traceback in `exc`.** This looks like developer mode or debug is on in production. | The app never shows 5xx text, only a generic error. **Recommendation for the server admin:** turn off developer mode and tracebacks on production. |

## Data shapes

- **Datetimes have no timezone and are IST** (for example `2026-12-03 19:52:10.123456`).
  The app parses them as IST instants, so the displayed times stay correct even when the
  phone is set to another timezone. Dates (`YYYY-MM-DD`) are treated as calendar days.
- Booleans arrive as `true`/`false`, `0`/`1` or `"1"`. Numbers sometimes arrive as strings.
  Every field is read through a tolerant reader (`lib/core/utils/json.dart`): a wrong
  type becomes null and never crashes the app.
- Attendance `trend` rows have `month`, `marked` and `attended`, but **no `percentage`**.
  The app works it out as `attended / marked`.
- Behaviour `summary.rating` **may be null** when no days are graded. The app shows "–".
- Discipline `this_month` **may be minimal** (`month`, `mistakes`, `style`) when there are
  no mistakes: there is no `breakdown` or `follow_up`. The app hides those sections.
- Monthly endpoints return `months`: the 12 most recent month keys, newest first. These
  drive the month picker. When the list is missing, the app builds it locally.
- `reached_home.location_mode` defaults to `record` when it is missing. The values are
  `off`, `record` (send the position if it is available, but never block) and `required`
  (a position is needed to confirm).
- `home_location.save` accepts `also_for` as a JSON-encoded string or as a list. The app
  sends a JSON string, which works on every Frappe version.
- `profile.get_photo` returns **404** when there is no photo. The app shows initials,
  which is expected and not an error.
- Fee receipt downloads return a PDF on success, but JSON with a 403 or 404 on error. The
  app checks for the `%PDF` header before saving.
- `dashboard.home_location_set` is missing on older servers. The app then treats it as set,
  so it doesn't nag the parent.

## Deviations from the build brief

| Brief | Built | Why |
|---|---|---|
| freezed + json_serializable models, riverpod_generator | Hand-written immutable models with a tolerant `J` reader. Riverpod without code generation. | Generated `fromJson` casts throw on the type mismatches this API really sends (for example `0`/`1` for booleans, numbers as strings). The brief also requires every field to be nullable and parsed defensively. This also means no build_runner step. |
| iOS 13 minimum | **iOS 15.0** | Flutter 3.50's iOS template and the current Google Maps iOS SDK both require 15.0. |
| Push notifications | Stubbed: `push_token` is sent as null | They need the Firebase project files from the academy (phase 2). Reached Home reminders use local notifications and work without Firebase. |
| dev/prod flavors on both platforms | Android flavors done. **iOS schemes not created.** | iOS schemes have to be made in Xcode. Steps are in the README. |
| Hive or shared_preferences | shared_preferences for the cache and settings | The data is small. The token stays in secure storage only. |
