-- ونسة: جدول الملفات الشخصية + تخزين الصور + قواعد الحماية
-- الصق هذا كله في Supabase > SQL Editor ثم Run (مرة واحدة فقط)

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null,
  display_name text not null,
  phone text,
  avatar_url text,
  is_verified boolean not null default false,
  is_admin boolean not null default false,
  created_at timestamptz not null default now(),
  constraint profiles_username_format check (username ~ '^[a-z0-9_]{3,20}$'),
  constraint profiles_name_length check (char_length(display_name) between 2 and 40),
  constraint profiles_phone_length check (phone is null or char_length(phone) <= 20)
);

create unique index if not exists profiles_username_key
  on public.profiles (username);

alter table public.profiles enable row level security;

-- الحماية: المستخدم لا يستطيع لمس is_verified أو is_admin أبداً
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant insert (id, username, display_name, phone, avatar_url)
  on public.profiles to authenticated;
grant update (username, display_name, phone, avatar_url)
  on public.profiles to authenticated;

create policy "profiles_select_authenticated" on public.profiles
  for select to authenticated using (true);
create policy "profiles_insert_own" on public.profiles
  for insert to authenticated with check (auth.uid() = id);
create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using (auth.uid() = id) with check (auth.uid() = id);

-- تخزين الصور الشخصية (حد 500KB للصورة)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', true, 512000,
        array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "avatars_select" on storage.objects
  for select to authenticated using (bucket_id = 'avatars');
create policy "avatars_insert_own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars'
              and (storage.foldername(name))[1] = auth.uid()::text);
create policy "avatars_update_own" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars'
              and (storage.foldername(name))[1] = auth.uid()::text);
create policy "avatars_delete_own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = auth.uid()::text);
