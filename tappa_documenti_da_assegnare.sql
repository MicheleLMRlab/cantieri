-- Documenti: gruppo "Da assegnare" (mail e preventivi a clienti che non hanno ancora un cantiere)
-- Da eseguire UNA volta in Supabase > SQL Editor.
alter table cantiere_documenti add column if not exists da_assegnare boolean not null default false;

-- Le mail e i preventivi già salvati senza cantiere passano in "Da assegnare".
-- In "Azienda" restano contratti, permessi, disegni, foto, appunti e altri documenti della società.
update cantiere_documenti
   set da_assegnare = true
 where cantiere_id is null
   and (tipo in ('Preventivo al cliente','Richiesta preventivo','Preventivo fornitore','Ordine','Conferma d''ordine')
        or file_path ilike '%.eml');
