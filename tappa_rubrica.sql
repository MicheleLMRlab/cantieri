-- APP CANTIERI - Rubrica (persone e fornitori a cui scrivi le mail dall'app)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo una tabella nuova: i dati che ci sono già non cambiano.

create table if not exists public.rubrica (
  id uuid primary key default gen_random_uuid(),
  nome text,
  email text not null unique,
  tipo text not null default 'Fornitore',
  telefono text,
  note text,
  ultimo_uso timestamptz,
  created_at timestamptz not null default now()
);

alter table public.rubrica enable row level security;

drop policy if exists "rubrica_solo_soci" on public.rubrica;
create policy "rubrica_solo_soci" on public.rubrica
  for all to authenticated using (public.is_socio()) with check (public.is_socio());

grant select, insert, update, delete on public.rubrica to authenticated;
