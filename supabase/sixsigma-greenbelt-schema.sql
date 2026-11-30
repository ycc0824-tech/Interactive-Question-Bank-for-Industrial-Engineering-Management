-- 六標準差綠帶專用資料庫命名空間
-- 與工業工程管理題庫共用同一 Supabase 專案與 Auth，
-- 但所有六標準差資料獨立存放於 sixsigma schema。
-- 不修改、不刪除 public.study_sessions 等原有工業工程管理資料表。

create schema if not exists sixsigma;
create extension if not exists pgcrypto;

create table if not exists sixsigma.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists sixsigma.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists sixsigma.progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  answered_count integer not null default 0 check (answered_count >= 0),
  correct_count integer not null default 0 check (correct_count >= 0),
  wrong_count integer not null default 0 check (wrong_count >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists sixsigma.study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  mode text not null check (mode in ('practice','exam','wrong_review','sync')),
  question_count integer not null default 0 check (question_count >= 0),
  correct_count integer not null default 0 check (correct_count >= 0),
  accuracy_pct numeric(5,2) not null default 0 check (accuracy_pct between 0 and 100),
  duration_seconds integer not null default 0 check (duration_seconds >= 0),
  created_at timestamptz not null default now()
);

create table if not exists sixsigma.question_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id text not null,
  selected_answer integer,
  correct_answer integer,
  is_correct boolean not null,
  category text,
  attempted_at timestamptz not null default now(),
  unique(user_id, question_id)
);

create table if not exists sixsigma.wrong_questions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id text not null,
  category text,
  wrong_count integer not null default 1,
  last_wrong_at timestamptz not null default now(),
  mastered_at timestamptz,
  unique(user_id, question_id)
);

create index if not exists sixsigma_profiles_seen_idx on sixsigma.profiles(last_seen_at desc);
create index if not exists sixsigma_sessions_user_created_idx on sixsigma.study_sessions(user_id, created_at desc);
create index if not exists sixsigma_attempts_user_idx on sixsigma.question_attempts(user_id, attempted_at desc);
create index if not exists sixsigma_wrong_user_idx on sixsigma.wrong_questions(user_id, last_wrong_at desc);

create or replace function sixsigma.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from sixsigma.admins a where a.user_id = auth.uid()
  );
$$;

alter table sixsigma.admins enable row level security;
alter table sixsigma.profiles enable row level security;
alter table sixsigma.progress enable row level security;
alter table sixsigma.study_sessions enable row level security;
alter table sixsigma.question_attempts enable row level security;
alter table sixsigma.wrong_questions enable row level security;

drop policy if exists ssgb_admins_read_self on sixsigma.admins;
create policy ssgb_admins_read_self on sixsigma.admins
for select to authenticated using (user_id = auth.uid());

drop policy if exists ssgb_profiles_read_own_or_admin on sixsigma.profiles;
create policy ssgb_profiles_read_own_or_admin on sixsigma.profiles
for select to authenticated using (user_id = auth.uid() or sixsigma.is_admin());
drop policy if exists ssgb_profiles_insert_own on sixsigma.profiles;
create policy ssgb_profiles_insert_own on sixsigma.profiles
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists ssgb_profiles_update_own on sixsigma.profiles;
create policy ssgb_profiles_update_own on sixsigma.profiles
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists ssgb_progress_read_own_or_admin on sixsigma.progress;
create policy ssgb_progress_read_own_or_admin on sixsigma.progress
for select to authenticated using (user_id = auth.uid() or sixsigma.is_admin());
drop policy if exists ssgb_progress_insert_own on sixsigma.progress;
create policy ssgb_progress_insert_own on sixsigma.progress
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists ssgb_progress_update_own on sixsigma.progress;
create policy ssgb_progress_update_own on sixsigma.progress
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists ssgb_sessions_read_own_or_admin on sixsigma.study_sessions;
create policy ssgb_sessions_read_own_or_admin on sixsigma.study_sessions
for select to authenticated using (user_id = auth.uid() or sixsigma.is_admin());
drop policy if exists ssgb_sessions_insert_own on sixsigma.study_sessions;
create policy ssgb_sessions_insert_own on sixsigma.study_sessions
for insert to authenticated with check (user_id = auth.uid());

drop policy if exists ssgb_attempts_read_own_or_admin on sixsigma.question_attempts;
create policy ssgb_attempts_read_own_or_admin on sixsigma.question_attempts
for select to authenticated using (user_id = auth.uid() or sixsigma.is_admin());
drop policy if exists ssgb_attempts_insert_own on sixsigma.question_attempts;
create policy ssgb_attempts_insert_own on sixsigma.question_attempts
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists ssgb_attempts_update_own on sixsigma.question_attempts;
create policy ssgb_attempts_update_own on sixsigma.question_attempts
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists ssgb_wrong_read_own_or_admin on sixsigma.wrong_questions;
create policy ssgb_wrong_read_own_or_admin on sixsigma.wrong_questions
for select to authenticated using (user_id = auth.uid() or sixsigma.is_admin());
drop policy if exists ssgb_wrong_insert_own on sixsigma.wrong_questions;
create policy ssgb_wrong_insert_own on sixsigma.wrong_questions
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists ssgb_wrong_update_own on sixsigma.wrong_questions;
create policy ssgb_wrong_update_own on sixsigma.wrong_questions
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists ssgb_wrong_delete_own on sixsigma.wrong_questions;
create policy ssgb_wrong_delete_own on sixsigma.wrong_questions
for delete to authenticated using (user_id = auth.uid());

grant usage on schema sixsigma to authenticated;
grant execute on function sixsigma.is_admin() to authenticated;
grant select on sixsigma.admins to authenticated;
grant select, insert, update on sixsigma.profiles to authenticated;
grant select, insert, update on sixsigma.progress to authenticated;
grant select, insert on sixsigma.study_sessions to authenticated;
grant select, insert, update on sixsigma.question_attempts to authenticated;
grant select, insert, update, delete on sixsigma.wrong_questions to authenticated;

-- 管理者設定：先以本人電子郵件註冊並完成驗證，再將下方信箱替換成你的登入信箱後執行。
-- insert into sixsigma.admins(user_id)
-- select id from auth.users where lower(email) = lower('YOUR_EMAIL@example.com')
-- on conflict (user_id) do nothing;
-- 此管理者名單僅允許透過 Supabase SQL Editor 管理，前端沒有自行升權功能。
