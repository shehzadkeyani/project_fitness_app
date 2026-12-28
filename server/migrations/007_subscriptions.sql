-- Stage 5: what a subscription is and until when, and deleted accounts.

alter table app.entitlements
  add column will_renew int,
  add column period text;

-- Only the random id is kept, so that a device that is still signed in cannot
-- start the account again, and the outside services are asked until they agree.
create table app.deleted_accounts (
  user_id uuid primary key,
  deleted_at timestamptz not null,
  finished_at timestamptz
);
alter table app.deleted_accounts enable row level security;
create policy own_rows on app.deleted_accounts to fitness_api
  using (user_id = nullif(current_setting('app.user_id', true), '')::uuid);
grant select on app.deleted_accounts to fitness_api;
