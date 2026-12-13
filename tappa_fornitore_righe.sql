-- Gestionale LMRlab: colonna Fornitore nelle righe dei preventivi (facoltativa)
alter table public.prev_righe add column if not exists fornitore text;
