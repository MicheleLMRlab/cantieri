-- APP CANTIERI - Documenti e ordini del cantiere
-- (richieste di preventivo, preventivi dei fornitori, ordini, conferme d'ordine, appunti)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo una tabella nuova: i dati che ci sono già non cambiano.
-- I file allegati vanno nella stessa cartella privata delle fatture (sottocartella "documenti").

create table if not exists public.cantiere_documenti (
  id uuid primary key default gen_random_uuid(),
  cantiere_id uuid not null references public.cantieri(id) on delete cascade,
  data date not null default current_date,
  fornitore text,
  tipo text not null default 'Appunto',
  importo numeric,
  stato text,
  nota text,
  file_path text,
  file_nome text,
  created_at timestamptz not null default now()
);

create index if not exists cantiere_documenti_cantiere on public.cantiere_documenti (cantiere_id);

alter table public.cantiere_documenti enable row level security;

drop policy if exists "documenti_solo_soci" on public.cantiere_documenti;
create policy "documenti_solo_soci" on public.cantiere_documenti
  for all to authenticated using (public.is_socio()) with check (public.is_socio());

grant select, insert, update, delete on public.cantiere_documenti to authenticated;
