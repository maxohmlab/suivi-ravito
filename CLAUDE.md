# Suivi Ravito — consignes pour Claude

Réponds en français.

## Projet
- Application mono-page : tout est dans `index.html` (HTML + CSS + JS, sans build). Hébergée sur GitHub Pages : https://maxohmlab.github.io/suivi-ravito/
- Données et authentification : Supabase (tables `profiles`, `plans`, `sessions`, `session_products`, `products`, `product_favorites`). RLS active et vérifiée sur les 6 tables.
- Version en ligne : voir le haut de `CHANGELOG.md`. Historique dans `CHANGELOG.md`, pistes dans `TODO.md`, fonctionnalités dans `README.md`.

## Façon de travailler
- **Versions** : ce dossier n'est pas un dépôt git. Pour une nouvelle version, copier `index.html` vers `index-vX.Y.Z.html` et ne modifier que cette copie. Ne jamais modifier `index.html` : l'utilisateur fait lui-même la copie et le déploiement sur GitHub.
- **Ne rien pousser ni déployer.**
- **Avant de coder un changement de comportement**, proposer les options et laisser l'utilisateur choisir. Vérifier chaque bug dans le code avant de le corriger.
- **À chaque version**, mettre à jour `CHANGELOG.md` (« en préparation », puis datée une fois les tests validés), `README.md` si une fonctionnalité change, l'onglet « Aide » de la page si l'usage change, et `TODO.md` si une piste est réalisée. Mettre aussi à jour le numéro de version dans la page : commentaire d'en-tête, `<title>`, commentaire de fin et `APP_VERSION`.

## Base de données
- **La base Supabase est la base réelle.** Ne jamais modifier la base sans accord. Les tests se font uniquement avec un compte de test. Créer un plan archive vraiment le plan actif, et l'application ne permet ni de le réactiver ni de supprimer un plan.
- Claude n'a pas accès à la base : l'utilisateur exécute lui-même les requêtes dans le SQL Editor. Commencer par des requêtes en lecture seule pour connaître le schéma.
- **Migrations** : fichiers numérotés dans `sql/` (`001_…`, `002_…`), à exécuter **avant** de déployer la page qui les utilise. Les référencer dans le tableau « Migrations SQL » du README. Privilégier les fonctions `security invoker` (RLS appliquée) avec `revoke … from public, anon` et `grant … to authenticated`.
- Contraintes connues :
  - `sessions.linked_plan_id` → `SET NULL` ;
  - `sessions.plan_id` → `RESTRICT` ;
  - `session_products.session_id` → `CASCADE` ;
  - `session_products.product_id` → `RESTRICT` (un produit utilisé ne peut pas être supprimé) ;
  - index unique `plans_one_active_per_user` : un seul plan actif par utilisateur ;
  - `product_favorites` : clé primaire (`user_id`, `product_id`), `product_id` et `user_id` → `CASCADE` (un favori ne bloque jamais la suppression d'un produit).
- Produits de référence : `products.user_id` NULL, visibles par tous, non modifiables par les utilisateurs.
- Fonctions existantes : `update_session_with_products` (modification atomique d'une séance), `create_next_plan` (clôture du plan actif et création du suivant).

## Tests
- Aucun moteur JavaScript n'est disponible localement (pas de Node). Vérifier la logique pure en la portant en Python si besoin, et fournir à l'utilisateur une séquence de test pas à pas (onglet Réseau des outils de développement, compte de test).
- Le lien du mail de confirmation Supabase mène à la version en ligne, pas à la copie locale.
