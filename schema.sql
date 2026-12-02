create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  phone text,
  role text not null default 'customer' check (role in ('customer','merchant','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete set null,
  name text not null,
  description text,
  category text not null,
  address text,
  phone text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','suspended')),
  created_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name text not null,
  description text,
  price_vnd bigint,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  customer_id uuid references auth.users(id) on delete set null,
  customer_name text not null,
  customer_phone text not null,
  service_id uuid references public.services(id) on delete set null,
  requested_at timestamptz,
  note text,
  status text not null default 'pending' check (status in ('pending','confirmed','completed','cancelled','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  customer_id uuid references auth.users(id) on delete set null,
  rating int not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now()
);

create table if not exists public.merchant_subscriptions (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  plan text not null default 'free',
  status text not null default 'trial',
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.businesses enable row level security;
alter table public.services enable row level security;
alter table public.bookings enable row level security;
alter table public.reviews enable row level security;
alter table public.merchant_subscriptions enable row level security;

-- Starter policies only. Review and tighten these before public launch.
create policy "users read own profile" on public.profiles for select to authenticated using (auth.uid() = id);
create policy "users update own profile" on public.profiles for update to authenticated using (auth.uid() = id);
create policy "public read approved businesses" on public.businesses for select to anon, authenticated using (status = 'approved');
create policy "owners read own businesses" on public.businesses for select to authenticated using (owner_id = auth.uid());
create policy "owners create business" on public.businesses for insert to authenticated with check (owner_id = auth.uid());
create policy "public read active services of approved businesses" on public.services for select to anon, authenticated using (active and exists (select 1 from public.businesses b where b.id = business_id and b.status = 'approved'));
create policy "owner manage services" on public.services for all to authenticated using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid())) with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));
create policy "customer create booking" on public.bookings for insert to authenticated with check (customer_id = auth.uid());
create policy "customer read own bookings" on public.bookings for select to authenticated using (customer_id = auth.uid());
create policy "merchant read bookings" on public.bookings for select to authenticated using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));
create policy "merchant update bookings" on public.bookings for update to authenticated using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid())) with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));
create policy "public read reviews" on public.reviews for select to anon, authenticated using (true);
create policy "signed in create own review" on public.reviews for insert to authenticated with check (customer_id = auth.uid());
create policy "merchant read subscriptions" on public.merchant_subscriptions for select to authenticated using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));
