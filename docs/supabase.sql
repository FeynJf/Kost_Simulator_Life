-- Jalankan di Supabase > SQL Editor (gratis). Lalu isi Assets/Resources/online_config.json
create table if not exists public.kosts (
  id text primary key,
  data text not null,
  updated_at timestamptz default now()
);
alter table public.kosts enable row level security;
create policy "kosts_read"   on public.kosts for select using (true);
create policy "kosts_insert" on public.kosts for insert with check (true);
create policy "kosts_update" on public.kosts for update using (true);
