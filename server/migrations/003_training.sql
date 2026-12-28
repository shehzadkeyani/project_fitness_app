-- Stage 2: weekly training plans and workout logs.
--
-- Records point at each other by id without foreign keys, because a device can
-- send a workout for a session that has since been replaced.
create table app.plans (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  source text,
  week_start date,
  settings text,
  rules_version int,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(source, week_start, settings, rules_version) = 0)
);

create table app.plan_sessions (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  plan_id uuid,
  day date,
  kind text,
  title text,
  minutes int,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(plan_id, day, kind, title, minutes) = 0)
);

create table app.plan_session_items (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  plan_session_id uuid,
  block text,
  position int,
  exercise_id text,
  sets int,
  reps int,
  seconds int,
  rest_seconds int,
  swapped_from text,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(plan_session_id, block, position, exercise_id, sets, rest_seconds) = 0)
);

create table app.workout_logs (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  plan_session_id uuid,
  kind text,
  title text,
  performed_on date,
  started_at timestamptz,
  ended_at timestamptz,
  rating text,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(kind, title, performed_on, started_at) = 0)
);

create table app.workout_sets (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  workout_log_id uuid,
  plan_item_id uuid,
  exercise_id text,
  set_no int,
  weight_kg double precision,
  reps int,
  seconds int,
  done_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(workout_log_id, exercise_id, set_no, done_at) = 0)
);

do $$
declare t text;
begin
  foreach t in array array['plans', 'plan_sessions', 'plan_session_items', 'workout_logs', 'workout_sets'] loop
    execute format('alter table app.%I enable row level security', t);
    execute format(
      'create policy own_rows on app.%I to fitness_api
         using (user_id = nullif(current_setting(''app.user_id'', true), '''')::uuid)
         with check (user_id = nullif(current_setting(''app.user_id'', true), '''')::uuid)', t);
    execute format('grant select, insert, update on app.%I to fitness_api', t);
    execute format('create unique index on app.%I (user_id, rev)', t);
    execute format('create index on app.%I (deleted_at) where deleted_at is not null', t);
  end loop;
end $$;

create index on app.plan_sessions (user_id, plan_id) where deleted_at is null;
create index on app.plan_session_items (user_id, plan_session_id) where deleted_at is null;
create index on app.workout_logs (user_id, performed_on) where deleted_at is null;
