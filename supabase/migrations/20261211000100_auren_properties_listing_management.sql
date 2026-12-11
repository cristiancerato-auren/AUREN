-- AUREN Properties: structured listing metadata and publisher identity.
-- Apply in the AUREN Supabase project before enabling listing submissions on preview.

alter table public.properties
  add column if not exists publisher_type text not null default 'private',
  add column if not exists details jsonb not null default '{}'::jsonb;

alter table public.properties
  drop constraint if exists properties_publisher_type_check;

alter table public.properties
  add constraint properties_publisher_type_check
  check (publisher_type in ('private','agency'));

create index if not exists properties_publisher_type_status_idx
  on public.properties (publisher_type, status);

create index if not exists properties_details_gin_idx
  on public.properties using gin (details);
