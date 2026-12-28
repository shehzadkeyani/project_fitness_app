# The app

One Flutter app for iPhone, Android, Windows and Mac.

## Run it on your computer

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer and Docker.

```sh
docker compose up --build                 # from the repository root: database, sign-in and API
cd app
flutter run --dart-define-from-file=config/dev.json
```

Sign in with any email address. The code arrives at http://localhost:8025, not in a real inbox.
On an Android phone or emulator, first run `adb reverse tcp:8080 tcp:8080` and
`adb reverse tcp:9999 tcp:9999`.

For a real server, copy `config/dev.json`, change the three values and pass the new file instead.
`AUTH_KEY` is the Supabase publishable key, never the secret key.

## How it fits together

| Folder | What it does |
|---|---|
| `lib/data` | The encrypted database on the device. `LocalStore` is the only way records change |
| `lib/sync` | Sends and receives changes in the background |
| `lib/auth` | Sign-in with an emailed code, and keys kept in the system keychain |
| `lib/logic` | Goal progress, reminders and estimates, with no screen code |
| `lib/ui` | The screens |

Shared rules (record fields, limits, units, who wins a conflict) are in `packages/fitness_core`, so
the app and the server cannot disagree.

## Changing what is stored

1. Change the table in `packages/fitness_core/lib/src/schema.dart` and `lib/data/database.dart`.
2. Raise `schemaVersion` and add the upgrade. Only add columns or tables.
3. Add a new numbered file in `server/migrations`. Never edit one that has been released.
4. Run `dart run build_runner build` here.

## Tests

`flutter test` needs PostgreSQL. It uses `TEST_DATABASE_URL`, or
`postgres://postgres:postgres@127.0.0.1:5432/postgres` if that is not set, and creates and removes
its own databases. `test/sync_test.dart` runs the real app code against the real server.
