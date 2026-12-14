-- APP CANTIERI - Fatture che arrivano da sole dalla mail di TeamSystem
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo una tabella nuova ("fatture da controllare"): le fatture registrate non cambiano.
-- Le fatture qui dentro NON compaiono in Scadenziario, cantieri, Riepilogo e mail delle scadenze
-- finché Michele non le controlla e preme "Salva fattura".
-- Usa la stessa parola segreta delle mail delle scadenze (tabella avvisi_segreto): serve averla già creata.

create table if not exists public.fatture_in_arrivo (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  mail_id text not null,
  mail_data timestamptz,
  mittente text,
  oggetto text,
  file_nome text not null,
  file_b64 text,
  stato text not null default 'da_controllare',   -- da_controllare / registrata / scartata
  fattura_id uuid,
  unique (mail_id, file_nome)
);

alter table public.fatture_in_arrivo enable row level security;
drop policy if exists "arrivo_solo_soci" on public.fatture_in_arrivo;
create policy "arrivo_solo_soci" on public.fatture_in_arrivo
  for all to authenticated using (public.is_socio()) with check (public.is_socio());
grant select, insert, update, delete on public.fatture_in_arrivo to authenticated;

-- lo script Google aggiunge una fattura arrivata per mail (solo se conosce la parola segreta)
create or replace function public.arrivo_aggiungi(k text, mail_id text, mail_data timestamptz, mittente text,
  oggetto text, file_nome text, file_b64 text)
returns boolean language plpgsql security definer set search_path = public as $$
declare n int;
begin
  if not exists (select 1 from avvisi_segreto s where s.k = arrivo_aggiungi.k) then
    raise exception 'non autorizzato';
  end if;
  insert into fatture_in_arrivo (mail_id, mail_data, mittente, oggetto, file_nome, file_b64)
  values (arrivo_aggiungi.mail_id, arrivo_aggiungi.mail_data, arrivo_aggiungi.mittente,
          arrivo_aggiungi.oggetto, arrivo_aggiungi.file_nome, arrivo_aggiungi.file_b64)
  on conflict do nothing;
  get diagnostics n = row_count;
  return n > 0;
end $$;

revoke all on function public.arrivo_aggiungi(text, text, timestamptz, text, text, text, text) from public;
grant execute on function public.arrivo_aggiungi(text, text, timestamptz, text, text, text, text) to anon, authenticated;
