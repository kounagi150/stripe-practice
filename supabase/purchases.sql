create table public.purchases (
  user_id uuid primary key references auth.users on delete cascade,
  stripe_session_id text not null unique,
  amount integer not null,
  currency text not null,
  created_at timestamptz not null default now()
);

alter table public.purchases enable row level security;

-- ログインした人は、自分の購入記録だけ読める
create policy "自分の購入記録を読む" on public.purchases
  for select to authenticated using ((select auth.uid()) = user_id);

grant select on table public.purchases to authenticated;

-- 書き込みはWebhook（SupabaseのSecret key）だけが行う
grant select, insert, update on table public.purchases to service_role;

-- 追加されたことを、Realtimeでブラウザに知らせる
alter publication supabase_realtime add table public.purchases;
