-- V224 : même lecture publique filtrée que la V140, mais les dates saisies en français
-- (« 12 mars 1890 », « 12/03/1890 », « vers 1890 », « 1er mars 1890 ») sont reconnues.
-- À coller dans Supabase > SQL Editor puis « Run ». Ne modifie pas la sauvegarde privée.
begin;
create or replace function public.racines_public_tree140()
returns jsonb
language sql stable security definer
set search_path = ''
as $fn$
with src as (
  select payload::jsonb as d
  from public.racines_private_backup
  where owner_id::text = 'd9afa209-e686-403c-900f-74e7ad700003'
  limit 1
), people as (
  select v, ord,
    substring(v->>'birth' from '([0-9]{4})')::int as byear,
    substring(v->>'death' from '([0-9]{4})')::int as dyear
  from src cross join lateral jsonb_array_elements(d->'p') with ordinality as x(v,ord)
), checked as (
  select *, coalesce(byear between 1000 and extract(year from current_date)::int
    and v->>'birth' ~* '^(?:(?:ABT|CAL|EST|BEF|AFT|BET|AND|FROM|TO|JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC|JANV(?:IER)?|F[EÉé]V(?:R(?:IER)?)?|MARS|AVR(?:IL)?|MAI|JUIN|JUIL(?:LET)?|AO[UÛû]T|SEPT(?:EMBRE)?|OCT(?:OBRE)?|NOV(?:EMBRE)?|D[EÉé]C(?:EMBRE)?|VERS|ENV(?:IRON)?|AVANT|APR[EÈè]S|LE|ER|CA|~|[0-9]{1,4})[ ./~-]*)+$',false) as bok,
    coalesce(dyear between 1000 and extract(year from current_date)::int
    and (byear is null or dyear>=byear)
    and v->>'death' ~* '^(?:(?:ABT|CAL|EST|BEF|AFT|BET|AND|FROM|TO|JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC|JANV(?:IER)?|F[EÉé]V(?:R(?:IER)?)?|MARS|AVR(?:IL)?|MAI|JUIN|JUIL(?:LET)?|AO[UÛû]T|SEPT(?:EMBRE)?|OCT(?:OBRE)?|NOV(?:EMBRE)?|D[EÉé]C(?:EMBRE)?|VERS|ENV(?:IRON)?|AVANT|APR[EÈè]S|LE|ER|CA|~|[0-9]{1,4})[ ./~-]*)+$',false) as dok
  from people
), permitted as (
  select *, (bok and byear <= extract(year from current_date)::int-120)
    or (dok and v->>'dead'='true') as historical
  from checked
), persons as (
  select ord, v->>'id' as id, historical,
    jsonb_build_object('id',v->>'id','name',left(coalesce(v->>'name',''),250),
      'sex',case when v->>'sex' in ('M','F') then v->>'sex' else '' end,
      'birth',case when historical and bok then v->>'birth' else '' end,
      'death',case when historical and dok then v->>'death' else '' end,
      'dead',coalesce(historical and (dok or v->>'dead'='true'),false),
      'place',case when historical then left(coalesce(v->>'place',''),250) else '' end,
      'deathplace',case when historical then left(coalesce(v->>'deathplace',''),250) else '' end,
      'job',case when historical then left(coalesce(v->>'job',''),250) else '' end
    ) as obj
  from permitted where v->>'id' ~ '^@[A-Za-z0-9_-]+@$'
), families as (
  select v, ord, v->>'id' as id
  from src cross join lateral jsonb_array_elements(d->'f') with ordinality as x(v,ord)
  where v->>'id' ~ '^@[A-Za-z0-9_-]+@$'
), links as (
  select id,ord,
    jsonb_build_object('id',id,'parents',coalesce((select jsonb_agg(a order by n)
      from jsonb_array_elements_text(v->'parents') with ordinality as t(a,n)
      where exists(select 1 from persons p where p.id=a)),'[]'::jsonb),
      'children',coalesce((select jsonb_agg(a order by n)
      from jsonb_array_elements_text(v->'children') with ordinality as t(a,n)
      where exists(select 1 from persons p where p.id=a)),'[]'::jsonb)) as obj,
    (jsonb_array_length(v->'parents')=2 and not exists(
      select 1 from jsonb_array_elements_text(v->'parents') as t(a)
      where not exists(select 1 from persons p where p.id=a and p.historical))) as allow_union
  from families
), raw_blocks as (
  select substring(b from '^(@[A-Za-z0-9_-]+@) FAM') as id,
         substring(b from '(?m)^1 MARR[^\n]*\n2 DATE ([^\r\n]+)') as dt
  from src cross join lateral regexp_split_to_table(d->>'raw','(?m)^0 ') as t(b)
  where b ~ '^@[A-Za-z0-9_-]+@ FAM'
), unions as (
  select distinct on (l.id) l.id, b.dt
  from links l join raw_blocks b on b.id=l.id
  where l.allow_union and b.dt ~* '^(?:(?:ABT|CAL|EST|BEF|AFT|BET|AND|FROM|TO|JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC|JANV(?:IER)?|F[EÉé]V(?:R(?:IER)?)?|MARS|AVR(?:IL)?|MAI|JUIN|JUIL(?:LET)?|AO[UÛû]T|SEPT(?:EMBRE)?|OCT(?:OBRE)?|NOV(?:EMBRE)?|D[EÉé]C(?:EMBRE)?|VERS|ENV(?:IRON)?|AVANT|APR[EÈè]S|LE|ER|CA|~|[0-9]{1,4})[ ./~-]*)+$'
  and substring(b.dt from '([0-9]{4})')::int between 1000 and extract(year from current_date)::int
  order by l.id,b.dt
)
select case when not exists(select 1 from src) then null else jsonb_build_object(
 'p',coalesce((select jsonb_agg(obj order by ord) from persons),'[]'::jsonb),
 'f',coalesce((select jsonb_agg(obj order by ord) from links),'[]'::jsonb),
 'marriages',coalesce((select jsonb_object_agg(id,dt) from unions),'{}'::jsonb)
) end;
$fn$;
revoke all on function public.racines_public_tree140() from public, anon, authenticated;
grant execute on function public.racines_public_tree140() to anon, authenticated;
-- Contrôle sans afficher de données nominatives.
select jsonb_array_length(public.racines_public_tree140()->'p') as personnes_publiques,
       jsonb_array_length(public.racines_public_tree140()->'f') as familles_publiques,
       has_table_privilege('anon','public.racines_private_backup','SELECT') as lecture_privee_anonyme;
commit;
