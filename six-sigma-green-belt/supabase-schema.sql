-- 六標準差綠帶題庫專用資料庫：請在全新、獨立的 Supabase 專案執行。
-- 不與職業安全衛生或工業工程題庫共用帳號及資料。
create extension if not exists pgcrypto;
create or replace function public.ssgb_is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin', false);
$$;
revoke all on function public.ssgb_is_admin() from public;
grant execute on function public.ssgb_is_admin() to authenticated;
create table if not exists public.ssgb_user_directory (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text, created_at timestamptz not null default now(), last_seen_at timestamptz not null default now()
);
create table if not exists public.ssgb_user_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  answers jsonb not null default '{}'::jsonb, wrong jsonb not null default '[]'::jsonb,
  exam_history jsonb not null default '[]'::jsonb, updated_at timestamptz not null default now()
);
create index if not exists ssgb_user_state_updated_idx on public.ssgb_user_state(updated_at desc);
create or replace function public.ssgb_set_directory_email()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  select u.email into new.email from auth.users u where u.id = new.user_id;
  new.last_seen_at := coalesce(new.last_seen_at, now()); return new;
end;
$$;
drop trigger if exists ssgb_directory_email_trigger on public.ssgb_user_directory;
create trigger ssgb_directory_email_trigger before insert or update on public.ssgb_user_directory
for each row execute function public.ssgb_set_directory_email();
alter table public.ssgb_user_directory enable row level security;
alter table public.ssgb_user_state enable row level security;
drop policy if exists "ssgb directory owner read" on public.ssgb_user_directory;
create policy "ssgb directory owner read" on public.ssgb_user_directory for select to authenticated
using (user_id = (select auth.uid()) or public.ssgb_is_admin());
drop policy if exists "ssgb directory owner insert" on public.ssgb_user_directory;
create policy "ssgb directory owner insert" on public.ssgb_user_directory for insert to authenticated
with check (user_id = (select auth.uid()));
drop policy if exists "ssgb directory owner update" on public.ssgb_user_directory;
create policy "ssgb directory owner update" on public.ssgb_user_directory for update to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists "ssgb state owner select" on public.ssgb_user_state;
create policy "ssgb state owner select" on public.ssgb_user_state for select to authenticated
using (user_id = (select auth.uid()) or public.ssgb_is_admin());
drop policy if exists "ssgb state owner insert" on public.ssgb_user_state;
create policy "ssgb state owner insert" on public.ssgb_user_state for insert to authenticated
with check (user_id = (select auth.uid()));
drop policy if exists "ssgb state owner update" on public.ssgb_user_state;
create policy "ssgb state owner update" on public.ssgb_user_state for update to authenticated
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
grant usage on schema public to authenticated;
grant select, insert, update on public.ssgb_user_directory to authenticated;
grant select, insert, update on public.ssgb_user_state to authenticated;
-- 本人管理者授權：先以六標準差專用帳號註冊，再將 Email 換成本人信箱、取消註解並執行。
-- update auth.users set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
-- where lower(email) = lower('請填入本人六標準差登入電子郵件');
-- 執行後登出並重新登入，讓管理者權限寫入登入權杖。
