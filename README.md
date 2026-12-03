# Suivi Ravito

**Suivi Ravito** est un outil de planification et de suivi de la nutrition à l'entraînement et en course. Il aide à préparer une stratégie de ravitaillement, à suivre les apports réellement consommés et à comparer le plan à l'exécution.

Application : https://maxohmlab.github.io/suivi-ravito/

## Fonctionnalités

### Nutrition
- Calcul des apports en glucides (CHO), sodium et caféine.
- Comparaison des apports avec les objectifs définis.
- Calcul des quantités et du rythme de prise à partir des produits sélectionnés. Les produits caféinés sont placés à partir de la mi-séance (V2.15).
- Bibliothèque de produits personnalisable, avec des favoris en tête de liste (V2.19).

### Séances planifiées et réalisées
- Création de séances planifiées et enregistrement des apports réellement consommés.
- Import des prévisions d'un plan en une fois depuis un CSV (V2.17, voir plus bas).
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

### Objectif sodium — V2.14
- **Profil de sudation**, commun à tous les plans : taux de sudation (L/h), sodium de la sueur (mg/L) et part à compenser (%).
- **Objectif sodium/h par séance**, suggéré par le calcul affiché *taux × sodium de la sueur × part à compenser × conditions* (frais ×0,8 · tempéré ×1 · chaud ×1,3) et toujours modifiable. Sans profil, l'objectif se saisit à la main, avec un repère générique affiché (V2.19) : fourchette courante 300–600 mg/h × coefficient des conditions, et son milieu (frais 240–480 / 360 · tempéré 300–600 / 450 · chaud 390–780 / 590 mg/h). Rien n'est pré-rempli.
- Pourcentage de l'objectif dans les résultats, les listes de séances, la comparaison prévu → réalisé, le résumé Strava et le graphique. Zone verte entre 80 et 120 %.

### Copier pour l'IA — V2.15
Sur chaque séance réalisée, le bouton **« 🤖 Copier pour l'IA »** copie un résumé Markdown de la séance. Colle-le dans Claude, ChatGPT ou un autre assistant, avec ta question : par exemple, que penser de l'exécution et quoi ajuster à la prochaine sortie.

Le résumé contient :
- le contexte : plan, course visée (J-x), semaine, date, durée, conditions, profil de sudation ;
- les glucides, le sodium et la caféine : total, par heure, objectif et % de l'objectif ;
- les produits consommés et leurs valeurs par unité, ainsi que les apports complémentaires (V2.16) ;
- la comparaison prévu → réalisé (durée et quantités), si la séance est liée à une prévision ;
- tes notes ;
- les 5 séances réalisées précédentes du même plan, pour la tendance.

Aucune donnée de compte (e-mail, identifiants) n'y figure. Tes notes y sont : relis-les avant de partager.

