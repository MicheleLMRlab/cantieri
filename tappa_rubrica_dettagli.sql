-- APP CANTIERI - Rubrica: più informazioni sui contatti
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Aggiunge solo colonne nuove (tutte facoltative: dati della società, indirizzo, P.IVA, codice fiscale, codice SDI…): i contatti che ci sono già non cambiano.
-- L'email diventa facoltativa, così puoi salvare anche chi ha solo il telefono.

alter table public.rubrica add column if not exists azienda text;
alter table public.rubrica add column if not exists partita_iva text;
alter table public.rubrica add column if not exists cellulare text;
alter table public.rubrica add column if not exists indirizzo text;
alter table public.rubrica add column if not exists pec text;
alter table public.rubrica add column if not exists sito text;
alter table public.rubrica alter column email drop not null;
alter table public.rubrica add column if not exists codice_fiscale text;
alter table public.rubrica add column if not exists codice_sdi text;
alter table public.rubrica add column if not exists cap text;
alter table public.rubrica add column if not exists citta text;
alter table public.rubrica add column if not exists provincia text;
