-- AUREN AI assistant and property valuation foundation.
-- Apply only after preview review and explicit production approval.
create table if not exists public.valuation_requests (
 id uuid primary key default gen_random_uuid(),
 created_at timestamptz not null default now(),
 status text not null default 'received' check (status in ('received','processing','completed','review_required','failed')),
 full_name text not null,
 email text not null,
 phone text,
 city text not null,
 address_area text,
 property_type text not null,
 listing_intent text not null default 'sale' check (listing_intent in ('sale','rent','curiosity')),
 surface_sqm numeric not null check (surface_sqm > 0 and surface_sqm <= 10000),
 rooms integer,
 bathrooms integer,
 condition text,
 floor_level text,
 energy_class text,
 features jsonb not null default '[]'::jsonb,
 notes text,
 valuation_low numeric,
 valuation_mid numeric,
 valuation_high numeric,
 valuation_currency text not null default 'EUR',
 valuation_method text,
 valuation_disclaimer text,
 report_html text,
 emailed_at timestamptz,
 consent_privacy boolean not null default false,
 consent_marketing boolean not null default false
);
alter table public.valuation_requests enable row level security;
revoke all on public.valuation_requests from anon, authenticated;
grant select, update on public.valuation_requests to authenticated;
drop policy if exists "Admins can manage valuation requests" on public.valuation_requests;
create policy "Admins can manage valuation requests" on public.valuation_requests
 for all to authenticated
 using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'))
 with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));

create table if not exists public.ai_conversations (
 id uuid primary key default gen_random_uuid(),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 status text not null default 'open' check(status in ('open','waiting_human','closed')),
 visitor_email text,
 visitor_name text,
 source_page text,
 messages jsonb not null default '[]'::jsonb,
 handoff_requested boolean not null default false
);
alter table public.ai_conversations enable row level security;
revoke all on public.ai_conversations from anon, authenticated;
grant select, update on public.ai_conversations to authenticated;
drop policy if exists "Admins can manage AI conversations" on public.ai_conversations;
create policy "Admins can manage AI conversations" on public.ai_conversations
 for all to authenticated
 using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'))
 with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));

create index if not exists valuation_requests_created_at_idx on public.valuation_requests(created_at desc);
create index if not exists valuation_requests_status_idx on public.valuation_requests(status);
create index if not exists ai_conversations_created_at_idx on public.ai_conversations(created_at desc);
