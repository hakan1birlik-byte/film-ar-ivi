-- Film Arşivi – Supabase kurulumu
-- Supabase Dashboard → SQL Editor'da bir kez çalıştırın.

create table if not exists public.movies (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null,
  genre text,
  rating numeric(3,1) check (rating between 1 and 10),
  watched_date date,
  notes text,
  poster_url text,
  platform text,
  season smallint,
  episode smallint,
  episode_title text,
  started_date date,
  finished_date date,
  progress_pct smallint check (progress_pct between 0 and 100),
  runtime_min smallint,
  tmdb_id integer,
  year smallint,
  overview text,
  tmdb_rating numeric(3,1),
  tmdb_genres text,
  watchlist boolean not null default false
);

-- Tablo önceden user_id olmadan oluşturulduysa:
alter table public.movies add column if not exists user_id uuid default auth.uid() references auth.users(id) on delete cascade;

-- Afiş sütunu (sonradan eklendi)
alter table public.movies add column if not exists poster_url text;

-- Platform ve dizide kalınan bölüm (sonradan eklendi)
alter table public.movies add column if not exists platform text;
alter table public.movies add column if not exists season smallint;
alter table public.movies add column if not exists episode smallint;
alter table public.movies add column if not exists episode_title text;

-- Başlama / bitiş tarihi (sonradan eklendi)
alter table public.movies add column if not exists started_date date;
alter table public.movies add column if not exists finished_date date;

-- İzleme ilerlemesi ve TMDB künyesi (sonradan eklendi)
alter table public.movies add column if not exists progress_pct smallint check (progress_pct between 0 and 100);
alter table public.movies add column if not exists runtime_min smallint;
alter table public.movies add column if not exists tmdb_id integer;
alter table public.movies add column if not exists year smallint;
alter table public.movies add column if not exists overview text;
alter table public.movies add column if not exists tmdb_rating numeric(3,1);
alter table public.movies add column if not exists tmdb_genres text;

-- İzleyeceklerim listesi (sonradan eklendi)
alter table public.movies add column if not exists watchlist boolean not null default false;

create index if not exists movies_user_id_idx on public.movies(user_id);

alter table public.movies enable row level security;

-- Eski "herkese açık" kurallar varsa kaldır
drop policy if exists "anon okuma" on public.movies;
drop policy if exists "anon ekleme" on public.movies;
drop policy if exists "anon güncelle" on public.movies;
drop policy if exists "anon silme" on public.movies;

-- Her kullanıcı yalnızca kendi filmlerini görür ve yönetir
drop policy if exists "Kendi filmlerini oku" on public.movies;
drop policy if exists "Kendi filmini ekle" on public.movies;
drop policy if exists "Kendi filmini güncelle" on public.movies;
drop policy if exists "Kendi filmini sil" on public.movies;

create policy "Kendi filmlerini oku"   on public.movies for select to authenticated using (auth.uid() = user_id);
create policy "Kendi filmini ekle"     on public.movies for insert to authenticated with check (auth.uid() = user_id);
create policy "Kendi filmini güncelle" on public.movies for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Kendi filmini sil"      on public.movies for delete to authenticated using (auth.uid() = user_id);

-- ------------------------------------------------------------------
-- Elle yüklenen afişler için Storage klasörü (herkes okuyabilir,
-- her kullanıcı yalnızca kendi klasörüne yükleyip silebilir)
-- ------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('posters', 'posters', true)
on conflict (id) do nothing;

drop policy if exists "Kendi afişini yükle" on storage.objects;
drop policy if exists "Kendi afişini sil" on storage.objects;

create policy "Kendi afişini yükle" on storage.objects for insert to authenticated
  with check (bucket_id = 'posters' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Kendi afişini sil" on storage.objects for delete to authenticated
  using (bucket_id = 'posters' and (storage.foldername(name))[1] = auth.uid()::text);
