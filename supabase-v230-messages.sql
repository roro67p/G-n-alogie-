-- V230 : boîte de messages du formulaire « Écrire à l'auteur ».
-- À coller dans Supabase > SQL Editor puis « Run » (une seule fois ; le relancer ne casse rien).
-- Les visiteurs peuvent seulement ENVOYER un message ; seul le compte propriétaire peut les LIRE,
-- les marquer comme lus ou les supprimer. Ne touche pas à l'arbre.
begin;

create table if not exists public.racines_messages (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name text not null check (char_length(btrim(name)) between 1 and 80),
  email text not null check (char_length(email) between 3 and 120 and email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
  message text not null check (char_length(btrim(message)) between 5 and 3000),
  person_id text check (person_id is null or char_length(person_id) <= 80),
  person_name text check (person_name is null or char_length(person_name) <= 160),
  kind text not null default 'contact' check (kind in ('contact', 'erreur', 'document')),
  status text not null default 'new' check (status in ('new', 'read'))
);

alter table public.racines_messages enable row level security;

revoke all on table public.racines_messages from public, anon, authenticated;
grant insert (name, email, message, person_id, person_name, kind) on table public.racines_messages to anon, authenticated;
grant select, delete on table public.racines_messages to authenticated;
grant update (status) on table public.racines_messages to authenticated;

drop policy if exists racines_messages_insert on public.racines_messages;
create policy racines_messages_insert on public.racines_messages
  for insert to anon, authenticated with check (status = 'new');

drop policy if exists racines_messages_owner_read on public.racines_messages;
create policy racines_messages_owner_read on public.racines_messages
  for select to authenticated using (auth.uid() = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid);

drop policy if exists racines_messages_owner_update on public.racines_messages;
create policy racines_messages_owner_update on public.racines_messages
  for update to authenticated using (auth.uid() = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid)
  with check (auth.uid() = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid);

drop policy if exists racines_messages_owner_delete on public.racines_messages;
create policy racines_messages_owner_delete on public.racines_messages
  for delete to authenticated using (auth.uid() = 'd9afa209-e686-403c-900f-74e7ad700003'::uuid);

-- Anti-spam : 30 messages par heure au maximum pour tout le site.
create or replace function public.racines_messages_limit()
returns trigger language plpgsql security definer set search_path = '' as $fn$
begin
  if (select count(*) from public.racines_messages where created_at > now() - interval '1 hour') >= 30 then
    raise exception 'Trop de messages, réessayez plus tard.';
  end if;
  return new;
end;
$fn$;
revoke all on function public.racines_messages_limit() from public, anon, authenticated;

drop trigger if exists racines_messages_limit on public.racines_messages;
create trigger racines_messages_limit before insert on public.racines_messages
  for each row execute function public.racines_messages_limit();

commit;

-- Contrôle : doit afficher true, false, false.
select
  has_column_privilege('anon', 'public.racines_messages', 'message', 'INSERT') as visiteurs_peuvent_ecrire,
  has_table_privilege('anon', 'public.racines_messages', 'SELECT') as visiteurs_peuvent_lire,
  has_table_privilege('anon', 'public.racines_messages', 'DELETE') as visiteurs_peuvent_supprimer;
