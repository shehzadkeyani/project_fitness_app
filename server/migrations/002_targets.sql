-- Several targets per person, one for each thing they measure.
create table app.targets (
  user_id uuid not null references app.user_state on delete cascade,
  id uuid not null,
  edited_at timestamptz not null,
  deleted_at timestamptz,
  rev bigint not null,
  kind text,
  label text,
  start_value double precision,
  target_value double precision,
  target_date date,
  set_at timestamptz,
  primary key (user_id, id),
  check (deleted_at is not null or num_nulls(kind, start_value, target_value, set_at) = 0)
);

alter table app.targets enable row level security;
create policy own_rows on app.targets to fitness_api
  using (user_id = nullif(current_setting('app.user_id', true), '')::uuid)
  with check (user_id = nullif(current_setting('app.user_id', true), '')::uuid);
grant select, insert, update on app.targets to fitness_api;
create unique index on app.targets (user_id, rev);
create index on app.targets (deleted_at) where deleted_at is not null;
