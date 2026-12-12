-- APP CANTIERI - Ordini pagati in anticipo (pulsante "Pagata in anticipo" nei Documenti)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Aggiunge solo due colonne facoltative: i dati che ci sono già non cambiano.

-- la fattura in attesa ricorda il bonifico già fatto, così quando arriva risulta pagata
alter table public.fatture_attese
  add column if not exists pagamento_id uuid references public.pagamenti(id) on delete set null;

-- la riga dei Documenti ricorda il bonifico, così il pulsante non si può premere due volte
alter table public.cantiere_documenti
  add column if not exists pagamento_id uuid references public.pagamenti(id) on delete set null;
