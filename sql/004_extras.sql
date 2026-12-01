-- Suivi Ravito — migration 004 (pour V2.16)
-- Apports complémentaires d'une séance (ravitos, buffet, boisson… hors produits du catalogue) :
--   1. trois colonnes facultatives dans sessions : glucides (g), sodium (mg), caféine (mg),
--      en total sur la séance. Vides = aucun apport complémentaire ;
--   2. update_session_with_products enregistre aussi ces trois colonnes. Sans ce point,
--      modifier une séance effacerait ses apports complémentaires.
--
-- Côté application, ces apports s'ajoutent aux totaux des produits (et donc aux valeurs
-- par heure, y compris actual_*_per_hour, et aux pourcentages des objectifs).
--
-- État vérifié avant écriture (requêtes en lecture seule, 2026-12-01) : aucune colonne extra_*,
-- aucun déclencheur sur sessions, fonction en base identique à la migration 003.
--
-- Migration additive : ajout de colonnes facultatives (NULL par défaut) et remplacement
-- d'une fonction. Aucune donnée existante n'est modifiée. Ré-exécutable sans erreur.
-- Peut être exécutée avant le déploiement de la V2.16 : la V2.15 ignore ces colonnes
-- et la fonction les laisse vides si elles ne sont pas envoyées.
--
-- Retour arrière :
--   alter table public.sessions drop column if exists extra_cho_g,
--                               drop column if exists extra_sodium_mg,
--                               drop column if exists extra_caffeine_mg;
--   puis ré-exécuter sql/003_sodium.sql (partie 3 : la fonction).

-- 1. Apports complémentaires (totaux sur la séance, facultatifs, jamais négatifs).
alter table public.sessions
  add column if not exists extra_cho_g       numeric
    check (extra_cho_g       is null or extra_cho_g       >= 0),
  add column if not exists extra_sodium_mg   numeric
    check (extra_sodium_mg   is null or extra_sodium_mg   >= 0),
  add column if not exists extra_caffeine_mg numeric
    check (extra_caffeine_mg is null or extra_caffeine_mg >= 0);

-- 2. Fonction de modification atomique : identique à la migration 003, avec en plus
--    extra_cho_g, extra_sodium_mg et extra_caffeine_mg dans la mise à jour de la séance.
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
         extra_cho_g              = v_session.extra_cho_g,
         extra_sodium_mg          = v_session.extra_sodium_mg,
         extra_caffeine_mg        = v_session.extra_caffeine_mg,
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
