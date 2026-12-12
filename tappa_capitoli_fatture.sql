-- APP CANTIERI - fatture di acquisto assegnate a un capitolo del preventivo
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Aggiunge solo una colonna facoltativa: le fatture già caricate non cambiano.

alter table public.fatture_righe
  add column if not exists capitolo text;
