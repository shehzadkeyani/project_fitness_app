-- What server/dev/init-auth.sql does on a local copy. Safe to run again.
\set QUIET on
set client_min_messages = warning;
select not exists (select from pg_roles where rolname = 'auth_admin') as fresh \gset
\if :fresh
create role auth_admin login noinherit createrole;
-- RDS has no superuser, so its main user must join the role to give it a schema.
grant auth_admin to current_user;
create schema auth authorization auth_admin;
grant create on database postgres to auth_admin;
alter role auth_admin set search_path = auth;
create role anon nologin;
create role authenticated nologin;
create role service_role nologin;
\endif
alter role auth_admin password :'password';
