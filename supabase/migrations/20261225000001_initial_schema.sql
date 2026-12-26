-- R7 Burger Ecosystem — Initial PostgreSQL Schema (Supabase)
-- Covers all 18 required tables with constraints, relations, and indexes

create extension if not exists "pgcrypto";

create type public.order_status as enum (
  'confirmed', 'preparing', 'out_for_delivery', 'delivered', 'cancelled'
);
create type public.payment_method as enum ('cash', 'card', 'wallet');
create type public.payment_status as enum ('pending', 'authorized', 'paid', 'failed', 'refunded');
create type public.user_role as enum ('customer', 'driver', 'kitchen', 'admin');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text unique,
  email text,
  avatar_url text,
  role public.user_role not null default 'customer',
  loyalty_points integer not null default 0,
  dietary_prefs text[] not null default '{}',
  preferred_lang text not null default 'ar',
  dark_mode boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  label_ar text not null,
  city text not null default 'نابلس',
  street text not null,
  building text,
  floor text,
  notes text,
  lat double precision not null,
  lng double precision not null,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name_ar text not null,
  name_en text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true
);

create table public.menu_items (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id) on delete restrict,
  slug text unique not null,
  name_ar text not null,
  name_en text not null,
  description_ar text not null,
  price numeric(10,2) not null check (price >= 0),
  original_price numeric(10,2),
  calories integer,
  prep_minutes integer not null default 14,
  rating numeric(3,2) not null default 4.8,
  review_count integer not null default 0,
  image_url text,
  tags text[] not null default '{}',
  allergens text[] not null default '{}',
  time_affinity text[] not null default '{"lunch","dinner"}',
  combo_upsell_ids uuid[] not null default '{}',
  is_featured boolean not null default false,
  is_flash_offer boolean not null default false,
  available boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.item_modifiers (
  id uuid primary key default gen_random_uuid(),
  menu_item_id uuid not null references public.menu_items(id) on delete cascade,
  modifier_group text not null check (modifier_group in ('addon','exclusion','sauce','size')),
  name_ar text not null,
  name_en text not null,
  price numeric(10,2) not null default 0,
  is_default boolean not null default false
);

create table public.carts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null references public.profiles(id) on delete cascade,
  coupon_code text,
  updated_at timestamptz not null default now()
);

create table public.cart_items (
  id uuid primary key default gen_random_uuid(),
  cart_id uuid not null references public.carts(id) on delete cascade,
  menu_item_id uuid not null references public.menu_items(id) on delete cascade,
  quantity integer not null check (quantity between 1 and 25),
  spice_level text not null default 'mild' check (spice_level in ('mild','medium','hot','fire')),
  selected_modifiers jsonb not null default '[]',
  kitchen_note text,
  unit_total numeric(10,2) not null,
  created_at timestamptz not null default now()
);

create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  title_ar text not null,
  description_ar text not null,
  discount_type text not null check (discount_type in ('percent','fixed','free_delivery')),
  value numeric(10,2) not null,
  min_order numeric(10,2) not null default 0,
  max_discount numeric(10,2),
  usage_limit integer,
  used_count integer not null default 0,
  expires_at timestamptz not null,
  is_active boolean not null default true
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text unique not null,
  user_id uuid not null references public.profiles(id) on delete restrict,
  driver_id uuid references public.profiles(id),
  address_snapshot jsonb not null,
  idempotency_key text unique,
  status public.order_status not null default 'confirmed',
  payment_method public.payment_method not null,
  coupon_code text references public.coupons(code),
  subtotal numeric(10,2) not null,
  discount numeric(10,2) not null default 0,
  delivery_fee numeric(10,2) not null default 12,
  total numeric(10,2) not null,
  eta_minutes integer not null default 26,
  cancel_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  menu_item_id uuid references public.menu_items(id) on delete set null,
  item_name_ar text not null,
  quantity integer not null,
  spice_level text not null default 'mild',
  modifiers_snapshot jsonb not null default '[]',
  kitchen_note text,
  unit_price numeric(10,2) not null,
  line_total numeric(10,2) not null
);

create table public.order_status_history (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  status public.order_status not null,
  note_ar text,
  changed_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  provider text not null,
  provider_intent_id text unique,
  method public.payment_method not null,
  status public.payment_status not null default 'pending',
  amount numeric(10,2) not null,
  currency text not null default 'ILS',
  created_at timestamptz not null default now()
);

create table public.driver_locations (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  driver_id uuid not null references public.profiles(id) on delete cascade,
  lat double precision not null,
  lng double precision not null,
  heading_deg numeric(5,2),
  speed_kmh numeric(5,2),
  recorded_at timestamptz not null default now()
);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  order_id uuid unique not null references public.orders(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  food_rating smallint not null check (food_rating between 1 and 5),
  delivery_rating smallint not null check (delivery_rating between 1 and 5),
  packaging_rating smallint not null check (packaging_rating between 1 and 5),
  driver_rating smallint not null check (driver_rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null check (type in ('order','offer','ai','system')),
  title_ar text not null,
  body_ar text not null,
  order_id uuid references public.orders(id) on delete set null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.ai_chat_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  locale text not null default 'ar',
  context_order_id uuid references public.orders(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.ai_chat_messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.ai_chat_sessions(id) on delete cascade,
  role text not null check (role in ('user','assistant')),
  content text not null,
  action_chips jsonb not null default '[]',
  created_at timestamptz not null default now()
);

create table public.user_item_interactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  menu_item_id uuid not null references public.menu_items(id) on delete cascade,
  interaction_type text not null check (interaction_type in ('view','favorite','add_to_cart','order')),
  weight numeric(4,2) not null default 1.0,
  created_at timestamptz not null default now()
);

create index idx_menu_items_cat on public.menu_items(category_id);
create index idx_orders_user_created on public.orders(user_id, created_at desc);
create index idx_driver_locations_order on public.driver_locations(order_id, recorded_at desc);
create index idx_interactions_user on public.user_item_interactions(user_id, created_at desc);
