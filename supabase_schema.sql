-- =============================================
-- سوق مصر - قاعدة بيانات Supabase (PostgreSQL)
-- الصق هذا الكود في: Supabase Dashboard -> SQL Editor -> Run
-- =============================================

-- 1. جدول إعدادات المنصة والباقات
create table if not exists public.settings (
  id int primary key default 1,
  payment_phone text not null default '01554601665',
  free_ads_limit int not null default 2,
  pkg1_price int not null default 50,
  pkg5_price int not null default 180,
  pkg10_price int not null default 300,
  updated_at timestamptz not null default now()
);

insert into public.settings (id, payment_phone, free_ads_limit, pkg1_price, pkg5_price, pkg10_price)
values (1, '01554601665', 2, 50, 180, 300)
on conflict (id) do nothing;

-- 2. جدول المستخدمين
create table if not exists public.users (
  id bigserial primary key,
  name text not null,
  phone text unique not null,
  gov text not null default 'القاهرة',
  free_used int not null default 0,
  paid_credits int not null default 0,
  verified boolean not null default false,
  banned boolean not null default false,
  created_at timestamptz not null default now()
);

-- 3. جدول الإعلانات
create table if not exists public.listings (
  id bigserial primary key,
  title text not null,
  category text not null,
  price bigint not null default 0,
  gov text not null,
  area text default '',
  seller text not null,
  phone text not null,
  description text not null default '',
  status text not null default 'pending' check (status in ('pending', 'active', 'rejected')),
  featured boolean not null default false,
  created_at timestamptz not null default now()
);

-- 4. جدول طلبات الدفع (إنستاباي / المحفظة الإلكترونية)
create table if not exists public.payments (
  id bigserial primary key,
  user_id bigint references public.users(id) on delete set null,
  user_name text not null,
  pkg_name text not null,
  credits int not null default 1,
  amount int not null default 0,
  method text not null,
  sender_phone text not null,
  ref text default '-',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

-- 5. جدول البلاغات
create table if not exists public.reports (
  id bigserial primary key,
  listing_id bigint references public.listings(id) on delete cascade,
  reason text not null,
  reporter text not null default 'زائر',
  status text not null default 'open' check (status in ('open', 'closed')),
  created_at timestamptz not null default now()
);

-- تفعيل الوصول السريع للواجهة (RLS)
alter table public.settings enable row level security;
alter table public.users enable row level security;
alter table public.listings enable row level security;
alter table public.payments enable row level security;
alter table public.reports enable row level security;

create policy "allow_all_settings" on public.settings for all using (true) with check (true);
create policy "allow_all_users" on public.users for all using (true) with check (true);
create policy "allow_all_listings" on public.listings for all using (true) with check (true);
create policy "allow_all_payments" on public.payments for all using (true) with check (true);
create policy "allow_all_reports" on public.reports for all using (true) with check (true);

-- بيانات تجريبية أولية للإعلانات
insert into public.listings (title, category, price, gov, area, seller, phone, description, status, featured)
values
  ('هيونداي إلنترا CN7 موديل 2023 فئة ثالثة', 'سيارات', 1180000, 'القاهرة', 'مدينة نصر', 'أحمد الشناوي', '01012345678', 'فابريكا بالكامل بره وجوه، عداد 28 ألف كم، صيانات توكيل منتظمة.', 'active', true),
  ('شقة 160 متر للبيع بالتجمع الخامس – استلام فوري', 'عقارات', 4200000, 'القاهرة', 'التجمع الخامس', 'شركة النيل العقارية', '01122334455', 'شقة 3 غرف + ريسيبشن 3 قطع + 2 حمام + مطبخ، تشطيب الترا سوبر لوكس.', 'active', true),
  ('آيفون 15 برو ماكس 256 جيجا تيتانيوم طبيعي', 'موبايلات', 54500, 'الجيزة', 'المهندسين', 'كريم عادل', '01234567890', 'حالة كسر الزيرو، بطارية 98%، شامل العلبة والكابل الأصلي.', 'active', false)
on conflict do nothing;
