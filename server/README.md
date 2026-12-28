# The sync server

A small Dart API in front of PostgreSQL. Only it can reach health data.

| Call | What it does |
|---|---|
| `POST /v1/sync/push` | Takes up to 200 changes from a device |
| `GET /v1/sync/pull?since=N` | Returns everything changed after `N`, up to 500 records at a time |
| `POST /v1/plans/weekly` | Builds the training week, or plans its remaining days again. Needs a trial or subscription |
| `GET /v1/content?known=V` | Published exercises, unless `V` is already the latest. No sign-in |
| `GET /v1/media/<id>.mp4` | A published video |
| `/manage/` | The content manager, see below |
| `GET /v1/me/entitlement` | Trial and subscription status. The 30 days start at first use |
| `GET /v1/config` | Oldest supported app build |
| `GET /healthz` | Whether the server is running |

## Settings

| Name | Needed | Meaning |
|---|---|---|
| `DATABASE_URL` | yes | `postgres://user:password@host:5432/database` |
| `AUTH_URL` | yes | `https://<project>.supabase.co/auth/v1` |
| `AUTH_JWKS_URL` | no | Where to fetch the sign-in public keys, if not under `AUTH_URL` |
| `MINIMUM_APP_BUILD` | no | Older apps are asked to update |
| `DATABASE_POOL`, `DATABASE_SSL`, `PORT` | no | 8 connections, SSL on, port 8080 |

| `CONTENT_OWNER` | for the content manager | The email address that is always its owner |
| `CONTENT_DIR` | no | Where videos are kept, `content-files` by default. On Cloud Run, mount a storage bucket here |
| `CONTENT_SECOND_STEP` | no | `off` skips the authenticator app. Only for local use, and refused unless `HOST` is `127.0.0.1` |
| `HOST` | no | The address to listen on, all of them by default |
| `AUTH_PUBLIC_KEY` | on Supabase | The publishable key, for signing in on the page |

`bin/migrate.dart` updates the database and must run before a new server version starts.
`bin/purge.dart` should run once a day. It forgets deletions older than 90 days.

## The content manager

A private web page at `/manage/` for changing exercises and uploading videos. With Docker, open
http://localhost:8080/manage/ and sign in as `owner@example.com`. The code is at http://localhost:8025.

- Nothing reaches people until an owner presses Publish. Any earlier version can be put back.
- A trainer confirms new exercises and changes to level, body areas, pregnancy and gentle.
- Videos need a source and a license.
- Uploads are converted with [ffmpeg](https://ffmpeg.org). Without it, only MP4 (H.264) files work,
  and they are used as they are.
- Its database role (`fitness_content`) cannot read the tables with people's data.

## Setting up Supabase

1. Create a project in the US East (Northern Virginia) region.
2. Under JWT signing keys, use an asymmetric key (ES256). The server refuses shared-secret tokens.
3. Under Auth, turn on email sign-in. In both the "Magic Link" and "Confirm signup" templates, show
   `{{ .Token }}`, because the app asks for the code and does not open links.
4. Keep "Confirm email" on. The content manager trusts the address in the token. Turn on
   authenticator apps (TOTP) under multi-factor sign-in.
5. Set the access token lifetime to one hour, and connect an email service. The built-in one is for testing only.
