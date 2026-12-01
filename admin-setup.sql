-- Film Arşivi – Yönetici kurulumu
-- Yönetici: üyeleri ve arşivlerini görebilir (salt okunur), şifre sıfırlama e-postası gönderebilir.
-- Şifreler Supabase'de geri çözülemez biçimde (hash) saklanır; kimse göremez.

create table if not exists public.app_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  added_at timestamptz not null default now()
);
alter table public.app_admins enable row level security;

drop policy if exists "Yönetici kendini görür" on public.app_admins;
create policy "Yönetici kendini görür" on public.app_admins for select to authenticated using (user_id = auth.uid());

-- Giriş yapan kullanıcı yönetici mi?
create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (select 1 from public.app_admins where user_id = auth.uid());
$$;
revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- Yönetici tüm filmleri okuyabilir (değiştiremez/silemez)
drop policy if exists "Yönetici tüm filmleri okur" on public.movies;
create policy "Yönetici tüm filmleri okur" on public.movies for select to authenticated using (public.is_admin());

-- Üye listesi (yalnızca yönetici)
create or replace function public.admin_members()
returns table (
  id uuid, email text, created_at timestamptz, last_sign_in_at timestamptz,
  confirmed boolean, film_count bigint, series_count bigint, last_watched date
)
language plpgsql stable security definer
set search_path = public, auth
as $$
begin
  if not public.is_admin() then
    raise exception 'Bu işlem için yönetici yetkisi gerekiyor';
  end if;
  return query
    select u.id, u.email::text, u.created_at, u.last_sign_in_at,
           (u.email_confirmed_at is not null),
           count(m.id),
           count(m.id) filter (where m.genre = 'Dizi'),
           max(m.watched_date)
    from auth.users u
    left join public.movies m on m.user_id = u.id
    group by u.id
    order by u.created_at desc;
end;
$$;
revoke execute on function public.admin_members() from public, anon;
grant execute on function public.admin_members() to authenticated;

-- Hakan BİRLİK'i yönetici yap
insert into public.app_admins (user_id)
select id from auth.users where email = 'hakan1birlik@gmail.com'
on conflict (user_id) do nothing;

select u.email as yonetici from public.app_admins a join auth.users u on u.id = a.user_id;
