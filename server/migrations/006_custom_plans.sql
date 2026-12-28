-- Stage 4: plans that people put together themselves, and predictions.

create table app.custom_plans (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  name text,
  created_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(name, created_at) = 0)
);

create table app.custom_plan_workouts (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  custom_plan_id uuid,
  position int,
  title text,
  kind text,
  days text[],
  minutes int,
  effort text,
  warm_up int,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(custom_plan_id, position, title, kind, days, minutes, warm_up) = 0)
);

create table app.custom_plan_exercises (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  custom_workout_id uuid,
  position int,
  exercise_id text,
  sets int,
  reps int,
  seconds int,
  rest_seconds int,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(custom_workout_id, position, exercise_id, sets, rest_seconds) = 0)
);

create table app.custom_plan_foods (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  custom_plan_id uuid,
  days text[],
  slot text,
  position int,
  food_ref text,
  name text,
  brand text,
  amount double precision,
  unit text,
  grams double precision,
  nutrients jsonb,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(custom_plan_id, days, slot, position, name, amount, unit, nutrients) = 0)
);

create table app.plan_choices (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  custom_plan_id uuid,
  started_on date,
  chosen_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(started_on, chosen_at) = 0)
);

create table app.predictions (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  custom_plan_id uuid,
  plan_name text,
  starts_on date,
  days int,
  made_at timestamptz,
  engine_version int,
  female int,
  age int,
  height_cm double precision,
  weight_kg double precision,
  fat_percent double precision,
  activity double precision,
  intake_change double precision,
  activity_change double precision,
  muscle_per_day double precision,
  carb_share double precision,
  correction double precision,
  low double precision[],
  middle double precision[],
  high double precision[],
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(plan_name, starts_on, days, made_at, engine_version, female, age, height_cm, weight_kg, activity, intake_change, activity_change, muscle_per_day, carb_share, correction, low, middle, high) = 0)
);

do $$
declare t text;
begin
  foreach t in array array['custom_plans', 'custom_plan_workouts', 'custom_plan_exercises', 'custom_plan_foods', 'plan_choices', 'predictions'] loop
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

create index on app.custom_plan_workouts (user_id, custom_plan_id) where deleted_at is null;
create index on app.custom_plan_exercises (user_id, custom_workout_id) where deleted_at is null;
create index on app.custom_plan_foods (user_id, custom_plan_id) where deleted_at is null;
