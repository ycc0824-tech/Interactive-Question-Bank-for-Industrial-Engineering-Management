-- 六標準差綠帶題庫專用資料表
-- 與工業工程管理既有 study_sessions / question_attempts / wrong_questions 完全分開。
-- 所有新資料表使用 ssgb_ 前綴；本檔不修改或刪除既有資料表。
create extension if not exists pgcrypto;

create table if not exists public.ssgb_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.ssgb_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists public.ssgb_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  answered_count integer not null default 0 check (answered_count >= 0),
  correct_count integer not null default 0 check (correct_count >= 0),
  wrong_count integer not null default 0 check (wrong_count >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.ssgb_study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  mode text not null check (mode in ('practice','exam','wrong_review','sync')),
  question_count integer not null default 0 check (question_count >= 0),
  correct_count integer not null default 0 check (correct_count >= 0),
  accuracy_pct numeric(5,2) not null default 0 check (accuracy_pct between 0 and 100),
  duration_seconds integer not null default 0 check (duration_seconds >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.ssgb_question_attempts (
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

create table if not exists public.ssgb_wrong_questions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id text not null,
  category text,
  wrong_count integer not null default 1,
  last_wrong_at timestamptz not null default now(),
  mastered_at timestamptz,
  unique(user_id, question_id)
);

create index if not exists ssgb_profiles_seen_idx on public.ssgb_profiles(last_seen_at desc);
create index if not exists ssgb_sessions_user_created_idx on public.ssgb_study_sessions(user_id, created_at desc);
create index if not exists ssgb_attempts_user_idx on public.ssgb_question_attempts(user_id, attempted_at desc);
create index if not exists ssgb_wrong_user_idx on public.ssgb_wrong_questions(user_id, last_wrong_at desc);

create or replace function public.ssgb_is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.ssgb_admins a where a.user_id = auth.uid()
  );
$$;

alter table public.ssgb_admins enable row level security;
alter table public.ssgb_profiles enable row level security;
alter table public.ssgb_progress enable row level security;
alter table public.ssgb_study_sessions enable row level security;
alter table public.ssgb_question_attempts enable row level security;
alter table public.ssgb_wrong_questions enable row level security;

drop policy if exists "ssgb_admins_read_self" on public.ssgb_admins;
create policy "ssgb_admins_read_self" on public.ssgb_admins
for select to authenticated using (user_id = auth.uid());

drop policy if exists "ssgb_profiles_read_own_or_admin" on public.ssgb_profiles;
create policy "ssgb_profiles_read_own_or_admin" on public.ssgb_profiles
for select to authenticated using (user_id = auth.uid() or public.ssgb_is_admin());
drop policy if exists "ssgb_profiles_insert_own" on public.ssgb_profiles;
create policy "ssgb_profiles_insert_own" on public.ssgb_profiles
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "ssgb_profiles_update_own" on public.ssgb_profiles;
create policy "ssgb_profiles_update_own" on public.ssgb_profiles
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "ssgb_progress_read_own_or_admin" on public.ssgb_progress;
create policy "ssgb_progress_read_own_or_admin" on public.ssgb_progress
for select to authenticated using (user_id = auth.uid() or public.ssgb_is_admin());
drop policy if exists "ssgb_progress_insert_own" on public.ssgb_progress;
create policy "ssgb_progress_insert_own" on public.ssgb_progress
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "ssgb_progress_update_own" on public.ssgb_progress;
create policy "ssgb_progress_update_own" on public.ssgb_progress
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "ssgb_sessions_read_own_or_admin" on public.ssgb_study_sessions;
create policy "ssgb_sessions_read_own_or_admin" on public.ssgb_study_sessions
for select to authenticated using (user_id = auth.uid() or public.ssgb_is_admin());
drop policy if exists "ssgb_sessions_insert_own" on public.ssgb_study_sessions;
create policy "ssgb_sessions_insert_own" on public.ssgb_study_sessions
for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "ssgb_attempts_read_own_or_admin" on public.ssgb_question_attempts;
create policy "ssgb_attempts_read_own_or_admin" on public.ssgb_question_attempts
for select to authenticated using (user_id = auth.uid() or public.ssgb_is_admin());
drop policy if exists "ssgb_attempts_insert_own" on public.ssgb_question_attempts;
create policy "ssgb_attempts_insert_own" on public.ssgb_question_attempts
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "ssgb_attempts_update_own" on public.ssgb_question_attempts;
create policy "ssgb_attempts_update_own" on public.ssgb_question_attempts
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "ssgb_wrong_read_own_or_admin" on public.ssgb_wrong_questions;
create policy "ssgb_wrong_read_own_or_admin" on public.ssgb_wrong_questions
for select to authenticated using (user_id = auth.uid() or public.ssgb_is_admin());
drop policy if exists "ssgb_wrong_insert_own" on public.ssgb_wrong_questions;
create policy "ssgb_wrong_insert_own" on public.ssgb_wrong_questions
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "ssgb_wrong_update_own" on public.ssgb_wrong_questions;
create policy "ssgb_wrong_update_own" on public.ssgb_wrong_questions
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "ssgb_wrong_delete_own" on public.ssgb_wrong_questions;
create policy "ssgb_wrong_delete_own" on public.ssgb_wrong_questions
for delete to authenticated using (user_id = auth.uid());

grant usage on schema public to authenticated;
grant select on public.ssgb_admins to authenticated;
grant select, insert, update on public.ssgb_profiles to authenticated;
grant select, insert, update on public.ssgb_progress to authenticated;
grant select, insert on public.ssgb_study_sessions to authenticated;
grant select, insert, update on public.ssgb_question_attempts to authenticated;
grant select, insert, update, delete on public.ssgb_wrong_questions to authenticated;

-- 管理者初始化（只執行一次）
-- 先在 Supabase Authentication > Users 建立你自己的帳號。
-- 再將下方 YOUR_AUTH_USER_UUID 替換為該帳號的 User UID，執行：
-- insert into public.ssgb_admins(user_id)
-- values ('YOUR_AUTH_USER_UUID')
-- on conflict (user_id) do nothing;
-- 請勿把管理者 UUID 交給前端；此管理者名單只能透過 SQL 管理。
