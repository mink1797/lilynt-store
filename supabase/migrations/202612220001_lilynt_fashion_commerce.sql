-- LILYNT Fashion Store commerce foundation
-- Apply through Supabase migrations after database connectivity is restored.

create extension if not exists pgcrypto;

create table if not exists public.store_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  department text not null default 'fashion',
  description text,
  image_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.store_products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.store_categories(id) on delete set null,
  name text not null,
  slug text not null unique,
  sku text unique,
  department text not null default 'fashion',
  audience text not null default 'women' check (audience in ('women','girls','kids')),
  product_type text not null default 'ethnic-wear',
  description text,
  fabric text,
  care_instructions text,
  price_paise integer not null check (price_paise >= 0),
  compare_at_price_paise integer check (compare_at_price_paise is null or compare_at_price_paise >= price_paise),
  status text not null default 'draft' check (status in ('draft','active','archived')),
  featured boolean not null default false,
  seo_title text,
  seo_description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.store_product_media (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.store_products(id) on delete cascade,
  url text not null,
  alt_text text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.store_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.store_products(id) on delete cascade,
  sku text unique,
  size text,
  color text,
  stock_quantity integer not null default 0 check (stock_quantity >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(product_id, size, color)
);

create table if not exists public.store_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.store_user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','catalog_manager','order_manager')),
  created_at timestamptz not null default now(),
  primary key(user_id, role)
);

create table if not exists public.store_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  recipient_name text not null,
  phone text not null,
  address_line1 text not null,
  address_line2 text,
  city text not null,
  state text not null,
  postal_code text not null,
  country_code text not null default 'IN',
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.store_carts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.store_cart_items (
  id uuid primary key default gen_random_uuid(),
  cart_id uuid not null references public.store_carts(id) on delete cascade,
  variant_id uuid not null references public.store_variants(id),
  quantity integer not null check (quantity > 0),
  created_at timestamptz not null default now(),
  unique(cart_id, variant_id)
);

create table if not exists public.store_wishlists (
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid not null references public.store_products(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, product_id)
);

create table if not exists public.store_orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  user_id uuid references auth.users(id) on delete set null,
  customer_name text not null,
  customer_email text not null,
  customer_phone text not null,
  shipping_address jsonb not null,
  subtotal_paise integer not null check (subtotal_paise >= 0),
  shipping_paise integer not null default 0 check (shipping_paise >= 0),
  tax_paise integer not null default 0 check (tax_paise >= 0),
  total_paise integer not null check (total_paise >= 0),
  order_status text not null default 'pending' check (order_status in ('pending','confirmed','processing','shipped','delivered','cancelled','refunded')),
  payment_status text not null default 'pending' check (payment_status in ('pending','authorized','paid','failed','refunded')),
  payment_provider text,
  payment_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.store_order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.store_orders(id) on delete cascade,
  product_id uuid references public.store_products(id) on delete set null,
  variant_id uuid references public.store_variants(id) on delete set null,
  product_name text not null,
  sku text,
  size text,
  color text,
  unit_price_paise integer not null check (unit_price_paise >= 0),
  quantity integer not null check (quantity > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.store_contact_enquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text,
  subject text,
  message text not null,
  status text not null default 'new' check (status in ('new','in_progress','closed')),
  created_at timestamptz not null default now()
);

create or replace function public.store_is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.store_user_roles
    where user_id = (select auth.uid()) and role in ('admin','catalog_manager','order_manager')
  );
$$;

revoke all on function public.store_is_staff() from public;
grant execute on function public.store_is_staff() to authenticated;

alter table public.store_categories enable row level security;
alter table public.store_products enable row level security;
alter table public.store_product_media enable row level security;
alter table public.store_variants enable row level security;
alter table public.store_profiles enable row level security;
alter table public.store_user_roles enable row level security;
alter table public.store_addresses enable row level security;
alter table public.store_carts enable row level security;
alter table public.store_cart_items enable row level security;
alter table public.store_wishlists enable row level security;
alter table public.store_orders enable row level security;
alter table public.store_order_items enable row level security;
alter table public.store_contact_enquiries enable row level security;

