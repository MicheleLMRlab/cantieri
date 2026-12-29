-- APP CANTIERI - Copia dei documenti nel Google Drive
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo una tabella nuova: i dati che ci sono già non cambiano.
-- Serve a ricordare quali documenti sono già stati copiati nel Drive, e dove.

create table if not exists public.drive_copie (
  chiave text primary key,          -- d:<documento>, f:<fattura>:<cantiere>, o:<offerta>
  origine text not null,            -- file nell'app
  posto text not null,              -- cartella e nome nel Drive
  file_id text not null,            -- file nel Drive
  quando timestamptz not null default now()
);

alter table public.drive_copie enable row level security;

drop policy if exists "drive_copie_solo_soci" on public.drive_copie;
create policy "drive_copie_solo_soci" on public.drive_copie
  for all to authenticated using (public.is_socio()) with check (public.is_socio());

grant select, insert, update, delete on public.drive_copie to authenticated;
