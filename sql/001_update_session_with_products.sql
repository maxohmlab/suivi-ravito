-- Suivi Ravito — migration 001 (pour V2.13.2)
-- Modification atomique d'une séance : mise à jour de la séance + remplacement
-- de ses produits dans une seule transaction. Si une étape échoue, rien n'est modifié.
--
-- Remplace, côté application, la séquence update(sessions) → delete(session_products)
-- → insert(session_products), qui pouvait laisser une séance sans produits.
--
-- Sécurité :
--   * SECURITY INVOKER : la fonction s'exécute avec les droits de l'utilisateur
--     connecté, donc les politiques RLS existantes s'appliquent.
--   * Vérifie explicitement que la séance appartient à l'utilisateur et que son
--     plan est actif (les plans archivés sont en lecture seule).
--   * Vérifie que chaque produit est visible par l'utilisateur (produit personnel
--     ou produit de référence) : la contrainte de clé étrangère seule ne le garantit pas.
--
-- Les types des colonnes sont repris des tables (%TYPE, jsonb_populate_record*),
-- aucune hypothèse sur uuid/numeric n'est faite ici.
--
-- Migration additive : elle crée une fonction, elle ne modifie ni tables ni données.
-- Retour arrière : drop function public.update_session_with_products;

create or replace function public.update_session_with_products(
  p_session_id public.sessions.id%type,
  p_session    jsonb,
  p_products   jsonb
)
returns void
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_session public.sessions;
begin
  if auth.uid() is null then
    raise exception 'Utilisateur non authentifié.' using errcode = '28000';
  end if;

  if p_products is null or jsonb_typeof(p_products) <> 'array' then
    raise exception 'La liste des produits doit être un tableau JSON.' using errcode = '22023';
  end if;

  -- La séance doit appartenir à l'utilisateur et être rattachée au plan actif.
  -- FOR UPDATE verrouille la ligne pendant la transaction.
  perform 1
    from public.sessions s
    join public.plans p on p.id = s.plan_id
   where s.id = p_session_id
     and s.user_id = auth.uid()
     and p.status = 'active'
     for update of s;
  if not found then
    raise exception 'Séance introuvable, ou rattachée à un plan archivé.' using errcode = 'P0002';
  end if;

  -- Chaque produit doit être visible par l'utilisateur (RLS de products).
  if exists (
    select 1
      from jsonb_populate_recordset(null::public.session_products, p_products) x
     where x.product_id is null
        or not exists (select 1 from public.products pr where pr.id = x.product_id)
  ) then
    raise exception 'Produit inconnu ou inaccessible dans la séance.' using errcode = '23503';
  end if;

  v_session := jsonb_populate_record(null::public.sessions, p_session);

  update public.sessions
     set session_date             = v_session.session_date,
         duration_minutes         = v_session.duration_minutes,
         target_cho_per_hour      = v_session.target_cho_per_hour,
         actual_cho_per_hour      = v_session.actual_cho_per_hour,
         actual_sodium_per_hour   = v_session.actual_sodium_per_hour,
         actual_caffeine_per_hour = v_session.actual_caffeine_per_hour,
         status                   = v_session.status,
         week                     = v_session.week,
         type                     = v_session.type,
         notes                    = v_session.notes
   where id = p_session_id
     and user_id = auth.uid();

  delete from public.session_products
   where session_id = p_session_id;

  insert into public.session_products (session_id, product_id, planned_quantity, actual_quantity)
  select p_session_id, x.product_id, x.planned_quantity, x.actual_quantity
    from jsonb_populate_recordset(null::public.session_products, p_products) x;
end;
$$;

-- Seuls les utilisateurs connectés peuvent appeler la fonction.
revoke execute on function public.update_session_with_products from public, anon;
grant  execute on function public.update_session_with_products to authenticated;
