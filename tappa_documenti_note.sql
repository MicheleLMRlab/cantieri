-- APP CANTIERI - Documenti: colonna "Descrizione" separata dalle "Note"
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Aggiunge la colonna descrizione e ci sposta quello che finora era scritto nella colonna Descrizione.

alter table public.cantiere_documenti add column if not exists descrizione text;

update public.cantiere_documenti
   set descrizione = nota, nota = null
 where descrizione is null and nota is not null;
