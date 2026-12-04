-- =====================================================================
-- NHẬT KÝ MÌNH - thiết lập cơ sở dữ liệu trên Supabase
-- Cách dùng: Supabase Dashboard > SQL Editor > New query > dán toàn bộ > Run
-- =====================================================================

-- 1) Hồ sơ người dùng (tên đăng nhập)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (username ~ '^[A-Za-z0-9_]{3,20}$'),
  created_at timestamptz not null default now()
);

-- 2) Danh sách quản trị viên (chỉ bạn thêm được, qua SQL Editor)
create table public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

-- 3) Nhật ký
create table public.entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  entry_date date not null,
  mood text not null check (mood in ('happy','love','calm','sad','mad','tired')),
  title text not null default '' check (char_length(title) <= 80),
  body text not null check (char_length(body) between 1 and 20000),
  tags text[] not null default '{}' check (cardinality(tags) <= 6),
  created_at timestamptz not null default now()
);
create index entries_user_date_idx on public.entries (user_id, entry_date desc);

-- 4) Tự tạo hồ sơ khi có người đăng ký
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, username)
  values (new.id, new.raw_user_meta_data ->> 'username');
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
-- Hàm trigger không cần ai gọi trực tiếp qua API
revoke all on function public.handle_new_user() from public, anon, authenticated;

-- 5) Hàm kiểm tra quản trị viên
create function public.is_admin() returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid())
$$;
revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- 6) Bảo mật theo dòng (Row Level Security): lớp bảo vệ quan trọng nhất
alter table public.profiles enable row level security;
alter table public.admins   enable row level security;
alter table public.entries  enable row level security;

-- Bảng admins không có policy nào: không ai truy cập được qua API
revoke all on public.admins from anon, authenticated;

create policy profiles_select on public.profiles
  for select to authenticated
  using (id = auth.uid() or public.is_admin());

create policy entries_select on public.entries
  for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy entries_insert on public.entries
  for insert to authenticated
  with check (user_id = auth.uid());

create policy entries_update on public.entries
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy entries_delete on public.entries
  for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- Người chưa đăng nhập (anon) không đọc hay ghi được gì
revoke all on public.profiles, public.entries from anon;

-- =====================================================================
-- 7) CHẠY SAU KHI BẠN ĐÃ TỰ ĐĂNG KÝ TÀI KHOẢN TRÊN WEB APP
--    Thay TEN_CUA_BAN bằng tên đăng nhập của bạn rồi chạy riêng dòng này:
--
-- insert into public.admins (user_id)
-- select id from public.profiles where username = 'TEN_CUA_BAN';
-- =====================================================================
