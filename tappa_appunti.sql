-- APP CANTIERI - Appunti scritti a mano (iPad + Apple Pencil)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo una tabella nuova: i dati che ci sono già non cambiano.
-- Le immagini degli appunti vanno nella stessa cartella privata delle fatture (sottocartella "appunti").

create table if not exists public.appunti (
  id uuid primary key default gen_random_uuid(),
  cantiere_id uuid references public.cantieri(id) on delete set null,
  titolo text,
  autore text,
  sfondo text,
  tratti jsonb,
  file_path text,
  testo text,
  disegno text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists appunti_cantiere on public.appunti (cantiere_id);

alter table public.appunti enable row level security;

drop policy if exists "appunti_solo_soci" on public.appunti;
create policy "appunti_solo_soci" on public.appunti
  for all to authenticated using (public.is_socio()) with check (public.is_socio());

grant select, insert, update, delete on public.appunti to authenticated;
