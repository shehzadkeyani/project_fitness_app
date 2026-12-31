# The sync server

A small Dart API in front of PostgreSQL. Only it can reach health data.

| Call | What it does |
|---|---|
| `POST /v1/sync/push` | Takes up to 200 changes from a device. Own plans and predictions need a trial or subscription when they were made |
| `GET /v1/sync/pull?since=N` | Returns everything changed after `N`, up to 500 records at a time |
| `POST /v1/plans/weekly` | Builds the training week, or plans its remaining days again. Needs a trial or subscription |
| `POST /v1/plans/meals` | The same for the week's meals |
| `GET /v1/foods/search?q=` | Foods by name, 60 calls a minute for each person |
| `GET /v1/foods/barcode/<code>` | A packaged food |
| `GET /v1/content?known=V` | Published exercises and recipes, unless `V` is already the latest. No sign-in |
| `GET /v1/media/<id>.mp4` | A published video |
| `GET /watch/<site>/<id>` | The official player of a YouTube or TikTok video, for the app |
| `/app/` | The browser version of the app, if it was built. See [app/README.md](../app/README.md) |
| `/manage/` | The content manager, see below |
| `GET /v1/me/entitlement` | Trial and subscription status. The 30 days start at first use |
| `POST /v1/me/entitlement/refresh` | Asks RevenueCat what the person has, and returns the new status |
| `POST /v1/billing/checkout` | The address of the payment page, for computers |
| `GET /v1/billing/manage` | Where a subscription paid by card is changed or cancelled |
| `POST /v1/webhooks/revenuecat` | Only a hint that something changed. The server then asks RevenueCat itself |
| `DELETE /v1/me` | Deletes the account and everything in it |
| `/privacy`, `/health-privacy`, `/terms`, `/support`, `/delete-account` | Pages that the app and the stores link to |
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
| `WEB_APP_DIR` | no | Where `flutter build web` put the browser version, `../app/build/web` by default |
| `HOST` | no | The address to listen on, all of them by default |
| `AUTH_PUBLIC_KEY` | on Supabase | The publishable key, for signing in on the page |
| `AUTH_ADMIN_KEY` | in production | The Supabase secret key. Deletes the sign-in of a deleted account |
| `AUTH_ADMIN_URL` | no | Where to use it, `AUTH_URL` by default |
| `BILLING` | to sell | `revenuecat`, or `practice` for a page where nothing is paid. Practice is for local use only, and refused unless `HOST` is `127.0.0.1` |
| `PUBLIC_URL` | with `practice` | The address of this server, `http://localhost:8080` by default |
| `REVENUECAT_PROJECT`, `REVENUECAT_SECRET_KEY` | with `revenuecat` | The project id and a secret API key (version 2) |
| `REVENUECAT_PURCHASE_LINK` | to sell on computers | `https://pay.rev.cat/<token>` |
| `REVENUECAT_WEBHOOK_SECRET` | with `revenuecat` | The authorization header value set in RevenueCat's webhook |
| `REVENUECAT_TEST_CARDS` | no | `yes` accepts payments with test cards. Never in production |
| `COMPANY_NAME`, `COMPANY_ADDRESS`, `SUPPORT_EMAIL` | in production | Shown on the public pages |
| `LEGAL_PAGES` | in production | `final` removes the draft notice. Set it after a lawyer has approved the texts in `web/pages` |

`bin/migrate.dart` updates the database and must run before a new server version starts.
`bin/purge.dart` should run once a day, with the same settings as the server. It forgets deletions older
than 90 days, asks RevenueCat about subscriptions that should have renewed, and finishes account deletions
that an outside service did not answer. It fails while a deletion is still unfinished, so set an alert.

After restoring a backup, delete the accounts again that were deleted since it was made. The server's log has
a line `account deleted <id>` for each: `dart run bin/purge.dart <id> <id>`.

## Setting up RevenueCat

1. Create a project with an App Store, a Play Store and a Web Billing app. Web Billing needs a Stripe account.
2. In each, add a monthly product for $9.99 and a yearly one for $59.99, **without a trial**. The app
   gives the free month itself, before anyone pays.
3. Make an entitlement with all of them, and an offering with the packages `$rc_monthly` and `$rc_annual`.
4. Make a web purchase link for that offering, and send people to `/paid` on this server afterwards.
5. Make a secret API key (version 2) that can read and write customers and subscriptions.
6. Add a webhook to `/v1/webhooks/revenuecat` with a long random authorization header value.

## The food data

Search and barcodes need the food data from the US Department of Agriculture (public domain). Load it
once, and again when a new release comes out in April and October:

```sh
dart run bin/import_foods.dart              # everything, about 435,000 foods with barcodes
dart run bin/import_foods.dart --basics     # about 8,000 plain foods, no barcodes
docker compose run --rm -w /content migrate /app/bin/import_foods    # the same with Docker
```

The full import downloads 463 MB, deletes the file afterwards and adds about 260 MB to the database.
It took under a minute after the download, and used about 1 GB of memory. While it runs, the earlier
data stays in use, so there must be room for both. A download that stops goes on by itself, and running
the command again goes on from where an earlier run stopped. Without the data the app works and says that
the list is not loaded, but finds only common foods, recipes and foods people add themselves.

The nutrition of the built-in recipes comes from the same data. After changing a recipe in
`packages/fitness_core/lib/src/food/built_in_recipes.dart`, run `dart run dev/recipe_nutrition.dart`.
After changing the common foods in `common_foods.dart` next to it, run `dart run dev/common_food_data.dart`.
Both need the full import.

## The content manager

A private web page at `/manage/` for changing exercises and recipes, and uploading videos. With Docker, open
http://localhost:8080/manage/ and sign in as `owner@example.com`. The code is at http://localhost:8025.

- Nothing reaches people until an owner presses Publish. Any earlier version can be put back.
- A trainer confirms new exercises and changes to level, body areas, pregnancy and gentle.
- A dietitian confirms new recipes and changes to diets, allergens and ingredients.
- Uploaded videos need a source and a license.
- An exercise can also have a video from the web. YouTube and TikTok can be embedded, so they play inside
  the app in their official player. Any other address opens as a link. Neither works offline.
- The server asks YouTube or TikTok whether a video may be embedded, so it needs to reach
  `www.youtube.com` and `www.tiktok.com`. It contacts no other website.
- YouTube does not allow charging people to watch an embedded video. Keep "Watch video" outside the subscription.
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
