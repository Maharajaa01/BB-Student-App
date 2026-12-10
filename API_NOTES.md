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
- `reached_home.confirm_with_voice` (multipart POST: `student`, `duration` in seconds,
  optional `latitude`/`longitude`, file field `voice_note`, AAC `.m4a`, up to 2 MB) is the
  way out when the geofence can't vouch for the child: they went to a relative's house,
  the phone isn't at home, location is off, or the home isn't mapped. The app offers it
  from the "Not at home yet", "Location needed" and "Home location not set" prompts. It
  counts as reached home in **every** location mode (including `required`), and is stored
  with `location_check = "Voice note"`, the note attached (private) to the Student Reached
  Home row. The Tuition to Home Report shows a Play link and counts these as flagged.
- `home_location.save` accepts `also_for` as a JSON-encoded string or as a list. The app
  sends a JSON string, which works on every Frappe version.
- `profile.get_photo` returns **404** when there is no photo. The app shows initials,
  which is expected and not an error.
- Fee receipt downloads return a PDF on success, but JSON with a 403 or 404 on error. The
  app checks for the `%PDF` header before saving.
- `dashboard.home_location_set` is missing on older servers. The app then treats it as set,
  so it doesn't nag the parent.
- `dashboard.holidays` (added in `home.upcoming_holidays`) lists the holidays announced
  for the child from today through the next 30 days. Each item has `from_date`, `to_date`,
  `holiday_type`, `reason`, `personal`, `days` and `starts_in` (0 means today). It
  includes Attendance Holidays for the child's school, standard or batch, minus any day a
  Special Class Day cancels, plus the child's own Student Holiday leave. Routine `Sunday`
  entries are skipped. Consecutive days with the same type and reason come as one range.
  Older servers don't send the field, so the app shows no card.

## Deviations from the build brief

| Brief | Built | Why |
|---|---|---|
| freezed + json_serializable models, riverpod_generator | Hand-written immutable models with a tolerant `J` reader. Riverpod without code generation. | Generated `fromJson` casts throw on the type mismatches this API really sends (for example `0`/`1` for booleans, numbers as strings). The brief also requires every field to be nullable and parsed defensively. This also means no build_runner step. |
| iOS 13 minimum | **iOS 15.0** | Flutter 3.50's iOS template and the current Google Maps iOS SDK both require 15.0. |
| Push notifications | Stubbed: `push_token` is sent as null | They need the Firebase project files from the academy (phase 2). Reached Home reminders use local notifications and work without Firebase. |
| dev/prod flavors on both platforms | Android flavors done. **iOS schemes not created.** | iOS schemes have to be made in Xcode. Steps are in the README. |
| Hive or shared_preferences | shared_preferences for the cache and settings | The data is small. The token stays in secure storage only. |

## Online fee payment (Razorpay)

- `fees.get_fees` returns `online_payment`: `{enabled, payable: [labels oldest first], yearly_amount?}`.
  It is `{enabled: false}` until **BB Academy Settings → Enable Online Fee Payment** is on
  **and** Razorpay Settings (Payments app) has an API Key and Secret. Older servers send nothing,
  which the app reads as off. The Pay button is hidden on the web.
- `fees.start_payment(student, months)` POST: `months` must be a prefix of `payable` (months are
  paid in order). The server works out every amount itself, dry-runs Fee Invoice validation, and
  returns the Razorpay checkout options (`key`, `order_id`, `amount` in paise, …).
- `fees.confirm_payment(student, order_id, payment_id?, signature?)` POST: the server fetches the
  payment from Razorpay with the secret, then creates and submits a Fee Invoice
  (payment method `Razorpay`). It is idempotent. `status` is `Invoiced` (with `receipt_no` and
  `download`), `Paid` / `Created` (still settling) or `Needs Attention` (the money was taken but the
  fees changed meanwhile, so the office issues the receipt).
- The app treats a checkout "success" with a lost confirmation as **received**, never as failed,
  so it never asks the parent to pay twice. The server settles lost confirmations through the
  Razorpay webhook (`bb_academy.online_fee_payment.razorpay_webhook`, optional) and an hourly job.
- Every attempt is a **Fee Online Payment** record in the Desk.

## App opens and the away reminder

- `activity.record_open(platform?, app_version?, device_name?)` POST: the app calls it on launch
  and every time it comes back to the foreground. Each call writes a **Parent App Open Log**
  row, except a repeat within 10 minutes on the same session, which writes nothing.
- It returns `{recorded, days_away, last_opened, show_reminder, reminder_days}`. `days_away` is
  calendar days since the last open on that number from any phone. `show_reminder` is true at
  7 or more days, and the app then shows the "You missed caring for …" popup on Home. The popup
  is skipped right after a sign-in.
- Older servers (404) or no network: the app falls back to the last open time it saved on this
  phone (`last_opened_at` in shared_preferences).
- Office side: **Parent App Activity** report (BB Academy). The Parent view has one row per number.
  The Student view has one row per on-roll student, so families who never opened the app show up too.
