BEGIN;
GRANT USAGE ON SCHEMA racines_archives TO authenticated;
GRANT SELECT ON racines_archives.daily_backups TO authenticated;
DROP POLICY IF EXISTS archives_owner142 ON racines_archives.daily_backups;
CREATE POLICY archives_owner142 ON racines_archives.daily_backups
FOR SELECT TO authenticated
USING (owner_id = (SELECT auth.uid()) AND (SELECT auth.uid()) = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid);
CREATE OR REPLACE FUNCTION public.racines_archives142(p_date date DEFAULT NULL)
RETURNS jsonb LANGUAGE sql STABLE SECURITY INVOKER SET search_path = ''
AS $fn$
SELECT CASE WHEN p_date IS NULL THEN
  COALESCE((SELECT jsonb_agg(jsonb_build_object('date',backup_date,'people',jsonb_array_length(payload->'p'),'families',jsonb_array_length(payload->'f')) ORDER BY backup_date DESC)
  FROM racines_archives.daily_backups WHERE owner_id=(SELECT auth.uid())), '[]'::jsonb)
ELSE (SELECT payload FROM racines_archives.daily_backups WHERE owner_id=(SELECT auth.uid()) AND backup_date=p_date) END;
$fn$;
REVOKE ALL ON FUNCTION public.racines_archives142(date) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.racines_archives142(date) TO authenticated;
COMMIT;
SELECT count(*) AS archives,
 has_function_privilege('anon','public.racines_archives142(date)','EXECUTE') AS acces_anonyme,
 has_table_privilege('anon','racines_archives.daily_backups','SELECT') AS lecture_anonyme
FROM racines_archives.daily_backups;