### Apports complémentaires et aide CHO/h — V2.16
- **Apports complémentaires** : glucides (g), sodium (mg) et caféine (mg) pris en dehors des produits (ravitos, buffet, boisson…), saisis en total sur la séance. Facultatifs, ils s'ajoutent aux totaux, aux valeurs par heure et aux pourcentages des objectifs, et apparaissent dans les listes, la comparaison prévu → réalisé et les deux résumés copiables.
- **Aide cible CHO/h** : repère indicatif sous la cible selon la durée saisie (moins d'1 h · 1 h à 2 h 30 · plus de 2 h 30), sans pré-remplir la cible.

### Import de séances prévues (CSV) — V2.17
Pour créer en une fois les prévisions d'un plan (préparé par exemple avec une IA), puis compléter chaque séance avec ses produits. Onglet **Planifiées**, bloc « Importer des prévisions (CSV) ».

- **Entrée** : texte collé ou fichier, séparateur `;`, en-tête `date;semaine;duree_min;cible_cho_g_h;objectif_sodium_mg_h;conditions;notes`. Obligatoires : `date` (AAAA-MM-JJ) et `duree_min` (> 0). `conditions` : `frais`, `tempere` ou `chaud`. Guillemets, `;` dans les notes et virgule décimale acceptés.
- **« Copier le modèle pour l'IA »** : consignes de format et exemple, à coller dans un assistant avec la description du plan.
- **Aperçu obligatoire** avec l'état de chaque ligne (à importer, date déjà prévue, erreur et motif). L'import est bloqué tant qu'il reste une erreur.
- **Plan actif uniquement.** Les dates qui ont déjà une prévision sont ignorées ; aucune séance existante n'est modifiée.
- **Tout ou rien** : toutes les lignes sont insérées en un seul appel, en type « Prévision », sans produits.
- **« À compléter »** : une prévision sans produit ni apport complémentaire est signalée dans la liste et la bannière « Prochaine séance ». Elle n'est pas tracée à 0 g/h dans le graphique (sa cible reste sur la ligne pointillée), et la comparaison prévu → réalisé n'affiche pas d'écart d'apports pour elle.

### Mot de passe oublié — V2.18
- Lien **« Mot de passe oublié ? »** sur l'écran de connexion, à partir de l'adresse saisie dans le champ « Email ». Le message affiché après la demande ne révèle pas si un compte existe pour cette adresse.
- L'e-mail de réinitialisation ramène vers l'application, qui affiche un formulaire « nouveau mot de passe » (avec confirmation, 6 caractères minimum) **à la place de l'application**, puis ouvre l'application une fois le mot de passe enregistré.
- Un lien expiré ou déjà utilisé est signalé clairement, avec l'invitation à refaire une demande.
- Configuration Supabase nécessaire : voir « Déploiement ».

### Objectif total sur la séance — V2.19
Dans les résultats, sous « CHO total » et « Sodium total » : objectif cumulé sur la séance (cible par heure × durée) et ce qu'il reste à prévoir, ou le dépassement (« Objectif 140 g · reste 50 g »). Couleur selon les mêmes zones que la jauge CHO/h (95–115 %) et le sodium/h (80–120 %).

### Produits favoris — V2.19
Étoile ☆/★ sur chaque produit de « Produits de la séance », y compris les produits de référence. Les favoris s'affichent dans un groupe **« ★ Favoris »** en tête de liste (retirés de leur catégorie) et en premier dans le calculateur rapide. Enregistrés dans la table `product_favorites` (migration 005), communs à tous les plans et appareils. Sans la migration, les étoiles sont masquées.
Bouton **« ★ Favoris seulement »** pour masquer les autres produits ; un produit qui a une quantité dans la séance reste toujours visible. Réglage mémorisé dans le navigateur (par appareil).

### Graphique et progression
- Visualisation des séances planifiées et réalisées.
- Identification visuelle des séances planifiées et réalisées.
- Suivi de l'exécution au fil du temps et comparaison avec la cible.
- Sélecteur CHO/h ou Sodium/h, avec export PNG.
- **Indicateurs de régularité du plan (V2.15) :** réalisation (prévisions passées converties en séances réalisées), séances réalisées dans la cible (zone verte) et exécution moyenne en % de la cible, pour la métrique affichée.

### Partage et données
- Génération d'un résumé copiable pour Strava, terminé par un lien vers l'application.
- Résumé « Copier pour l'IA » d'une séance réalisée (voir plus haut).
- Export complet des données en JSON : tous les plans (actif et archivés) avec leurs séances, les produits et le profil (sans les favoris).
- Export et import des produits personnels en JSON (compatible avec les fichiers de la V1). L'import ajoute uniquement les nouveaux produits, sans modifier la bibliothèque existante.
- Authentification et stockage des données via Supabase.

## Principes de fonctionnement
- **Planifier → Exécuter → Comparer → Ajuster.**
- Les produits sont conservés dans une bibliothèque commune.
- Les séances enregistrent les références produit et les quantités. Les valeurs nutritionnelles sont recalculées à partir de la fiche produit actuelle et ne sont pas figées dans chaque séance.
- Les données de chaque plan restent séparées pour faciliter l'analyse des cycles de préparation.

## Documentation
- [`CHANGELOG.md`](CHANGELOG.md) : historique des versions.
- [`TODO.md`](TODO.md) : pistes pour les prochaines versions (V2.x et V3).

## Déploiement
L'application est une page HTML hébergée sur GitHub Pages et utilise Supabase pour l'authentification et la persistance des données. Une configuration Supabase valide est nécessaire pour exécuter l'application.

### Migrations SQL
Le dossier [`sql/`](sql/) contient les fonctions, colonnes et tables Supabase dont l'application a besoin. Elles sont numérotées et doivent être exécutées dans l'ordre, dans le SQL Editor de Supabase, **avant** de déployer la version de la page qui les utilise.

| Migration | Requise à partir de | Rôle |
|---|---|---|
| [`001_update_session_with_products.sql`](sql/001_update_session_with_products.sql) | V2.13.2 | Modification d'une séance et de ses produits en une seule transaction. |
| [`002_create_next_plan.sql`](sql/002_create_next_plan.sql) | V2.13.3 | Archivage du plan actif et création du suivant en une seule transaction. |
| [`003_sodium.sql`](sql/003_sodium.sql) | V2.14 | Profil de sudation (`profiles`), conditions de séance (`sessions`) ; `update_session_with_products` enregistre aussi l'objectif sodium et les conditions. |
| [`004_extras.sql`](sql/004_extras.sql) | V2.16 | Apports complémentaires de la séance (`sessions.extra_cho_g`, `extra_sodium_mg`, `extra_caffeine_mg`) ; `update_session_with_products` les enregistre aussi. |
| [`005_product_favorites.sql`](sql/005_product_favorites.sql) | V2.19 | Produits favoris : table `product_favorites` (utilisateur, produit), RLS « mes favoris seulement », suppression en cascade avec le produit. |

La V2.17 (import CSV) ne nécessite aucune nouvelle migration : elle insère des lignes dans `sessions` avec les colonnes existantes. La V2.18 (mot de passe oublié) non plus, mais elle demande une configuration dans Supabase (Authentication) : URL de redirection autorisée (`https://maxohmlab.github.io/suivi-ravito/`), modèle d'e-mail « Reset Password » et service d'envoi (SMTP). La V2.19 nécessite la migration 005 (favoris).
