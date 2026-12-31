# The app

One Flutter app for iPhone, Android, Windows, Mac and the browser.

## Run it on your computer

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer and Docker.

```sh
docker compose up --build                 # from the repository root: database, sign-in and API
cd app
flutter run --dart-define-from-file=config/dev.json
```

To search foods, load the food data once: `docker compose run --rm -w /content migrate /app/bin/import_foods`
(a 463 MB download, see `server/README.md`).

Sign in with any email address. The code arrives at http://localhost:8025, not in a real inbox.
On an Android phone or emulator, first run `adb reverse tcp:8080 tcp:8080` and
`adb reverse tcp:9999 tcp:9999`.

For a real server, copy `config/dev.json`, change the three values and pass the new file instead.
`AUTH_KEY` is the Supabase publishable key, never the secret key.

## Run it in a browser

```sh
cd app
flutter build web --base-href /app/ --no-web-resources-cdn --dart-define-from-file=config/dev.json
```

Then open http://localhost:8080/app/. The server hands out what was built, so build again after a change and load
the page again. `flutter run -d chrome` does not work, because the page and the API must share one address.

## How it fits together

| Folder | What it does |
|---|---|
| `lib/data` | The encrypted database on the device. `LocalStore` is the only way records change |
| `lib/sync` | Sends and receives changes in the background |
| `lib/auth` | Sign-in with an emailed code, and keys kept in the system keychain |
| `lib/logic` | Goal progress, reminders and estimates, with no screen code |
| `lib/ui` | The screens |
| `lib/browser` | What only the browser version needs |
| `web` | The page around it, and files it loads |

Shared rules (record fields, limits, units, who wins a conflict) are in `packages/fitness_core`, so
the app and the server cannot disagree.

## The browser version

The same app with the same account. What is different (`lib/browser`, `lib/data/device_storage_web.dart`):

- The database is in the browser's storage and is **not encrypted**, because a browser has no keychain for the key.
  The sign-in page and the consent say so. Signing out deletes it.
- After the first visit it opens without a connection. `web/service_worker.js` keeps the app's own files, always
  asks the server first, and never keeps data about people.
- One tab works at a time. A second one takes over, because two would use up each other's sign-in.
- Reminders show only while the page is open. Uploaded videos play from the server and need a connection.
- It needs https, or `localhost`. Otherwise browsers refuse secure storage and the camera.
- The page may only talk to our server, the sign-in service and `fonts.gstatic.com`, which has the letters that
  Roboto lacks, such as Arabic ones. The rules are in `server/lib/src/web_app.dart`.

Some files in `web` belong to a version of a package. `test/web_files_test.dart` fails when that package was
updated, and says where the new file is.

## Dates and countries

Everything logged keeps the date it had where the person was (`eaten_on`, `measured_on`), next to the
moment in UTC (`logged_at`, `measured_at`). A later journey never moves it to another day.

People choose a country, never a time zone. The profile keeps both, so all their devices agree on what day it
is. A country with several clocks, such as the United States, is settled by the device's own clock, or by the
closest city if the device is set to somewhere else (`lib/logic/place.dart`). Always ask `LocalStore.now()` for
the time, not `DateTime.now()`, and use `onClockOf` to make a time of day.

The list of countries is made by `dart run tool/countries.dart`. After an update of the `timezone` package,
which brings changed clock rules, make it again.

## Exercises and plans

The exercises, their instructions and the rules that build a week are in
`packages/fitness_core/lib/src/training`. The server builds each week, and the app keeps it with
everything needed to train without a connection. Weights are suggested on the device from logged sets.

Someone who trains in a gym can choose a program, Double Body Part or Push, Pull, Legs (`gym_program.dart`
and `_programs` in `planner.dart`). It gets at least 3 strength days when there is room, and a week with
fewer goes on where the last one ended. Without a choice, the number of strength days decides the split.

An exercise `id` never changes, because plans and logs refer to it. To add a picture, put three
drawings in `assets/exercises` as `<name>-1.webp` to `-3.webp`, white on transparent, and set
`picture`. The pictures have their own license, see `assets/exercises/CREDITS.md`.

Changes published in the content manager arrive after a sync (`lib/sync/content_sync.dart`), and so do
the videos for this week's sessions. Until then the app uses what is built in.

A video from YouTube or TikTok opens in a web view (`lib/ui/watch_video.dart`) on the server's `/watch/` page,
because YouTube only plays for a page with an address. Nothing loads from them before a tap. On Windows it uses
WebView2, which is part of Windows 11. The first Windows build downloads the WebView2 kit from nuget.org.

