-- APP CANTIERI - Report collaboratori visibile anche agli altri soci (Roland), in sola lettura
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Aggiunge solo permessi di lettura: nessun dato cambia e chi poteva modificare resta lo stesso.

-- i pagamenti fatti ai collaboratori
drop policy if exists "pagamenti_persone_lettura_soci" on public.pagamenti_persone;
create policy "pagamenti_persone_lettura_soci" on public.pagamenti_persone
  for select to authenticated using (public.is_socio());

-- le tariffe orarie dei collaboratori (non quelle dei soci)
drop policy if exists "tariffe_lettura_soci" on public.tariffe;
create policy "tariffe_lettura_soci" on public.tariffe
  for select to authenticated using (
    public.is_socio()
    and exists (select 1 from public.profiles p where p.id = persona_id and p.ruolo <> 'socio')
  );

grant select on public.pagamenti_persone, public.tariffe to authenticated;

-- serve all'app per sapere che questo script è stato eseguito
create or replace function public.report_collab_ok() returns boolean
  language sql stable set search_path = public as $$ select public.is_socio() $$;
revoke all on function public.report_collab_ok() from public, anon;
grant execute on function public.report_collab_ok() to authenticated;

notify pgrst, 'reload schema';
