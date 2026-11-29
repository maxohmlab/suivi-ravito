-- Suivi Ravito — migration 002 (pour V2.13.3)
-- Création atomique d'un plan : archivage du plan actif, création du nouveau plan
-- actif et mise à jour du profil dans une seule transaction.
-- Si une étape échoue, rien n'est modifié : ni plan en trop, ni compte sans plan actif.
--
-- Sécurité :
--   * SECURITY INVOKER : les politiques RLS existantes s'appliquent.
--   * p_current_plan_id doit être le plan actif de l'utilisateur. Un second appel
--     (double clic, autre onglet resté ouvert) est donc refusé.
--   * L'index unique plans_one_active_per_user garantit un seul plan actif.
--
-- Migration additive : elle crée une fonction, elle ne modifie ni tables ni données.
-- Retour arrière : drop function public.create_next_plan;

create or replace function public.create_next_plan(
  p_current_plan_id public.plans.id%type,
  p_name            public.plans.name%type,
  p_race_name       public.plans.race_name%type default null,
  p_race_date       public.plans.race_date%type default null
)
returns public.plans
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_name      text := btrim(coalesce(p_name, ''));
  v_race_name text := nullif(btrim(coalesce(p_race_name, '')), '');
  v_plan      public.plans;
begin
  if auth.uid() is null then
    raise exception 'Utilisateur non authentifié.' using errcode = '28000';
  end if;

  if v_name = '' then
    raise exception 'Le nom du plan est obligatoire.' using errcode = '22023';
  end if;

  -- Verrouille le plan actif. Un appel concurrent attend, puis ne le trouve plus actif.
  perform 1
    from public.plans
   where id = p_current_plan_id
     and user_id = auth.uid()
     and status = 'active'
     for update;
  if not found then
    raise exception 'Le plan à clôturer n''est plus le plan actif. Recharge la page.' using errcode = 'P0002';
  end if;

  -- L'ancien plan d'abord : l'index unique n'autorise qu'un seul plan actif.
  update public.plans
     set status = 'archived',
         archived_at = now()
   where id = p_current_plan_id
     and user_id = auth.uid();

  insert into public.plans (user_id, name, race_name, race_date, status)
  values (auth.uid(), v_name, v_race_name, p_race_date, 'active')
  returning * into v_plan;

  -- Le profil reflète le plan actif (il existe toujours : créé à la première connexion).
  update public.profiles
     set plan_name = v_name,
         race_name = v_race_name,
         race_date = p_race_date
   where id = auth.uid();

  return v_plan;
end;
$$;

-- Seuls les utilisateurs connectés peuvent appeler la fonction.
revoke execute on function public.create_next_plan from public, anon;
grant  execute on function public.create_next_plan to authenticated;
