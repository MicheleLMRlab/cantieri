-- APP CANTIERI - Archivio password dei siti (solo soci)
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola.
-- Crea solo cose nuove: i dati che ci sono già non cambiano.
-- La password vera non sta nella tabella: sta cifrata nel Vault di Supabase, e si legge solo con pw_mostra().
-- Serve un accesso con password fatto da meno di 15 minuti: la pagina la richiede ogni volta che si apre.

create extension if not exists supabase_vault with schema vault;

create table if not exists public.password_siti (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  sito text,
  utente text,
  condivisa boolean not null default false,
  segreto_id uuid not null,
  creato_da uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- socio attivo che ha appena riscritto la sua password
create or replace function public.pw_ok() returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce(public.is_socio(), false)
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.attivo is not false)
    and exists (
      select 1 from jsonb_array_elements(coalesce(auth.jwt() -> 'amr', '[]'::jsonb)) a
      where a ->> 'method' = 'password'
        and (a ->> 'timestamp')::numeric > extract(epoch from now()) - 900
    );
$$;

alter table public.password_siti enable row level security;

drop policy if exists "password_siti_lettura" on public.password_siti;
create policy "password_siti_lettura" on public.password_siti
  for select to authenticated
  using ((condivisa or creato_da = auth.uid()) and public.pw_ok());

-- dall'app si legge soltanto l'elenco: per scrivere si passa dalle funzioni qui sotto
revoke all on public.password_siti from anon, authenticated;
grant select on public.password_siti to authenticated;

create or replace function public.pw_salva(p_id uuid, p_nome text, p_sito text, p_utente text, p_password text, p_condivisa boolean)
returns uuid language plpgsql security definer set search_path = '' as $$
declare r public.password_siti; v_id uuid;
begin
  if not public.pw_ok() then raise exception 'RIAPRI'; end if;
  if coalesce(trim(p_nome), '') = '' then raise exception 'Scrivi il nome del sito.'; end if;
  if p_id is null then
    if coalesce(p_password, '') = '' then raise exception 'Scrivi la password.'; end if;
    insert into public.password_siti (nome, sito, utente, condivisa, segreto_id, creato_da)
    values (trim(p_nome), nullif(trim(p_sito), ''), nullif(trim(p_utente), ''), coalesce(p_condivisa, false), vault.create_secret(p_password), auth.uid())
    returning id into v_id;
    return v_id;
  end if;
  select * into r from public.password_siti where id = p_id and (condivisa or creato_da = auth.uid()) for update;
  if not found then raise exception 'Password non trovata.'; end if;
  if coalesce(p_password, '') <> '' then perform vault.update_secret(r.segreto_id, p_password); end if;
  update public.password_siti set
    nome = trim(p_nome), sito = nullif(trim(p_sito), ''), utente = nullif(trim(p_utente), ''),
    -- solo chi l'ha creata decide se è personale o condivisa
    condivisa = case when r.creato_da = auth.uid() then coalesce(p_condivisa, r.condivisa) else r.condivisa end,
    updated_at = now()
  where id = p_id;
  return p_id;
end $$;

create or replace function public.pw_mostra(p_id uuid)
returns text language plpgsql security definer set search_path = '' as $$
declare v text;
begin
  if not public.pw_ok() then raise exception 'RIAPRI'; end if;
  select s.decrypted_secret into v
  from public.password_siti p join vault.decrypted_secrets s on s.id = p.segreto_id
  where p.id = p_id and (p.condivisa or p.creato_da = auth.uid());
  if not found then raise exception 'Password non trovata.'; end if;
  return v;
end $$;

create or replace function public.pw_elimina(p_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare r public.password_siti;
begin
  if not public.pw_ok() then raise exception 'RIAPRI'; end if;
  select * into r from public.password_siti where id = p_id and (condivisa or creato_da = auth.uid());
  if not found then raise exception 'Password non trovata.'; end if;
  -- una condivisa la toglie chi l'ha creata, oppure un altro socio se quella persona non ha più l'accesso
  if r.creato_da <> auth.uid() and exists (select 1 from public.profiles p where p.id = r.creato_da and p.attivo is not false) then
    raise exception 'Può eliminarla solo chi l''ha creata.';
  end if;
  delete from public.password_siti where id = p_id;
  delete from vault.secrets where id = r.segreto_id;
end $$;

revoke all on function public.pw_ok() from public, anon;
revoke all on function public.pw_salva(uuid, text, text, text, text, boolean) from public, anon;
revoke all on function public.pw_mostra(uuid) from public, anon;
revoke all on function public.pw_elimina(uuid) from public, anon;
grant execute on function public.pw_ok() to authenticated;
grant execute on function public.pw_salva(uuid, text, text, text, text, boolean) to authenticated;
grant execute on function public.pw_mostra(uuid) to authenticated;
grant execute on function public.pw_elimina(uuid) to authenticated;

notify pgrst, 'reload schema';
