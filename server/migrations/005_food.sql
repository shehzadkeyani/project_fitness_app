-- Stage 3: food data, food and water logs, weekly meals, and recipes in the
-- content manager.

-- The USDA food data. bin/import_foods.dart fills it, and replaces the whole
-- table each time. Nothing personal is in here.
create schema food;
grant usage on schema food to fitness_api, fitness_content;

create table food.foods (
  id bigint primary key,
  -- foundation, sr_legacy, survey or branded.
  source text not null,
  name text not null,
  brand text,
  -- Always 14 digits.
  barcode text,
  ingredients text,
  -- Whether 100 stands for ml instead of g.
  liquid boolean not null default false,
  -- [["1 cup", 240], ...], the most usual first.
  portions jsonb not null default '[]',
  -- Amounts in 100 g, in the order of Nutrient.values. Null means unknown.
  amounts real[] not null
);
create index on food.foods (barcode) where barcode is not null;
create index foods_common_words on food.foods
  using gin (to_tsvector('english', name)) where source <> 'branded';
create index foods_brand_words on food.foods
  using gin (to_tsvector('english', name || ' ' || coalesce(brand, ''))) where source = 'branded';
grant select on food.foods to fitness_api, fitness_content;

create table food.imports (
  id bigint generated always as identity primary key,
  files text not null,
  foods int not null,
  finished_at timestamptz not null
);

create table app.food_logs (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  eaten_on date,
  slot text,
  plan_meal_id uuid,
  logged_at timestamptz,
  food_ref text,
  name text,
  brand text,
  amount double precision,
  unit text,
  grams double precision,
  nutrients jsonb,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(eaten_on, slot, logged_at, name, amount, unit, nutrients) = 0)
);

create table app.favorites (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  set_id uuid,
  set_name text,
  position int,
  food_ref text,
  name text,
  brand text,
  amount double precision,
  unit text,
  grams double precision,
  nutrients jsonb,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(set_id, set_name, position, name, amount, unit, nutrients) = 0)
);

create table app.custom_foods (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  name text,
  brand text,
  barcode text,
  serving text,
  serving_grams double precision,
  nutrients jsonb,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(name, serving, nutrients) = 0)
);

create table app.water_logs (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  drunk_on date,
  ml double precision,
  logged_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(drunk_on, ml, logged_at) = 0)
);

create table app.meal_plans (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  week_start date,
  settings text,
  rules_version int,
  maintenance int,
  rest_calories int,
  training_calories int,
  average_calories int,
  protein_g int,
  raised int,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(week_start, settings, rules_version, maintenance, rest_calories, training_calories, average_calories, protein_g, raised) = 0)
);

create table app.plan_meals (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  meal_plan_id uuid,
  day date,
  slot text,
  position int,
  recipe_id text,
  servings double precision,
  swapped_from text,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(meal_plan_id, day, slot, position, recipe_id, servings) = 0)
);

do $$
declare t text;
begin
  foreach t in array array['food_logs', 'favorites', 'custom_foods', 'water_logs', 'meal_plans', 'plan_meals'] loop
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

create index on app.food_logs (user_id, eaten_on) where deleted_at is null;
create index on app.plan_meals (user_id, meal_plan_id) where deleted_at is null;

-- The content manager now keeps recipes next to exercises.
alter table content.exercises rename to items;
alter table content.items add column kind text not null default 'exercise' check (kind in ('exercise', 'recipe'));
alter table content.versions rename column exercise_id to item_id;
alter table content.versions add column kind text not null default 'exercise';
alter table content.versions drop constraint versions_exercise_id_fkey;
alter table content.versions drop constraint versions_pkey;
alter table content.items drop constraint exercises_pkey;
drop index content.versions_exercise_id_idx;
alter table content.items add primary key (kind, id);
alter table content.versions add primary key (kind, item_id, version);
alter table content.versions add foreign key (kind, item_id) references content.items (kind, id);
create unique index on content.versions (kind, item_id) where published_at is null;
alter table content.items alter column kind drop default;
alter table content.versions alter column kind drop default;
-- Recipe ids can equal exercise ids, so their history is kept as recipe:<id>.
