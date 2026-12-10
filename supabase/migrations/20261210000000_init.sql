-- Liditune: skema awal (pengganti Firestore & Firebase Storage)
-- Jalankan di Supabase SQL Editor, atau `supabase db push`.

-- ---------------------------------------------------------------- Tabel

create table if not exists public.pengelola (
  id uuid primary key references auth.users (id) on delete cascade,
  nama text not null check (char_length(nama) between 1 and 120),
  email text not null unique,
  peran text not null default 'kontributor'
    check (peran in ('utama', 'operator', 'kontributor')),
  no_hp text check (no_hp is null or char_length(no_hp) <= 20),
  jenis_kelamin text check (jenis_kelamin is null or jenis_kelamin in ('lakiLaki', 'perempuan')),
  avatar_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.literatur (
  id uuid primary key default gen_random_uuid(),
  judul text not null check (char_length(judul) between 1 and 200),
  narator text not null check (char_length(narator) between 1 and 120),
  kategori text not null default 'umum' check (kategori in ('dasar', 'teknologi', 'umum')),
  urutan integer not null default 0,
  ringkasan text not null default '',
  -- Transkrip: dibacakan TTS jika audio belum ada, dan alternatif teks audio (WCAG 1.2.1).
  transkrip text not null default '',
  cover_path text,
  audio_path text,
  durasi_detik integer check (durasi_detik is null or durasi_detik >= 0),
  created_by uuid references public.pengelola (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists literatur_urutan_idx on public.literatur (urutan, created_at);

-- ------------------------------------------------------------- Fungsi bantu
-- SECURITY DEFINER agar bisa dipakai di policy tanpa rekursi RLS.

create or replace function public.peran_saya()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select peran from public.pengelola where id = (select auth.uid());
$$;

create or replace function public.is_pengelola()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.pengelola where id = (select auth.uid()));
$$;

create or replace function public.is_admin_utama()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(public.peran_saya() = 'utama', false);
$$;

revoke execute on function public.peran_saya() from anon;
revoke execute on function public.is_pengelola() from anon;
revoke execute on function public.is_admin_utama() from anon;

-- ----------------------------------------------------------------- Trigger

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists literatur_updated_at on public.literatur;
create trigger literatur_updated_at before update on public.literatur
  for each row execute function public.set_updated_at();

drop trigger if exists pengelola_updated_at on public.pengelola;
create trigger pengelola_updated_at before update on public.pengelola
  for each row execute function public.set_updated_at();

-- Urutan "BAB" otomatis = urutan terbesar + 1.
create or replace function public.literatur_set_urutan()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.urutan is null or new.urutan = 0 then
    select coalesce(max(urutan), 0) + 1 into new.urutan from public.literatur;
  end if;
  return new;
end;
$$;

drop trigger if exists literatur_urutan on public.literatur;
create trigger literatur_urutan before insert on public.literatur
  for each row execute function public.literatur_set_urutan();

-- Cegah eskalasi peran: hanya Admin Utama yang boleh mengubah peran / surel,
-- dan Admin Utama tidak bisa menurunkan perannya sendiri (mencegah terkunci).
create or replace function public.pengelola_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  -- Perubahan dari service role (Edge Function / dashboard) selalu diizinkan.
  if (select auth.role()) = 'service_role' then
    return new;
  end if;
  if new.email is distinct from old.email then
    raise exception 'Surel pengelola tidak dapat diubah dari aplikasi.' using errcode = '42501';
  end if;
  if new.peran is distinct from old.peran then
    if not public.is_admin_utama() then
      raise exception 'Hanya Admin Utama yang dapat mengubah peran.' using errcode = '42501';
    end if;
    if old.id = (select auth.uid()) then
      raise exception 'Admin Utama tidak dapat mengubah perannya sendiri.' using errcode = '42501';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists pengelola_guard on public.pengelola;
create trigger pengelola_guard before update on public.pengelola
  for each row execute function public.pengelola_guard();

-- --------------------------------------------------------------------- RLS

alter table public.literatur enable row level security;
alter table public.pengelola enable row level security;

-- Literatur: publik (tanpa login) boleh membaca katalog.
drop policy if exists "literatur dibaca publik" on public.literatur;
create policy "literatur dibaca publik" on public.literatur
  for select to anon, authenticated using (true);

drop policy if exists "pengelola menambah literatur" on public.literatur;
create policy "pengelola menambah literatur" on public.literatur
  for insert to authenticated
  with check (public.is_pengelola() and created_by = (select auth.uid()));

-- Utama & operator: semua literatur. Kontributor: hanya miliknya.
drop policy if exists "pengelola mengubah literatur" on public.literatur;
create policy "pengelola mengubah literatur" on public.literatur
  for update to authenticated
  using (public.peran_saya() in ('utama', 'operator') or created_by = (select auth.uid()))
  with check (public.peran_saya() in ('utama', 'operator') or created_by = (select auth.uid()));

drop policy if exists "pengelola menghapus literatur" on public.literatur;
create policy "pengelola menghapus literatur" on public.literatur
  for delete to authenticated
  using (public.peran_saya() in ('utama', 'operator') or created_by = (select auth.uid()));

-- Pengelola: hanya sesama pengelola yang bisa melihat daftar tim.
drop policy if exists "pengelola melihat tim" on public.pengelola;
create policy "pengelola melihat tim" on public.pengelola
  for select to authenticated using (public.is_pengelola());

-- Ubah profil sendiri, atau Admin Utama mengubah siapa pun.
drop policy if exists "pengelola mengubah profil" on public.pengelola;
create policy "pengelola mengubah profil" on public.pengelola
  for update to authenticated
  using (id = (select auth.uid()) or public.is_admin_utama())
  with check (id = (select auth.uid()) or public.is_admin_utama());

-- Tambah & hapus akun hanya lewat Edge Function (service role), tidak ada
-- policy insert/delete untuk klien.

-- ----------------------------------------------------------------- Storage

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('covers', 'covers', true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('audio', 'audio', true, 52428800,
    array['audio/mpeg', 'audio/mp3', 'audio/wav', 'audio/x-wav', 'audio/mp4', 'audio/aac', 'audio/ogg']),
  ('avatars', 'avatars', true, 2097152, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Bucket publik: berkas bisa dibaca lewat URL publik. Tulis hanya pengelola.
drop policy if exists "pengelola mengunggah sampul & audio" on storage.objects;
create policy "pengelola mengunggah sampul & audio" on storage.objects
  for insert to authenticated
  with check (bucket_id in ('covers', 'audio') and public.is_pengelola());

drop policy if exists "pengelola mengganti sampul & audio" on storage.objects;
create policy "pengelola mengganti sampul & audio" on storage.objects
  for update to authenticated
  using (bucket_id in ('covers', 'audio') and public.is_pengelola());

drop policy if exists "pengelola menghapus sampul & audio" on storage.objects;
create policy "pengelola menghapus sampul & audio" on storage.objects
  for delete to authenticated
  using (bucket_id in ('covers', 'audio') and public.is_pengelola());

-- Avatar: folder pertama = id pengguna (avatars/<uid>/...).
drop policy if exists "avatar milik sendiri" on storage.objects;
create policy "avatar milik sendiri" on storage.objects
  for all to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
