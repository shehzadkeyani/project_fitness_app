-- Supabase creates these for real projects. Local use only.
create role auth_admin login password 'postgres' noinherit createrole;
create schema auth authorization auth_admin;
grant create on database postgres to auth_admin;
alter role auth_admin set search_path = auth;
create role anon nologin;
create role authenticated nologin;
create role service_role nologin;
