create table if not exists public.property_private_details (
  property_id uuid primary key references public.properties(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  private_details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint property_private_details_object_check check (jsonb_typeof(private_details) = 'object')
);

alter table public.property_private_details enable row level security;
revoke all on public.property_private_details from anon, public;
grant select, insert, update on public.property_private_details to authenticated;

drop policy if exists "Owners and admins read private property details" on public.property_private_details;
create policy "Owners and admins read private property details"
on public.property_private_details for select to authenticated
using (
  owner_id = (select auth.uid())
  or exists (select 1 from public.profiles pr where pr.id = (select auth.uid()) and pr.account_type = 'admin')
);

drop policy if exists "Owners insert own private property details" on public.property_private_details;
create policy "Owners insert own private property details"
on public.property_private_details for insert to authenticated
with check (
  owner_id = (select auth.uid())
  and exists (select 1 from public.properties p where p.id = property_id and p.owner_id = (select auth.uid()))
);

drop policy if exists "Owners and admins update private property details" on public.property_private_details;
create policy "Owners and admins update private property details"
on public.property_private_details for update to authenticated
using (
  owner_id = (select auth.uid())
  or exists (select 1 from public.profiles pr where pr.id = (select auth.uid()) and pr.account_type = 'admin')
)
with check (
  owner_id = (select auth.uid())
  or exists (select 1 from public.profiles pr where pr.id = (select auth.uid()) and pr.account_type = 'admin')
);
