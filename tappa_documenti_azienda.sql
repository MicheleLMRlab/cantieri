-- APP CANTIERI - Documenti dell'azienda (non legati a un cantiere)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Permette di salvare documenti senza cantiere: i dati che ci sono già non cambiano.

alter table public.cantiere_documenti alter column cantiere_id drop not null;
