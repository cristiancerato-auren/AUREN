-- Applied to Supabase project upcgbbwwghaazsqfbwri on 2026-12-03.
-- AUREN Living commerce schema. Checkout/payment processing remains disabled.
create table if not exists public.living_products (
 id uuid primary key default gen_random_uuid(), name text not null, sku text unique, slug text not null unique,
 brand_type text not null default 'auren' check (brand_type in ('auren','external')), brand_name text, category text, description text,
 price numeric(12,2) not null check (price >= 0), compare_at_price numeric(12,2) check (compare_at_price is null or compare_at_price >= price),
 stock_quantity integer not null default 0 check (stock_quantity >= 0), images jsonb not null default '[]'::jsonb check (jsonb_typeof(images)='array'),
 active boolean not null default false, featured boolean not null default false, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.living_product_variants (
 id uuid primary key default gen_random_uuid(), product_id uuid not null references public.living_products(id) on delete cascade,
 name text not null, sku text unique, price_override numeric(12,2) check (price_override is null or price_override >= 0),
 stock_quantity integer not null default 0 check (stock_quantity >= 0), option_values jsonb not null default '{}'::jsonb check (jsonb_typeof(option_values)='object'),
 image_url text, active boolean not null default true, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.living_shipping_zones (
 zone_key text primary key, zone_name text not null, rate_eur numeric(10,2) check (rate_eur is null or rate_eur >= 0),
 active boolean not null default false, sort_order integer not null default 0, updated_at timestamptz not null default now()
);
create table if not exists public.living_orders (
 id uuid primary key default gen_random_uuid(),
 order_number text not null unique default ('AUR-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,10))),
 user_id uuid references auth.users(id) on delete set null, customer_name text not null, customer_email text not null, phone text,
 shipping_address jsonb not null default '{}'::jsonb check (jsonb_typeof(shipping_address)='object'), customer_note text,
 subtotal numeric(12,2) not null default 0 check (subtotal >= 0), shipping_total numeric(12,2) not null default 0 check (shipping_total >= 0),
 total numeric(12,2) not null default 0 check (total >= 0), currency text not null default 'EUR' check (currency='EUR'),
 payment_status text not null default 'pending' check (payment_status in ('pending','unpaid','paid','refunded','failed')),
 fulfillment_status text not null default 'unfulfilled' check (fulfillment_status in ('unfulfilled','processing','shipped','delivered','cancelled')),
 tracking_code text, tracking_url text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.living_order_items (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.living_orders(id) on delete cascade,
 product_id uuid references public.living_products(id) on delete set null, variant_id uuid references public.living_product_variants(id) on delete set null,
 product_name text not null, sku text, variant_name text, variant_options jsonb not null default '{}'::jsonb,
 quantity integer not null check (quantity > 0), unit_price numeric(12,2) not null check (unit_price >= 0),
 line_total numeric(12,2) not null check (line_total >= 0), created_at timestamptz not null default now()
);
create index if not exists living_products_active_featured_idx on public.living_products(active,featured);
create index if not exists living_variants_product_active_idx on public.living_product_variants(product_id,active);
create index if not exists living_orders_user_created_idx on public.living_orders(user_id,created_at desc);
create index if not exists living_orders_status_created_idx on public.living_orders(fulfillment_status,created_at desc);
create index if not exists living_order_items_order_idx on public.living_order_items(order_id);
create index if not exists living_order_items_product_idx on public.living_order_items(product_id);
create index if not exists living_order_items_variant_idx on public.living_order_items(variant_id);
create index if not exists site_content_updated_by_idx on public.site_content(updated_by);
alter table public.living_products enable row level security;
alter table public.living_product_variants enable row level security;
alter table public.living_shipping_zones enable row level security;
alter table public.living_orders enable row level security;
alter table public.living_order_items enable row level security;
create policy "Public can view active Living products" on public.living_products for select to anon, authenticated using (active=true);
create policy "Admins manage Living products" on public.living_products for all to authenticated using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin')) with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));
create policy "Public can view active Living variants" on public.living_product_variants for select to anon, authenticated using (active=true and exists(select 1 from public.living_products p where p.id=product_id and p.active=true));
create policy "Admins manage Living variants" on public.living_product_variants for all to authenticated using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin')) with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));
create policy "Public can view active Living shipping zones" on public.living_shipping_zones for select to anon, authenticated using (active=true and rate_eur is not null);
create policy "Admins manage Living shipping zones" on public.living_shipping_zones for all to authenticated using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin')) with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));
create policy "Admins manage Living orders" on public.living_orders for all to authenticated using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin')) with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));
create policy "Customers view own Living orders" on public.living_orders for select to authenticated using (user_id=(select auth.uid()));
create policy "Admins manage Living order items" on public.living_order_items for all to authenticated using (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin')) with check (exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.account_type='admin'));
create policy "Customers view own Living order items" on public.living_order_items for select to authenticated using (exists(select 1 from public.living_orders o where o.id=order_id and o.user_id=(select auth.uid())));
grant select on public.living_products,public.living_product_variants,public.living_shipping_zones to anon,authenticated;
grant select,insert,update,delete on public.living_products,public.living_product_variants,public.living_shipping_zones to authenticated;
grant select,insert,update,delete on public.living_orders,public.living_order_items to authenticated;
revoke all on public.living_orders,public.living_order_items from anon;
revoke all on public.site_content from anon;
grant select on public.site_content to anon;
grant select,insert,update,delete on public.site_content to authenticated;
