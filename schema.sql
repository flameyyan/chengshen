-- 成神之路 · Supabase 数据库初始化
-- 用法：Supabase 后台 → SQL Editor → New query → 粘贴整段 → Run。只需运行一次。

create table if not exists public.tasks (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title       text not null check (char_length(title) between 1 and 200),
  notes       text not null default '',
  date        date,                       -- 为空 = 未安排的待办
  start_time  text,                       -- 'HH:MM'，为空 = 全天
  end_time    text,
  category    text not null default 'work',
  priority    smallint not null default 2,
  done        boolean not null default false,
  created_at  bigint not null default (extract(epoch from now()) * 1000)::bigint,
  updated_at  bigint not null default (extract(epoch from now()) * 1000)::bigint
);

create index if not exists tasks_user_date_idx on public.tasks (user_id, date);

-- 行级权限：每个人只能看到、修改自己的事项
alter table public.tasks enable row level security;

drop policy if exists "own tasks: select" on public.tasks;
drop policy if exists "own tasks: insert" on public.tasks;
drop policy if exists "own tasks: update" on public.tasks;
drop policy if exists "own tasks: delete" on public.tasks;

create policy "own tasks: select" on public.tasks for select to authenticated using (user_id = auth.uid());
create policy "own tasks: insert" on public.tasks for insert to authenticated with check (user_id = auth.uid());
create policy "own tasks: update" on public.tasks for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own tasks: delete" on public.tasks for delete to authenticated using (user_id = auth.uid());

-- 实时同步：一台设备改了，另一台马上收到
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'tasks'
  ) then
    alter publication supabase_realtime add table public.tasks;
  end if;
end $$;

-- ---------------------------------------------------------------
-- 工作日志：每人每天一篇（2026-11 新增；旧项目单独运行这一段即可）
create table if not exists public.work_logs (
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  date        date not null,
  content     text not null default '' check (char_length(content) <= 20000),
  updated_at  bigint not null default (extract(epoch from now()) * 1000)::bigint,
  primary key (user_id, date)
);

alter table public.work_logs enable row level security;

drop policy if exists "own logs: select" on public.work_logs;
drop policy if exists "own logs: insert" on public.work_logs;
drop policy if exists "own logs: update" on public.work_logs;
drop policy if exists "own logs: delete" on public.work_logs;

create policy "own logs: select" on public.work_logs for select to authenticated using (user_id = auth.uid());
create policy "own logs: insert" on public.work_logs for insert to authenticated with check (user_id = auth.uid());
create policy "own logs: update" on public.work_logs for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own logs: delete" on public.work_logs for delete to authenticated using (user_id = auth.uid());

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'work_logs'
  ) then
    alter publication supabase_realtime add table public.work_logs;
  end if;
end $$;
