-- 오늘의 운동 뽑기: Supabase 스키마
create table if not exists public.pulls (
  id         bigint generated always as identity primary key,
  item       text not null check (char_length(item) <= 20),
  rarity     text not null check (rarity in ('N','R','SR','SSR')),
  created_at timestamptz not null default now()
);

alter table public.pulls enable row level security;

-- anon 역할에 추가(insert) 권한만 부여 (RLS 정책과 함께 필요)
grant usage on schema public to anon;
grant insert on public.pulls to anon;

-- 누구나 기록 추가만 가능 (읽기는 아래 집계 함수로만)
drop policy if exists "anon can insert pulls" on public.pulls;
create policy "anon can insert pulls" on public.pulls
  for insert to anon with check (true);

-- 운동별 뽑힌 횟수 집계 (개별 행은 노출하지 않음)
create or replace function public.pull_stats()
returns table(item text, cnt bigint)
language sql security definer set search_path = public as $$
  select item, count(*) as cnt from public.pulls group by item order by cnt desc;
$$;

revoke all on function public.pull_stats() from public;
grant execute on function public.pull_stats() to anon;
