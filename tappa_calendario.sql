-- APP CANTIERI - Calendario (appuntamenti)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo una tabella nuova: i dati che ci sono già non cambiano.

create table if not exists public.appuntamenti (
  id uuid primary key default gen_random_uuid(),
  giorno date not null,
  ora_da time,
  ora_a time,
  titolo text not null,
  per_chi uuid references public.profiles(id) on delete set null,
  cantiere_id uuid references public.cantieri(id) on delete set null,
  rubrica_id uuid references public.rubrica(id) on delete set null,
  dove text,
  note text,
  google_id text,
  creato_da uuid default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists appuntamenti_giorno on public.appuntamenti (giorno);

alter table public.appuntamenti enable row level security;

drop policy if exists "appuntamenti_solo_soci" on public.appuntamenti;
create policy "appuntamenti_solo_soci" on public.appuntamenti
  for all to authenticated using (public.is_socio()) with check (public.is_socio());

grant select, insert, update, delete on public.appuntamenti to authenticated;
