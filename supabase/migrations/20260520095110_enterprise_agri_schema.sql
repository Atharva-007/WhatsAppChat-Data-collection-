create extension if not exists "pgcrypto";
create extension if not exists "postgis";

create type public.farm_sync_status as enum ('synced', 'pending', 'failed');
create type public.advisory_priority as enum ('low', 'medium', 'high', 'critical');
create type public.notification_kind as enum (
  'weather',
  'advisory',
  'satellite',
  'irrigation',
  'system'
);

create table public.farmer_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text not null,
  language_code text not null default 'en' check (language_code in ('en', 'hi', 'mr')),
  district text not null default '',
  state text not null default '',
  whatsapp_opt_in boolean not null default true,
  notification_topics text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.farms (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.farmer_profiles(id) on delete cascade,
  name text not null,
  crop text not null default '',
  village text not null default '',
  boundary jsonb not null default '[]'::jsonb,
  boundary_geo geography(polygon, 4326),
  acres numeric(10, 3) not null default 0,
  is_active boolean not null default false,
  sync_status public.farm_sync_status not null default 'synced',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.advisories (
  id uuid primary key default gen_random_uuid(),
  farmer_id uuid not null references public.farmer_profiles(id) on delete cascade,
  farm_id uuid references public.farms(id) on delete cascade,
  title text not null,
  body text not null,
  category text not null default 'general',
  priority public.advisory_priority not null default 'medium',
  language_code text not null default 'en',
  source text not null default 'system',
  read_at timestamptz,
  valid_until timestamptz,
  created_at timestamptz not null default now()
);

create table public.weather_snapshots (
  id uuid primary key default gen_random_uuid(),
  farm_id uuid not null references public.farms(id) on delete cascade,
  temperature_c numeric(5, 2) not null,
  condition text not null,
  rain_chance numeric(5, 2) not null default 0,
  humidity integer not null default 0,
  wind_kmph numeric(5, 2) not null default 0,
  alerts jsonb not null default '[]'::jsonb,
  forecast jsonb not null default '[]'::jsonb,
  captured_at timestamptz not null default now()
);

create table public.satellite_insights (
  id uuid primary key default gen_random_uuid(),
  farm_id uuid not null references public.farms(id) on delete cascade,
  ndvi numeric(5, 3) not null,
  vegetation_score integer not null default 0,
  moisture_score integer not null default 0,
  stress_label text not null default 'normal',
  samples jsonb not null default '[]'::jsonb,
  captured_at timestamptz not null default now()
);

create table public.farmer_notifications (
  id uuid primary key default gen_random_uuid(),
  farmer_id uuid not null references public.farmer_profiles(id) on delete cascade,
  kind public.notification_kind not null default 'system',
  title text not null,
  body text not null,
  route text not null default '/',
  read_at timestamptz,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  farmer_id uuid not null references public.farmer_profiles(id) on delete cascade,
  farm_id uuid references public.farms(id) on delete set null,
  role text not null check (role in ('farmer', 'assistant', 'system')),
  content text not null,
  language_code text not null default 'en',
  image_path text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.sync_queue (
  id uuid primary key default gen_random_uuid(),
  farmer_id uuid not null references public.farmer_profiles(id) on delete cascade,
  operation text not null,
  entity text not null,
  payload jsonb not null,
  attempts integer not null default 0,
  last_error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger farmer_profiles_touch_updated_at
before update on public.farmer_profiles
for each row execute function public.touch_updated_at();

create trigger farms_touch_updated_at
before update on public.farms
for each row execute function public.touch_updated_at();

create trigger sync_queue_touch_updated_at
before update on public.sync_queue
for each row execute function public.touch_updated_at();

create index farms_owner_id_idx on public.farms(owner_id);
create index farms_boundary_geo_idx on public.farms using gist(boundary_geo);
create index advisories_farmer_created_idx on public.advisories(farmer_id, created_at desc);
create index notifications_farmer_created_idx on public.farmer_notifications(farmer_id, created_at desc);
create index chat_messages_farmer_created_idx on public.chat_messages(farmer_id, created_at desc);
create index weather_snapshots_farm_captured_idx on public.weather_snapshots(farm_id, captured_at desc);
create index satellite_insights_farm_captured_idx on public.satellite_insights(farm_id, captured_at desc);

alter table public.farmer_profiles enable row level security;
alter table public.farms enable row level security;
alter table public.advisories enable row level security;
alter table public.weather_snapshots enable row level security;
alter table public.satellite_insights enable row level security;
alter table public.farmer_notifications enable row level security;
alter table public.chat_messages enable row level security;
alter table public.sync_queue enable row level security;

create policy "farmers can read own profile"
on public.farmer_profiles for select
using (auth.uid() = id);

create policy "farmers can upsert own profile"
on public.farmer_profiles for insert
with check (auth.uid() = id);

create policy "farmers can update own profile"
on public.farmer_profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

create policy "farmers can manage own farms"
on public.farms for all
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

create policy "farmers can read own advisories"
on public.advisories for select
using (auth.uid() = farmer_id);

create policy "farmers can update own advisory read state"
on public.advisories for update
using (auth.uid() = farmer_id)
with check (auth.uid() = farmer_id);

create policy "farmers can read own weather"
on public.weather_snapshots for select
using (
  exists (
    select 1 from public.farms
    where farms.id = weather_snapshots.farm_id
    and farms.owner_id = auth.uid()
  )
);

create policy "farmers can read own satellite insights"
on public.satellite_insights for select
using (
  exists (
    select 1 from public.farms
    where farms.id = satellite_insights.farm_id
    and farms.owner_id = auth.uid()
  )
);

create policy "farmers can read own notifications"
on public.farmer_notifications for select
using (auth.uid() = farmer_id);

create policy "farmers can update own notification read state"
on public.farmer_notifications for update
using (auth.uid() = farmer_id)
with check (auth.uid() = farmer_id);

create policy "farmers can manage own chat messages"
on public.chat_messages for all
using (auth.uid() = farmer_id)
with check (auth.uid() = farmer_id);

create policy "farmers can manage own sync queue"
on public.sync_queue for all
using (auth.uid() = farmer_id)
with check (auth.uid() = farmer_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'farmer-uploads',
  'farmer-uploads',
  false,
  10485760,
  array['image/png', 'image/jpeg', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy "farmers can upload own files"
on storage.objects for insert
with check (
  bucket_id = 'farmer-uploads'
  and auth.uid()::text = (storage.foldername(name))[1]
);

create policy "farmers can read own files"
on storage.objects for select
using (
  bucket_id = 'farmer-uploads'
  and auth.uid()::text = (storage.foldername(name))[1]
);

alter publication supabase_realtime add table public.farms;
alter publication supabase_realtime add table public.advisories;
alter publication supabase_realtime add table public.farmer_notifications;
alter publication supabase_realtime add table public.chat_messages;
