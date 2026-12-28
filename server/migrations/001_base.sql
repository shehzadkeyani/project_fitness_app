-- Stage 1: accounts, profile, goals, measurements, consents and sync.
--
-- Everything lives in its own schema, which Supabase does not expose through
-- its public Data API. Only our API can reach it.
create schema app;

-- The API switches to this role for every request. It does not own the tables,
-- so row-level security always applies to it.
do $$
begin
  if not exists (select from pg_roles where rolname = 'fitness_api') then
    create role fitness_api nologin;
  end if;
end $$;
grant fitness_api to current_user;

-- One row per person. Locking it hands out `rev` numbers one request at a time.
create table app.user_state (
  user_id uuid primary key,
  rev bigint not null default 0,
  -- Deletions up to this rev have been forgotten.
  purged_rev bigint not null default 0,
  created_at timestamptz not null default now()
);

-- Edits already handled, so a repeated send has no effect.
create table app.applied_changes (
  user_id uuid not null references app.user_state on delete cascade,
  change_id uuid not null,
  applied_at timestamptz not null,
  primary key (user_id, change_id)
);
create index on app.applied_changes (applied_at);

-- Synced tables. A deleted record keeps only its id, times and rev, so fields
-- are required only while the record is live.
create table app.profiles (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  name text,
  birth_year int,
  birth_month int,
  sex text,
  height_cm double precision,
  units text,
  daily_activity text,
  current_workout_days int,
  styles text[],
  plan_days int,
  session_minutes int,
  level text,
  equipment text[],
  diet_type text,
  meals_per_day int,
  primary key (user_id, id),
  check (id = user_id),
  check (deleted_at is not null or num_nulls(name, birth_year, birth_month, sex, height_cm, units) = 0)
);

create table app.goals (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  type text,
  target_kind text,
  target_value double precision,
  start_value double precision,
  target_date date,
  activated_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(type, activated_at) = 0)
);

create table app.measurements (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  kind text,
  label text,
  value double precision,
  measured_on date,
  measured_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(kind, value, measured_on, measured_at) = 0)
);

create table app.consents (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  purpose text,
  wording_version text,
  agreed_at timestamptz,
  withdrawn_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(purpose, wording_version, agreed_at) = 0)
);

create table app.entitlements (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  trial_ends_at timestamptz,
  status text,
  renews_at timestamptz,
  source text,
  primary key (user_id, id),
  check (id = user_id),
  check (deleted_at is not null or num_nulls(trial_ends_at, status) = 0)
);

grant usage on schema app to fitness_api;

-- Each query sees one person's rows: the one named by `app.user_id`, which the
-- API sets from the sign-in token. When it is not set, nothing is visible.
do $$
declare t text;
begin
  foreach t in array array['user_state', 'applied_changes', 'profiles', 'goals', 'measurements', 'consents', 'entitlements'] loop
    execute format('alter table app.%I enable row level security', t);
    execute format(
      'create policy own_rows on app.%I to fitness_api
         using (user_id = nullif(current_setting(''app.user_id'', true), '''')::uuid)
         with check (user_id = nullif(current_setting(''app.user_id'', true), '''')::uuid)', t);
    execute format('grant select, insert, update on app.%I to fitness_api', t);
  end loop;
  foreach t in array array['profiles', 'goals', 'measurements', 'consents', 'entitlements'] loop
    execute format('create unique index on app.%I (user_id, rev)', t);
    execute format('create index on app.%I (deleted_at) where deleted_at is not null', t);
  end loop;
end $$;
