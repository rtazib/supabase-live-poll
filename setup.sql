-- =====================================================================
-- Supabase Live Poll demo — setup.sql
-- Plak dit volledig in Supabase Dashboard → SQL Editor → Run
-- =====================================================================

-- 1. Tabel: één stem per gebruiker
create table public.votes (
  id         bigint generated always as identity primary key,
  user_id    uuid not null unique default auth.uid()
             references auth.users (id) on delete cascade,
  choice     text not null
             check (choice in ('supabase', 'firebase', 'springboot', 'unsure')),
  created_at timestamptz not null default now()
);

-- 2. Grants: de tabel bereikbaar maken voor de Data API
--    Nodig sinds mei 2026: nieuwe Supabase-projecten stellen tabellen
--    niet meer automatisch open. De grant opent de deur,
--    RLS (hieronder) beslist daarna per rij wat echt mag.
grant select, insert, update, delete on public.votes to anon, authenticated;

-- 3. Row Level Security aanzetten (zonder policies mag NIEMAND iets)
alter table public.votes enable row level security;

-- 4. Policies
-- Iedereen mag de resultaten lezen (nodig voor het presentatiescherm)
create policy "Everyone can read votes"
  on public.votes for select
  to anon, authenticated
  using (true);

-- Ingelogde gebruikers mogen enkel een stem toevoegen op hun EIGEN naam
create policy "Users insert own vote"
  on public.votes for insert
  to authenticated
  with check (auth.uid() = user_id);

-- Ingelogde gebruikers mogen enkel hun EIGEN stem wijzigen
create policy "Users update own vote"
  on public.votes for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Bewust GEEN delete-policy → niemand kan stemmen verwijderen via de API

-- 5. Realtime aanzetten voor deze tabel
alter publication supabase_realtime add table public.votes;

-- =====================================================================
-- Handig vóór je presentatie: alle stemmen resetten
-- (werkt in de SQL Editor omdat je daar als admin werkt, niet via de API)
--
--   truncate public.votes;
-- =====================================================================
