-- 工業工程管理個人化學習系統：Supabase 資料表與 Row Level Security
-- 請在 Supabase SQL Editor 執行。所有資料列僅允許登入者存取自己的 user_id。

create extension if not exists pgcrypto;

create table if not exists public.study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  mode text not null check (mode in ('practice','exam')),
  subject text not null,
  question_count integer not null check (question_count > 0),
  correct_count integer not null check (correct_count >= 0 and correct_count <= question_count),
  accuracy_pct numeric(5,2) not null check (accuracy_pct >= 0 and accuracy_pct <= 100),
  duration_seconds integer not null default 0 check (duration_seconds >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.question_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  session_id uuid not null references public.study_sessions(id) on delete cascade,
  question_id text not null,
  subject text not null,
  selected_answer text,
  correct_answer text not null,
  is_correct boolean not null,
  question_stem text not null,
  explanation text,
  created_at timestamptz not null default now()
);

create table if not exists public.wrong_questions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id text not null,
  subject text,
  question_stem text,
  correct_answer text,
  wrong_count integer not null default 1,
  review_count integer not null default 0,
  last_wrong_at timestamptz not null default now(),
  last_reviewed_at timestamptz,
  mastered_at timestamptz,
  unique(user_id, question_id)
);

create index if not exists study_sessions_user_created_idx on public.study_sessions(user_id, created_at desc);
create index if not exists question_attempts_user_created_idx on public.question_attempts(user_id, created_at desc);
create index if not exists question_attempts_user_subject_idx on public.question_attempts(user_id, subject);
create index if not exists wrong_questions_user_idx on public.wrong_questions(user_id, last_wrong_at desc);

alter table public.study_sessions enable row level security;
alter table public.question_attempts enable row level security;
alter table public.wrong_questions enable row level security;

drop policy if exists "Users manage own study sessions" on public.study_sessions;
create policy "Users manage own study sessions" on public.study_sessions
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users manage own question attempts" on public.question_attempts;
create policy "Users manage own question attempts" on public.question_attempts
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users manage own wrong questions" on public.wrong_questions;
create policy "Users manage own wrong questions" on public.wrong_questions
for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.study_sessions to authenticated;
grant select, insert, update, delete on public.question_attempts to authenticated;
grant select, insert, update, delete on public.wrong_questions to authenticated;