Injuries, doctor's limits and pregnancy are kept in the device database only. They are sent with a
request for a plan, and the server does not store them.

## Food and meals

Daily needs, recipes, the meal planner and the grocery list are in `packages/fitness_core/lib/src/food`.
The server searches the USDA food data and plans each week of meals. A log keeps its own copy of the
nutrients, so it never changes when the food data does. A nutrient that is missing from the data is
shown as not known, never as zero.

The everyday foods under "Common foods" are part of the app, in `common_foods.dart`, each with its ways of
cooking and simple portions. They work without a connection and before the server has its food data.

Allergies and foods to leave out are kept like the health answers above: on the device only, and sent
with a request for a plan.

## Own plans and predictions

People can keep up to 3 plans of their own, built from the exercises and foods in the app or from other
activities. The plan they follow replaces the suggested workouts, the suggested meals or both, and its
sessions are worked out on the device from the weekdays (`lib/logic/custom_plans.dart`).

The predictor is in `packages/fitness_core/lib/src/predict` and runs on the device. It follows the model
of Hall and others (The Lancet, 2011) day by day, for 2 weeks to 5 years. Muscle gain, belly, waist and
the correction from weigh-ins every 2 weeks are our own additions. `test/prediction/reference.py` there is
a separate version in Python. After a change to the model, change both, raise `predictionEngineVersion`
and write the test cases again with `python3 test/prediction/reference.py`.

Building and predicting need a trial or subscription. Following and reading what was made before do not.

## Subscriptions

iPhones and Android phones buy in their store through RevenueCat (`lib/billing/phone_shop.dart`). Computers open
a payment page in the browser (`lib/billing/shop.dart`). In every case the server decides what is open, and
the app only reads the `entitlements` record. The phone builds need `REVENUECAT_APPLE_KEY` and
`REVENUECAT_GOOGLE_KEY`, RevenueCat's public keys. Without them the app says that nothing is sold yet.

With `docker compose up`, a computer opens a practice page where nothing is paid. It can also end the free
month at once, to see what closes, and start a new one.

## Reminders, export and deleting the account

Reminders are set on the device and say nothing about the person. They are worked out again after every
change (`lib/reminders`).
The export is made on the device from everything in its database (`lib/logic/export.dart`).

## Sharing

A finished workout, progress, a week and a plan can be shared as a picture with text. `lib/logic/share.dart`
says what can be in it, and `lib/ui/share.dart` shows exactly that before anything leaves the app. Body
measurements, lifted weights and the name are left out until the person adds them. Everything is made on the
device and handed to the system's share menu, so there are no accounts or keys of social networks. On Windows
and Mac the picture can also be saved, because few social apps are in the share menu there.

## Name and icon

The name people see is `appName` in `lib/config.dart`, and again in the Android manifest, the two
`Info.plist` files, `windows/runner/main.cpp` and `Runner.rc`. Do not change `ProductName` or `CompanyName`
in `Runner.rc`: Windows names the app's data folder after them, so people would lose their data and sign-in.

`assets/brand/icon.svg` is the drawing behind every icon. After a change to it, export the icon files in
`android`, `ios`, `macos` and `windows` again, at the sizes they have now.

## Releases

Android: put `key.properties` in `android/` with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`.
Without it, release builds are signed with the debug key and Google Play refuses them. Never commit the file
or the key. Raise `appBuild` in `lib/config.dart` together with the version in `pubspec.yaml`.

## Changing what is stored

1. Change the table in `packages/fitness_core/lib/src/schema.dart` and `lib/data/database.dart`.
2. Raise `schemaVersion` and add the upgrade. Only add columns or tables.
3. Add a new numbered file in `server/migrations`. Never edit one that has been released.
4. Run `dart run build_runner build` here.

## Tests

`flutter test` needs PostgreSQL. It uses `TEST_DATABASE_URL`, or
`postgres://postgres:postgres@127.0.0.1:5432/postgres` if that is not set, and creates and removes
its own databases. `test/sync_test.dart` runs the real app code against the real server, and
`test/training_test.dart` trains a full week in airplane mode. `test/food_test.dart` compares a known
day of food with totals that were added up by hand. `test/custom_plan_journey_test.dart` builds, predicts
and follows a plan through the screens. `test/subscription_journey_test.dart` pays, cancels, exports and
deletes the same way, with practice payments.
