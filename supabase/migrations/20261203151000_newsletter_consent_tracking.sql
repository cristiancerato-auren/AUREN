alter table public.newsletter_subscribers
 add column if not exists consent_version text;
update public.newsletter_subscribers
 set consent_version='legacy-unverified'
 where consent_version is null;
alter table public.newsletter_subscribers
 alter column consent_version set not null;
alter table public.newsletter_subscribers
 add column if not exists consented_at timestamptz not null default now();
drop policy if exists "Anyone can subscribe to newsletter" on public.newsletter_subscribers;
create policy "Anyone can subscribe to newsletter with consent" on public.newsletter_subscribers
 for insert to anon, authenticated
 with check (
  length(trim(email)) between 5 and 254
  and position('@' in email)>1
  and consent_version in ('2026-11-24','2026-12-03')
 );
