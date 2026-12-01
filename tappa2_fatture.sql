-- APP CANTIERI - TAPPA 2: fatture di acquisto con ripartizione
-- Da incollare in una NUOVA query nel SQL Editor di Supabase ed eseguire una volta sola

create table public.fatture (
  id uuid primary key default gen_random_uuid(),
  fornitore text not null,
  numero text,
  data date not null default current_date,
  imponibile numeric not null,
  iva numeric not null default 0,
  file_path text,
  inserita_da uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table public.fatture_righe (
  id uuid primary key default gen_random_uuid(),
  fattura_id uuid not null references public.fatture(id) on delete cascade,
  cantiere_id uuid references public.cantieri(id),
  generale boolean not null default false,
  importo numeric not null
);

alter table public.fatture enable row level security;
alter table public.fatture_righe enable row level security;

create policy "fatture_solo_soci" on public.fatture
  for all to authenticated using (public.is_socio()) with check (public.is_socio());
create policy "fatture_righe_solo_soci" on public.fatture_righe
  for all to authenticated using (public.is_socio()) with check (public.is_socio());

grant select, insert, update, delete on public.fatture, public.fatture_righe to authenticated;

-- Cartella privata per i file delle fatture (solo soci)
insert into storage.buckets (id, name, public) values ('fatture', 'fatture', false)
on conflict (id) do nothing;

create policy "fatture_file_solo_soci" on storage.objects
  for all to authenticated
  using (bucket_id = 'fatture' and public.is_socio())
  with check (bucket_id = 'fatture' and public.is_socio());