grant select on public.store_categories, public.store_products, public.store_product_media, public.store_variants to anon, authenticated;
grant insert, update, delete on public.store_categories, public.store_products, public.store_product_media, public.store_variants to authenticated;
grant select, insert, update, delete on public.store_profiles, public.store_addresses, public.store_carts, public.store_cart_items, public.store_wishlists to authenticated;
grant select on public.store_user_roles to authenticated;
grant select on public.store_orders, public.store_order_items to authenticated;
grant insert on public.store_contact_enquiries to anon, authenticated;
grant select, update on public.store_contact_enquiries to authenticated;

create policy "Public can read active categories" on public.store_categories for select to anon, authenticated using (is_active = true);
create policy "Staff manage categories" on public.store_categories for all to authenticated using (public.store_is_staff()) with check (public.store_is_staff());
create policy "Public can read active products" on public.store_products for select to anon, authenticated using (status = 'active');
create policy "Staff manage products" on public.store_products for all to authenticated using (public.store_is_staff()) with check (public.store_is_staff());
create policy "Public can read media for active products" on public.store_product_media for select to anon, authenticated using (exists (select 1 from public.store_products p where p.id = product_id and p.status = 'active'));
create policy "Staff manage product media" on public.store_product_media for all to authenticated using (public.store_is_staff()) with check (public.store_is_staff());
create policy "Public can read active variants of active products" on public.store_variants for select to anon, authenticated using (is_active = true and exists (select 1 from public.store_products p where p.id = product_id and p.status = 'active'));
create policy "Staff manage variants" on public.store_variants for all to authenticated using (public.store_is_staff()) with check (public.store_is_staff());
create policy "Customers manage own profile" on public.store_profiles for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Users can read own role rows" on public.store_user_roles for select to authenticated using (user_id = (select auth.uid()));
create policy "Customers manage own addresses" on public.store_addresses for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Customers manage own carts" on public.store_carts for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Customers manage own cart items" on public.store_cart_items for all to authenticated using (exists (select 1 from public.store_carts c where c.id = cart_id and c.user_id = (select auth.uid()))) with check (exists (select 1 from public.store_carts c where c.id = cart_id and c.user_id = (select auth.uid())));
create policy "Customers manage own wishlist" on public.store_wishlists for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "Customers read own orders" on public.store_orders for select to authenticated using (user_id = (select auth.uid()));
create policy "Staff manage orders" on public.store_orders for all to authenticated using (public.store_is_staff()) with check (public.store_is_staff());
create policy "Customers read own order items" on public.store_order_items for select to authenticated using (exists (select 1 from public.store_orders o where o.id = order_id and o.user_id = (select auth.uid())));
create policy "Staff manage order items" on public.store_order_items for all to authenticated using (public.store_is_staff()) with check (public.store_is_staff());
create policy "Public can submit contact enquiries" on public.store_contact_enquiries for insert to anon, authenticated with check (true);
create policy "Staff manage contact enquiries" on public.store_contact_enquiries for select, update to authenticated using (public.store_is_staff()) with check (public.store_is_staff());

insert into public.store_categories (name, slug, department, sort_order)
values ('Women','women','fashion',1),('Girls','girls','fashion',2),('Kids','kids','fashion',3)
on conflict (slug) do update set name = excluded.name, department = excluded.department, sort_order = excluded.sort_order;


-- Product media bucket: public reads, authorised staff writes only.
insert into storage.buckets (id, name, public)
values ('lilynt-product-media', 'lilynt-product-media', true)
on conflict (id) do update set public = true;

create policy "Public can view LILYNT product media"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'lilynt-product-media');

create policy "Staff can upload LILYNT product media"
on storage.objects for insert
to authenticated
with check (bucket_id = 'lilynt-product-media' and public.store_is_staff());

create policy "Staff can update LILYNT product media"
on storage.objects for update
to authenticated
using (bucket_id = 'lilynt-product-media' and public.store_is_staff())
with check (bucket_id = 'lilynt-product-media' and public.store_is_staff());

create policy "Staff can delete LILYNT product media"
on storage.objects for delete
to authenticated
using (bucket_id = 'lilynt-product-media' and public.store_is_staff());
