# Suivi Ravito

**Suivi Ravito** est un outil de planification et de suivi de la nutrition à l'entraînement et en course. Il aide à préparer une stratégie de ravitaillement, à suivre les apports réellement consommés et à comparer le plan à l'exécution.

Application : https://maxohmlab.github.io/suivi-ravito/

## Fonctionnalités

### Nutrition
- Calcul des apports en glucides (CHO), sodium et caféine.
- Comparaison des apports avec les objectifs définis.
- Calcul des quantités et du rythme de prise à partir des produits sélectionnés. Les produits caféinés sont placés à partir de la mi-séance.
- Bibliothèque de produits personnalisable.

### Objectif sodium — V2.14
- **Profil de sudation**, commun à tous les plans : taux de sudation (L/h), sodium de la sueur (mg/L) et part à compenser (%).
- **Objectif sodium/h par séance**, suggéré par le calcul affiché *taux × sodium de la sueur × part à compenser × conditions* (frais ×0,8 · tempéré ×1 · chaud ×1,3) et toujours modifiable. Sans profil, l'objectif se saisit à la main.
- Pourcentage de l'objectif dans les résultats, les listes de séances, la comparaison prévu → réalisé, le résumé Strava et le graphique. Zone verte entre 80 et 120 %.

### Séances planifiées et réalisées
- Création de séances planifiées et enregistrement des apports réellement consommés.
- Association d'une séance réalisée à sa séance planifiée.
- Comparaison planifié/réalisé pour analyser l'exécution : quantités par produit, total CHO, sodium/h et caféine.
- Calcul des indicateurs réels à partir des quantités consommées et des caractéristiques actuelles des produits.

### Gestion de plusieurs plans — V2.13
Suivi Ravito permet de conserver plusieurs cycles de préparation au sein du même compte, avec **un seul plan actif à la fois**.

- **Plan actif :** plan utilisé pour préparer les prochaines séances ; les séances et paramètres sont modifiables.
- **Archiver un plan :** clôturer un cycle sans supprimer son historique.
- **Créer un nouveau plan :** démarrer un cycle distinct avec son propre nom, sa course cible et sa date.
- **Consulter un plan archivé :** sélectionner un ancien cycle pour consulter ses séances, statistiques, graphique et résultats en lecture seule.
- **Séparation des historiques :** les séances planifiées et réalisées restent associées à leur plan. Consulter une archive ne change pas le plan actif.
- **Bibliothèque commune :** les produits restent disponibles d'un plan à l'autre.

Les plans archivés sont destinés à la consultation : les séances ne doivent pas y être modifiées ni recevoir de nouvelles entrées.

### Graphique et progression
- Visualisation des séances planifiées et réalisées.
- Identification visuelle des séances planifiées et réalisées.
- Suivi de l'exécution au fil du temps et comparaison avec la cible.
- Sélecteur CHO/h ou Sodium/h, avec export PNG.
- Indicateurs de régularité du plan : réalisation (prévisions passées converties en séances réalisées), séances réalisées dans la cible (zone verte) et exécution moyenne en % de la cible, pour la métrique affichée.

### Partage et données
- Génération d'un résumé copiable pour Strava, terminé par un lien vers l'application.
- Copier pour l'IA : résumé Markdown d'une séance réalisée (contexte, apports vs objectifs, produits, prévu → réalisé, notes, tendance des 5 séances précédentes), à coller dans Claude, ChatGPT, etc.
- Export complet des données en JSON : tous les plans (actif et archivés) avec leurs séances, les produits et le profil.
- Export et import des produits personnels en JSON (compatible avec les fichiers de la V1). L'import ajoute uniquement les nouveaux produits, sans modifier la bibliothèque existante.
- Authentification et stockage des données via Supabase.

## Principes de fonctionnement
- **Planifier → Exécuter → Comparer → Ajuster.**
- Les produits sont conservés dans une bibliothèque commune.
- Les séances enregistrent les références produit et les quantités. Les valeurs nutritionnelles sont recalculées à partir de la fiche produit actuelle et ne sont pas figées dans chaque séance.
- Les données de chaque plan restent séparées pour faciliter l'analyse des cycles de préparation.

## Documentation
- [`CHANGELOG.md`](CHANGELOG.md) : historique des versions.
- [`TODO.md`](TODO.md) : pistes pour V3 et les versions suivantes.

## Déploiement
L'application est une page HTML hébergée sur GitHub Pages et utilise Supabase pour l'authentification et la persistance des données. Une configuration Supabase valide est nécessaire pour exécuter l'application.

### Migrations SQL
Le dossier [`sql/`](sql/) contient les fonctions Supabase dont l'application a besoin. Elles sont numérotées et doivent être exécutées dans l'ordre, dans le SQL Editor de Supabase, **avant** de déployer la version de la page qui les utilise.

| Migration | Requise à partir de | Rôle |
|---|---|---|
| [`001_update_session_with_products.sql`](sql/001_update_session_with_products.sql) | V2.13.2 | Modification d'une séance et de ses produits en une seule transaction. |
| [`002_create_next_plan.sql`](sql/002_create_next_plan.sql) | V2.13.3 | Archivage du plan actif et création du suivant en une seule transaction. |
| [`003_sodium.sql`](sql/003_sodium.sql) | V2.14 | Profil de sudation (`profiles`), conditions de séance (`sessions`) ; `update_session_with_products` enregistre aussi l'objectif sodium et les conditions. |
