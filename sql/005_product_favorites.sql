-- Suivi Ravito — migration 005 (pour V2.19)
-- Produits favoris : chaque utilisateur peut marquer des produits (les siens ou ceux de
-- référence, communs à tous) comme favoris. Ils s'affichent en tête de « Produits de la séance ».
--
-- Pourquoi une table et pas une colonne products.is_favorite : les produits de référence
-- (user_id NULL) sont partagés par tous les utilisateurs et ne leur appartiennent pas ; une
-- colonne vaudrait pour tout le monde et ne serait pas modifiable.
--
-- État vérifié avant écriture (requêtes en lecture seule, 2026-12-03) : products.id et
-- products.user_id de type uuid, table product_favorites absente. RLS de products : SELECT
-- autorisé si user_id IS NULL (référence) ou user_id = auth.uid() ; INSERT/UPDATE/DELETE
-- sur ses propres produits uniquement.
--
-- Migration additive : nouvelle table, aucune donnée existante modifiée. Ré-exécutable sans erreur.
-- Peut être exécutée avant le déploiement de la V2.19 : la V2.18 ignore cette table. Sans la
-- table, la V2.19 masque les étoiles et fonctionne comme avant.
--
-- Suppressions :
--   - un produit supprimé emporte ses favoris (ON DELETE CASCADE). La suppression d'un produit
--     utilisé dans une séance reste bloquée par session_products (RESTRICT), comme avant ;
--   - un compte supprimé emporte ses favoris.
--
-- Retour arrière :
--   drop table if exists public.product_favorites;

-- 1. Table : un favori = un couple (utilisateur, produit).
create table if not exists public.product_favorites (
  user_id    uuid        not null default auth.uid() references auth.users(id)       on delete cascade,
  product_id uuid        not null                    references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, product_id)
);

-- Index pour la suppression en cascade depuis products.
create index if not exists product_favorites_product_id_idx
  on public.product_favorites (product_id);

-- 2. RLS : chacun ne voit, n'ajoute et ne retire que ses propres favoris.
alter table public.product_favorites enable row level security;

drop policy if exists product_favorites_select_own on public.product_favorites;
create policy product_favorites_select_own on public.product_favorites
  for select to authenticated
  using (user_id = (select auth.uid()));

-- À l'ajout, le produit doit être visible par l'utilisateur : la sous-requête passe par la RLS
-- de products (ses produits et ceux de référence). Pas de favori sur le produit d'un autre.
drop policy if exists product_favorites_insert_own on public.product_favorites;
create policy product_favorites_insert_own on public.product_favorites
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.products p where p.id = product_id)
  );

drop policy if exists product_favorites_delete_own on public.product_favorites;
create policy product_favorites_delete_own on public.product_favorites
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- Pas de policy UPDATE : un favori s'ajoute ou se retire, il ne se modifie pas.

-- 3. Droits : rien pour anon, lecture/ajout/suppression pour les utilisateurs connectés.
revoke all on public.product_favorites from public, anon;
grant select, insert, delete on public.product_favorites to authenticated;
