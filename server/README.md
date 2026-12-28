# The sync server

A small Dart API in front of PostgreSQL. Only it can reach health data.

| Call | What it does |
|---|---|
| `POST /v1/sync/push` | Takes up to 200 changes from a device |
| `GET /v1/sync/pull?since=N` | Returns everything changed after `N`, up to 500 records at a time |
| `POST /v1/plans/weekly` | Builds the training week, or plans its remaining days again. Needs a trial or subscription |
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

`bin/migrate.dart` updates the database and must run before a new server version starts.
`bin/purge.dart` should run once a day. It forgets deletions older than 90 days.

## Setting up Supabase

1. Create a project in the US East (Northern Virginia) region.
2. Under JWT signing keys, use an asymmetric key (ES256). The server refuses shared-secret tokens.
3. Under Auth, turn on email sign-in. In both the "Magic Link" and "Confirm signup" templates, show
   `{{ .Token }}`, because the app asks for the code and does not open links.
4. Set the access token lifetime to one hour, and connect an email service. The built-in one is for testing only.
