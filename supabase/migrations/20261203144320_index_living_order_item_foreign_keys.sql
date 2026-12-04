create index if not exists living_order_items_product_idx on public.living_order_items(product_id);
create index if not exists living_order_items_variant_idx on public.living_order_items(variant_id);
create index if not exists site_content_updated_by_idx on public.site_content(updated_by);
