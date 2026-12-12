-- APP CANTIERI - fatture di acquisto assegnate a una lavorazione del cantiere
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Aggiunge solo una colonna facoltativa: le fatture già caricate non cambiano.

alter table public.fatture_righe
  add column if not exists lavorazione_id uuid references public.lavorazioni(id) on delete set null;
