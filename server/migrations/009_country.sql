-- Where a person is, which decides what day it is for them.
alter table app.profiles add column country text, add column time_zone text;
