-- V231 : pièces jointes du formulaire de contact (photos, PDF).
-- À coller dans Supabase > SQL Editor puis « Run », APRÈS supabase-v230-messages.sql.
-- Les visiteurs peuvent seulement DÉPOSER un fichier (10 Mo max, photo ou PDF) ;
-- personne d'autre que le compte propriétaire ne peut les voir, les lister ou les supprimer.
begin;

-- 1. Colonne « files » dans les messages (3 fichiers au plus).
alter table public.racines_messages add column if not exists files jsonb;
alter table public.racines_messages drop constraint if exists racines_messages_files_check;
alter table public.racines_messages add constraint racines_messages_files_check
  check (files is null or (jsonb_typeof(files) = 'array' and jsonb_array_length(files) <= 3 and octet_length(files::text) <= 3000));
grant insert (files) on table public.racines_messages to anon, authenticated;

-- 2. Espace de stockage privé.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('racines-documents', 'racines-documents', false, 10485760,
        array['image/jpeg', 'image/png', 'image/webp', 'image/heic', 'image/heif', 'image/gif', 'application/pdf'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

-- 3. Anti-abus : 40 fichiers par heure au maximum pour tout le site.
create or replace function public.racines_documents_recent()
returns bigint language sql stable security definer set search_path = '' as $fn$
  select count(*) from storage.objects
  where bucket_id = 'racines-documents' and created_at > now() - interval '1 hour';
$fn$;
revoke all on function public.racines_documents_recent() from public;
grant execute on function public.racines_documents_recent() to anon, authenticated;

-- 4. Règles d'accès.
drop policy if exists racines_documents_depot on storage.objects;
create policy racines_documents_depot on storage.objects
  for insert to anon, authenticated
  with check (
    bucket_id = 'racines-documents'
    and name like 'inbox/%'
    and public.racines_documents_recent() < 40
  );

drop policy if exists racines_documents_lecture on storage.objects;
create policy racines_documents_lecture on storage.objects
  for select to authenticated
  using (bucket_id = 'racines-documents' and auth.uid() = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid);

drop policy if exists racines_documents_suppression on storage.objects;
create policy racines_documents_suppression on storage.objects
  for delete to authenticated
  using (bucket_id = 'racines-documents' and auth.uid() = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid);

commit;

-- Contrôle : doit afficher false, 10485760, true.
select public as dossier_public, file_size_limit as taille_max_octets,
       has_column_privilege('anon', 'public.racines_messages', 'files', 'INSERT') as visiteurs_peuvent_joindre
from storage.buckets where id = 'racines-documents';
