-- The content manager: exercises and videos that apps receive without an app
-- store update. It has its own schema and its own role, and that role has no
-- access to the schema that holds people's health data.
create schema content;

do $$
begin
  if not exists (select from pg_roles where rolname = 'fitness_content') then
    create role fitness_content nologin;
  end if;
end $$;
grant fitness_content to current_user;
grant usage on schema content to fitness_content;

-- Raised with every change that apps should see.
create table content.state (
  only_row boolean primary key default true check (only_row),
  version bigint not null default 0
);
insert into content.state default values;

create table content.people (
  email text primary key check (email = lower(email)),
  role text not null check (role in ('owner', 'editor', 'reviewer')),
  added_by text not null,
  added_at timestamptz not null
);

create table content.videos (
  id uuid primary key,
  file_name text not null,
  bytes bigint not null check (bytes > 0),
  status text not null check (status in ('uploading', 'processing', 'ready', 'failed')),
  problem text,
  -- Of the version that apps download.
  final_bytes bigint,
  has_cover boolean not null default false,
  source text,
  license text,
  added_by text not null,
  added_at timestamptz not null
);

-- An exercise that was changed or added. The built-in one is version 0.
create table content.exercises (
  id text primary key,
  live_version int not null default 0,
  hidden boolean not null default false
);

create table content.versions (
  exercise_id text not null references content.exercises,
  version int not null check (version > 0),
  data jsonb not null,
  saved_by text not null,
  saved_at timestamptz not null,
  -- The trainer who confirmed the safety answers.
  checked_name text,
  checked_by text,
  checked_at timestamptz,
  published_by text,
  published_at timestamptz,
  primary key (exercise_id, version)
);
-- At most one draft for each exercise.
create unique index on content.versions (exercise_id) where published_at is null;

create table content.changes (
  id bigint generated always as identity primary key,
  at timestamptz not null,
  who text not null,
  what text not null,
  item text not null
);
create index on content.changes (item, id desc);

grant select, insert, update, delete on content.people, content.videos, content.exercises, content.versions
  to fitness_content;
grant select, update on content.state to fitness_content;
-- History can be added to, never rewritten.
grant select, insert on content.changes to fitness_content;
