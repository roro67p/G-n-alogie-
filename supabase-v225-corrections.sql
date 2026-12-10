-- V225 : corrections ponctuelles de l'arbre privé (à exécuter UNE fois dans Supabase > SQL Editor).
-- Avant : vérifie que le site affiche « Synchronisé » et ferme les onglets du site.
-- 1. Copie de sécurité de l'arbre (dans le schéma privé racines_archives, inaccessible aux visiteurs).
-- 2. Noms à l'envers : « GADEN Marguerite » -> « Marguerite GADEN »,
--    « DUVERNEY-GUICHARD Jean Louis » -> « Jean Louis DUVERNEY-GUICHARD ».
-- 3. « Femme Jeanne RONGER » : sexe corrigé en féminin.
-- 4. Toute personne née il y a plus de 120 ans et notée « vivante » passe en « décédée ».
begin;

create table if not exists racines_archives.avant_corrections225 as
  select now() as copie_le, * from public.racines_private_backup
  where owner_id::text = 'd9afa209-e686-403c-900f-74e7ad700003';
revoke all on racines_archives.avant_corrections225 from public, anon, authenticated;

update public.racines_private_backup b
set payload = jsonb_set(b.payload::jsonb, '{p}', (
      select jsonb_agg(
        case
          when e->>'id' = '@I034aa874-c415-4618-8fe7-4ddabfef0538@' and e->>'name' = 'GADEN Marguerite'
            then e || '{"name":"Marguerite GADEN","surname":"GADEN"}'::jsonb
          when e->>'id' = '@Id199a4af-9de7-4999-87eb-d3489ee1daa8@' and e->>'name' = 'DUVERNEY-GUICHARD Jean Louis'
            then e || '{"name":"Jean Louis DUVERNEY-GUICHARD","surname":"DUVERNEY-GUICHARD"}'::jsonb
          else e
        end
        || case when e->>'id' = '@I2911863889@' then '{"sex":"F"}'::jsonb else '{}'::jsonb end
        || case when coalesce(e->>'dead','false') <> 'true'
                 and substring(e->>'birth' from '([0-9]{4})')::int <= extract(year from current_date)::int - 120
                then '{"dead":true}'::jsonb else '{}'::jsonb end
        order by ord)
      from jsonb_array_elements(b.payload::jsonb->'p') with ordinality as x(e, ord))),
    revision = gen_random_uuid(),
    updated_at = now()
where b.owner_id::text = 'd9afa209-e686-403c-900f-74e7ad700003';

commit;

-- Contrôle : doit afficher 0 personne ancienne encore « vivante » et les noms corrigés.
select
  (select count(*) from jsonb_array_elements(payload::jsonb->'p') e
     where coalesce(e->>'dead','false') <> 'true'
       and substring(e->>'birth' from '([0-9]{4})')::int <= extract(year from current_date)::int - 120) as anciens_encore_vivants,
  (select string_agg(e->>'name' || ' (' || coalesce(nullif(e->>'sex',''),'?') || ')', ' · ')
     from jsonb_array_elements(payload::jsonb->'p') e
     where e->>'id' in ('@I034aa874-c415-4618-8fe7-4ddabfef0538@','@Id199a4af-9de7-4999-87eb-d3489ee1daa8@','@I2911863889@')) as fiches_corrigees
from public.racines_private_backup
where owner_id::text = 'd9afa209-e686-403c-900f-74e7ad700003';
