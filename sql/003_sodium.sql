-- Suivi Ravito — migration 003 (pour V2.14)
-- Objectif sodium personnalisé :
--   1. profil de sudation dans profiles (taux de sudation, concentration en sodium
--      de la sueur, part à compenser) ;
--   2. conditions de la séance (frais / tempéré / chaud) dans sessions ;
--   3. update_session_with_products enregistre aussi target_sodium_per_hour et
--      conditions. Sans ce point, modifier une séance effacerait son objectif sodium.
--
-- La colonne sessions.target_sodium_per_hour existe déjà (vide sur toutes les séances) :
-- elle n'est pas modifiée.
--
-- Migration additive : ajout de colonnes facultatives (NULL par défaut) et remplacement
-- d'une fonction. Aucune donnée existante n'est modifiée. Ré-exécutable sans erreur.
--
-- Retour arrière :
--   alter table public.profiles drop column if exists sweat_rate_l_per_hour,
--                               drop column if exists sweat_sodium_mg_per_l,
--                               drop column if exists sodium_replacement_pct;
--   alter table public.sessions drop column if exists conditions;
--   puis ré-exécuter sql/001_update_session_with_products.sql.

-- 1. Profil de sudation (une valeur par utilisateur, commune à tous les plans).
alter table public.profiles
  add column if not exists sweat_rate_l_per_hour  numeric
    check (sweat_rate_l_per_hour  is null or (sweat_rate_l_per_hour  > 0 and sweat_rate_l_per_hour  <= 5)),
  add column if not exists sweat_sodium_mg_per_l  numeric
    check (sweat_sodium_mg_per_l  is null or (sweat_sodium_mg_per_l  > 0 and sweat_sodium_mg_per_l  <= 5000)),
  add column if not exists sodium_replacement_pct numeric
    check (sodium_replacement_pct is null or (sodium_replacement_pct > 0 and sodium_replacement_pct <= 100));

-- 2. Conditions de la séance.
alter table public.sessions
  add column if not exists conditions text
    check (conditions is null or conditions in ('frais', 'tempere', 'chaud'));

-- 3. Fonction de modification atomique : identique à la migration 001, avec en plus
--    target_sodium_per_hour et conditions dans la mise à jour de la séance.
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
         target_sodium_per_hour   = v_session.target_sodium_per_hour,
         conditions               = v_session.conditions,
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
