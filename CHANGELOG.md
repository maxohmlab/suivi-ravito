# CHANGELOG — Suivi Ravito

Historique des versions et principales évolutions du projet.

## [V2.19] — 2026-12-03

### Objectif total sur la séance
- Cadre **Résultats** : sous « CHO total », l'objectif cumulé sur la séance (cible CHO g/h × durée, arrondi au gramme) et ce qu'il reste à prévoir, ou le dépassement : « Objectif 140 g · reste 50 g », « +12 g » ou « atteint ».
- Pareil sous « Sodium total » quand un objectif sodium mg/h est saisi.
- Couleur de « reste / + » selon les zones existantes : CHO vert entre 95 et 115 %, sodium entre 80 et 120 %. Apports complémentaires inclus dans le total.
- Sans durée : « Objectif : renseigne la durée ». Sans cible : rien n'est affiché sous le total.
- Affiché pour une nouvelle séance comme en modification (prévision, « à compléter », réalisée).
- Onglet Aide et README mis à jour.

### Repère sodium sans profil de sudation
- Sans profil, la ligne sous « Objectif sodium » affiche un **repère générique** selon les conditions choisies : fourchette courante 300–600 mg/h × coefficient (frais ×0,8 · tempéré ×1 · chaud ×1,3), arrondie à 10 mg/h, avec son milieu. Frais 240–480 (milieu 360) · tempéré 300–600 (450) · chaud 390–780 (590) mg/h.
- Mis à jour à chaque changement de conditions. Sans conditions, repère « tempéré » avec la mention « conditions non précisées ».
- **Rien n'est pré-rempli** et il n'y a pas de bouton « utiliser » : même principe que le repère CHO/h (V2.16). Lien vers le profil de sudation pour une suggestion personnelle, et avertissement médical conservé.
- Onglet Aide (« Objectif sodium ») et README mis à jour.

### Produits favoris
- Étoile **☆/★** à gauche de chaque produit de « Produits de la séance », produits de référence compris.
- Les favoris s'affichent dans un groupe **« ★ Favoris »** en tête de liste et sont retirés de leur catégorie (un seul champ de quantité par produit). Ils remontent aussi en premier, marqués ★, dans le calculateur rapide (le produit choisi reste sélectionné).
- Enregistrés sur le compte (table `product_favorites`), communs à tous les plans et appareils. Disponibles aussi sur un plan archivé : les favoris concernent la bibliothèque, pas la séance.
- Si la table est absente ou illisible, les étoiles sont masquées et l'application fonctionne comme avant.
- Bouton **« ★ Favoris seulement »** au-dessus de la liste, affiché dès qu'il existe un favori : masque les produits non favoris, avec le nombre de produits masqués et un lien « tout afficher ».
- Un produit non favori qui a une quantité dans la séance (séance ouverte via « modifier », produit ajouté par le calculateur rapide) **reste toujours visible** : rien de ce qui compte dans les totaux n'est caché. La liste est recalculée à l'affichage, pas à chaque saisie : un produit remis à 0 reste visible jusqu'au prochain affichage.
- État du filtre mémorisé dans le navigateur (`localStorage`, par appareil), sans migration. Sans aucun favori, le filtre est ignoré.
- Les favoris ne sont pas inclus dans l'export JSON.
- Onglet Aide (« Comment utiliser cet outil », « Données & export ») et README mis à jour.

### Base de données
- **Migration [`sql/005_product_favorites.sql`](sql/005_product_favorites.sql)**, exécutée et vérifiée avant la mise en ligne (types `uuid` contrôlés en lecture seule, RLS active, trois policies présentes) : table `product_favorites` (`user_id`, `product_id`, `created_at`, clé primaire sur le couple), suppression en cascade avec le produit ou le compte. RLS : lecture, ajout et suppression de ses propres favoris uniquement ; ajout limité aux produits visibles (les siens et ceux de référence). Droits retirés à `anon`.

## [V2.18] — 2026-12-02

### Mot de passe oublié
- Lien **« Mot de passe oublié ? »** sur l'écran de connexion : il utilise l'adresse saisie dans le champ « Email » et appelle `resetPasswordForEmail`, avec un retour vers l'adresse de la page.
- **Message neutre** après la demande : il ne révèle pas si un compte existe pour cette adresse. Le lien est désactivé pendant l'envoi, puis 60 s après une demande acceptée. Les demandes trop rapprochées (limite Supabase) ont leur propre message.
- **Retour par le lien** : le mode récupération est repéré dans l'URL avant que Supabase ne la consomme, avec l'événement `PASSWORD_RECOVERY` en second filet. Le formulaire « nouveau mot de passe » (confirmation, 6 caractères minimum) s'affiche **à la place de l'application**, même si `init()` trouve une session. Il est conservé si la page est rechargée.
- Enregistrement par `auth.updateUser`, bouton désactivé pendant l'envoi, puis ouverture directe de l'application. Messages en français pour un mot de passe identique à l'ancien, trop faible, ou une session de récupération expirée.
- « Annuler » ferme la session ouverte par le lien et revient à l'écran de connexion.
- **Lien expiré ou déjà utilisé** (`otp_expired`) : message clair sur l'écran de connexion, qui invite à refaire une demande.
- Onglet Aide (« Données & export ») et README mis à jour.

### Base de données
- Aucune migration. Configuration Supabase (Authentication) vérifiée avant la mise en ligne : URL de redirection autorisée, modèle d'e-mail « Reset Password », service d'envoi (SMTP) et limites d'envoi. Parcours complet testé en production avec un compte de test.

## [V2.17] — 2026-12-01

### Import de séances prévues (CSV)
- Onglet **Planifiées**, bloc **« Importer des prévisions (CSV) »** : crée en une fois les prévisions d'un plan, par exemple préparé avec une IA. Note ajoutée dans l'introduction de l'onglet.
- Texte collé ou fichier `.csv` (UTF-8, ou Windows-1252 pour un fichier enregistré par Excel), séparateur `;`, en-tête `date;semaine;duree_min;cible_cho_g_h;objectif_sodium_mg_h;conditions;notes`. Obligatoires : `date` (AAAA-MM-JJ) et `duree_min` (> 0). Ordre des colonnes libre, colonnes facultatives omissibles. Guillemets, `;` et retours à la ligne dans les notes, virgule décimale acceptés.
- Bouton **« Copier le modèle pour l'IA »** : consignes de format et exemple.
- **Aperçu** ligne par ligne avant import : à importer, date déjà prévue (ignorée) ou erreur avec son motif (date impossible ou mal écrite, durée manquante ou nulle, valeur négative ou non numérique, conditions inconnues, colonnes en trop, même date deux fois dans le fichier…). Erreurs d'en-tête (colonne inconnue ou obligatoire absente, séparateur virgule) signalées avant tout.
- **Import bloqué tant qu'il reste une erreur.** Modifier le texte efface l'aperçu : il faut vérifier à nouveau. La vérification est refaite au moment d'importer.
- **Plan actif uniquement** (bloc masqué sur un plan archivé). Les dates qui ont déjà une prévision sont ignorées ; aucune séance existante n'est modifiée.
- Insertion de toutes les lignes **en un seul appel (tout ou rien)**, type « plan », status « planned », sans produits. Bouton désactivé pendant l'envoi. Cible CHO et objectif sodium vides (ou 0) = non renseignés ; le repère CHO/h selon la durée s'affiche à l'ouverture via « modifier ». 200 lignes au maximum par import.

### Prévisions « à compléter »
- Une prévision sans produit ni apport complémentaire (importée ou saisie) est marquée **« à compléter »** dans la liste des Planifiées et dans la bannière « Prochaine séance ». Elle affiche ses cibles au lieu d'une barre et de « 0 g/h ».
- Graphique : pas de point à 0 g/h pour ces prévisions ; leur cible reste sur la ligne pointillée. Leur nombre est indiqué sous le graphique.
- Comparaison prévu → réalisé et « Copier pour l'IA » : pour une séance réalisée liée à une prévision sans produit, pas d'écart d'apports (« 0 → X ») mais une mention explicite, et la durée prévue/réalisée.
- Indicateurs de régularité et export JSON inchangés : une prévision importée compte normalement dans « Réalisation », et l'export conserve les données brutes.

### Base de données
- Aucune migration nécessaire : l'import utilise les colonnes existantes de `sessions`.

## [V2.16] — 2026-12-01

### Apports complémentaires (ravitos)
- Bloc **« Apports complémentaires (ravitos) »** sous les produits de la séance : glucides (g), sodium (mg) et caféine (mg) pris en dehors des produits (ravitos, buffet, boisson…), en total sur la séance. Facultatifs : vides = aucun apport. Le bloc s'ouvre tout seul quand la séance en contient.
- Ils s'ajoutent aux totaux des produits : résultats, CHO/h et sodium/h, pourcentages des objectifs, listes de séances, comparaison prévu → réalisé, indicateurs de régularité, graphique, export JSON.
- Affichés à part (« + ravitos : … ») dans les listes, la comparaison prévu → réalisé, « Copier pour Strava » (🥤) et « Copier pour l'IA ».
- Une séance peut être enregistrée avec seulement des apports complémentaires, sans produit.
- Calculateur rapide : les glucides des apports complémentaires sont déduits de la quantité à prendre.

### Aide — cible CHO/h selon la durée
- Sous « Cible CHO (g/h) », un repère indicatif suit la durée saisie, sans pré-remplir la cible : moins d'1 h, apport généralement non nécessaire ; 1 h à 2 h 30, 30 à 60 g/h ; plus de 2 h 30, jusqu'à 90 g/h (mélange glucose + fructose au-delà d'environ 60 g/h, progressivité).
- Onglet Aide : nouvelle carte « Cible CHO/h selon la durée ».

### Base de données
- Migration [`sql/004_extras.sql`](sql/004_extras.sql), à exécuter **avant** de déployer cette version : colonnes `sessions.extra_cho_g`, `extra_sodium_mg`, `extra_caffeine_mg` (facultatives, ≥ 0) ; `update_session_with_products` les enregistre aussi.

## [V2.15] — 2026-12-01

### Copier pour l'IA
- Bouton **« Copier pour l'IA »** sur chaque séance réalisée, à côté de « Copier pour Strava ». Il copie un résumé Markdown : plan et course visée (J-x), semaine, date, durée, conditions, profil de sudation ; tableau des apports (glucides, sodium, caféine : total, par heure, objectif, %) ; produits consommés avec leurs valeurs par unité ; comparaison prévu → réalisé si la séance est liée ; notes ; les 5 séances réalisées précédentes du même plan.
- Aucune donnée de compte (e-mail, identifiants) dans l'export.
- La comparaison prévu → réalisé indique aussi la durée prévue et réalisée. Sans elle, des quantités identiques donnaient des g/h différents sans explication.
- Dans le tableau des séances précédentes, la cible CHO et l'objectif sodium ont chacun leur colonne, avec « — » quand il n'y en a pas.

### Indicateurs de régularité
- Onglet Graphique : trois indicateurs au-dessus du graphique, pour le plan consulté.
  - **Réalisation** : prévisions converties en séance réalisée, parmi celles dont la date est passée (les prévisions du jour ou à venir ne comptent pas comme manquées).
  - **Dans la cible** : séances réalisées liées dans la zone verte (CHO 95–115 % · sodium 80–120 %).
  - **Exécution moyenne** : pourcentage moyen de la cible, avec l'écart (ex. « −6 % en dessous de la cible ») et la couleur de la zone. Remplace la mention « exécution moyenne » de la ligne de statistiques.
- Les deux derniers suivent le sélecteur CHO/h | Sodium/h et portent sur les mêmes séances que la ligne pleine du graphique.

### Plan de prise — caféine
- Les gels et gommes caféinés ne sont plus placés au hasard parmi les autres (un gel CAF pouvait tomber à 0:20). Les horaires ne changent pas, mais les prises caféinées vont sur les créneaux à partir de la mi-séance : une prise → premier créneau de la seconde moitié ; plusieurs → réparties jusqu'au dernier créneau. Exemple sur 2h20 avec 5 gels dont 1 CAF : le CAF passe à 1h10. Les autres prises gardent leur ordre.
- Les prises caféinées sont signalées par ☕.

### Aide — sodium
- Carte « Objectif sodium » : fourchette indicative souvent citée sans profil de sudation (environ 300 à 600 mg/h, avec de grands écarts individuels), sans pré-remplir l'objectif.
- Avertissement : informations indicatives, pas un avis médical ; avis médical en cas d'hypertension, de maladie rénale ou cardiaque ou de régime pauvre en sel ; l'hyponatrémie à l'effort vient surtout d'une boisson excessive.
- Onglet Séance : rappel « ⚠ Ces informations sont indicatives et ne remplacent pas un avis médical. » sous les conditions, avec ou sans profil de sudation.

### Base de données
- Aucune migration.

## [V2.14] — 2026-11-30

### Objectif sodium personnalisé
- **Profil de sudation** (onglet Séance, « Mon profil de sudation ») : taux de sudation (L/h), sodium de la sueur (mg/L) et part à compenser (%). Il est enregistré dans le profil et commun à tous les plans.
- **Objectif sodium/h par séance**, à côté de la cible CHO. Il est suggéré à partir du profil, avec le calcul affiché : taux × sodium de la sueur × part à compenser × conditions, arrondi à 10 mg/h. L'objectif reste modifiable, et une saisie manuelle n'est plus écrasée. Sans profil, il reste vide.
- **Conditions de la séance** (frais ×0,8 · tempéré ×1 · chaud ×1,3), enregistrées avec la séance et affichées dans les listes.
- **Comparaison à l'objectif :** pourcentage de l'objectif sodium dans les résultats, les listes de séances et le résumé « Copier pour Strava ». Zones : vert entre 80 et 120 %, orange entre 60 et 80 % ou entre 120 et 150 %, rouge au-delà.

### Analyse prévu → réalisé
- La comparaison affiche aussi le sodium/h et, si la séance en contient, la caféine.

### Graphique
- Sélecteur **CHO/h | Sodium/h** : progression du sodium/h avec sa ligne d'objectif, ses couleurs d'exécution et son export PNG.

### Base de données
- Migration `sql/003_sodium.sql` : colonnes facultatives `profiles.sweat_rate_l_per_hour`, `profiles.sweat_sodium_mg_per_l`, `profiles.sodium_replacement_pct` et `sessions.conditions`. La fonction `update_session_with_products` enregistre désormais aussi `target_sodium_per_hour` et `conditions` (sans cela, modifier une séance effacerait son objectif sodium). Aucune donnée existante n'est modifiée. **À exécuter avant de déployer cette version.**

### Aide et documentation
- Onglet « Aide » : nouvelle carte « Objectif sodium », étapes et carte « Données & export » mises à jour.

## [V2.13.3] — 2026-11-29

### Fiabilité
- **Création d'un plan atomique :** l'archivage du plan actif, la création du nouveau plan et la mise à jour du profil passent par la fonction Supabase `create_next_plan`, en une seule transaction. Une erreur ne peut plus laisser un plan en trop ni un compte sans plan actif.
- Un second appel (double clic, autre onglet resté ouvert) est refusé, et le bouton est désactivé pendant la création.

### Base de données
- Migration `sql/002_create_next_plan.sql` : création de la fonction, sans modification des tables ni des données. **À exécuter avant de déployer cette version.**

## [V2.13.2] — 2026-11-29

### Fiabilité
- **Modification d'une séance atomique :** la mise à jour de la séance et le remplacement de ses produits passent par la fonction Supabase `update_session_with_products`, en une seule transaction. Une erreur (réseau coupé, onglet fermé) ne peut plus laisser une séance sans produits ou à moitié modifiée.
- La fonction vérifie aussi côté base que la séance appartient à l'utilisateur, que son plan est actif et que les produits utilisés lui sont accessibles.

### Base de données
- Migration `sql/001_update_session_with_products.sql` : création de la fonction. Migration additive, sans modification des tables ni des données. **À exécuter avant de déployer cette version.**

## [V2.13.1] — 2026-11-29

### Correctifs
- **Plan de prise — électrolytes :** quand il y a plus de gélules que d'heures, elles sont regroupées à chaque heure pleine au lieu de s'empiler en fin de séance (6 gélules sur 2h20 : 3 à 1h00 et 3 à 2h00, au lieu d'une à 1h00, une à 2h00 et quatre à 2h18).
- **Plan de prise — demi-quantités :** une quantité non entière n'est plus arrondie. 2,5 gels donnent 3 prises, dont une de 0,5.
- **Durées :** plus d'affichage « 1h60 » avec une durée décimale. La durée saisie est arrondie à la minute.
- **Suppression d'une séance :** une seule confirmation au lieu de deux.
- **Suppression d'une prévision déjà réalisée :** un avertissement explique que la séance réalisée sera conservée mais perdra son lien (comparaison « Prévu → Réalisé » et point sur la ligne d'exécution).
- **Enregistrement d'une séance :** un double clic sur « Enregistrer » ne crée plus deux séances. Le bouton est désactivé pendant l'enregistrement.
- **Suppression d'un produit utilisé :** message clair indiquant qu'un produit présent dans une séance (plans archivés compris) ne peut pas être supprimé.

### Partage
- **« Copier pour Strava » :** le résumé se termine par un lien vers Suivi Ravito (https://maxohmlab.github.io/suivi-ravito/).

### Données
- **« Exporter mes données » :** l'export contient désormais tous les plans (actif et archivés) avec leurs séances, au lieu du seul plan consulté.
- **Export / import des produits :** les boutons fonctionnent de nouveau (logique d'`index-v1.html` adaptée à Supabase).
  - L'export contient les produits personnels, au format compatible V1.
  - L'import ajoute uniquement les nouveaux produits. Sont ignorés les doublons (même nom et même unité), les produits de référence et les entrées invalides.
  - L'import ne remplace jamais la bibliothèque, puisqu'un produit utilisé ne peut pas être supprimé.
  - Accepte les fichiers V1 et les exports complets V2.

### Aide et documentation
- Onglet « Aide » : la carte « Données & export » décrit l'export complet, l'export/import des produits et le lien ajouté au résumé Strava.
- README mis à jour (export complet, export/import des produits, lien dans le résumé Strava).

### Reporté (nécessite une évolution SQL)
- Rendre atomique la modification d'une séance : `replaceSessionProducts` supprime puis réinsère les produits, et une erreur entre les deux laisse la séance sans produits.
- Rendre atomique la création d'un plan (création, archivage de l'ancien plan, activation du nouveau).

## [V2.13] — 2026-10-15

### Gestion des plans
- Gestion de plusieurs plans de préparation, avec un seul plan actif par utilisateur.
- Possibilité d'archiver le plan actif et de démarrer un nouveau cycle.
- Consultation des plans archivés en lecture seule.
- Le changement de plan actualise les séances, les statistiques, le graphique et les paramètres affichés.
- Les séances planifiées et réalisées restent rattachées à leur plan d'origine.

### Aide et documentation
- Mise à jour de l'onglet « Aide » pour expliquer la gestion des plans.
- Documentation complétée sur l'archivage, la création et la consultation des plans.

## [V2.12.1] — 2026-09-07
### Correctifs
- Correction de la modification des quantités dans une séance planifiée : la nouvelle quantité est conservée lors de l'édition.

## [V2.12] — 2026-09-02
### Authentification
- Amélioration de l'écran de connexion.
- Correction de la redirection après confirmation d'e-mail avec `emailRedirectTo`.
- Stabilisation de l'authentification Supabase sur GitHub Pages.
### Suivi des séances
- Calcul et sauvegarde des valeurs `actual_*` des séances réalisées.
- Synchronisation après chargement et modification des produits.
- Liaison séance réalisée / séance planifiée via `linked_plan_id`.
### Graphique et interface
- Affichage conjoint des séances planifiées et réalisées.
- Cercles distincts pour les points planifiés et réalisés, ligne d'exécution et ligne cible.
- Moyenne d'exécution calculée uniquement sur les séances réalisées liées à un plan.
- Axe temporel basé sur les dates réelles.
- Amélioration de l'écran d'accueil et du footer.
- Export des données.

## [V2.11] — 2026-08
- Corrections du graphique de progression.
- Amélioration de la gestion planifiée / réalisée.
- Amélioration de l'affichage de l'authentification et de l'accueil.

## [V2.1] — 2026-08
- Ajout du nom du plan, du nom de la course et de la date de course au profil.
- Sauvegarde des paramètres de plan dans Supabase.
- Ajout/utilisation des champs `actual_cho_per_hour`, `actual_sodium_per_hour` et `actual_caffeine_per_hour`.
- Liaison séance réalisée / planifiée avec `linked_plan_id`.
- Export des données.
- Les séances stockent les références produit et les quantités, sans snapshot nutritionnel.

## [V2.0] — 2026-08
- Première intégration de Supabase, authentification et persistance des données.
- Création des tables `profiles`, `products`, `session_products` et `sessions`.

## V1 — Prototype initial
- Outil HTML autonome de planification et de suivi du ravitaillement.
- Calcul des glucides, du sodium et de la caféine, calculateur rapide et horaires de prise.
- Bibliothèque de produits, suivi planifié / réalisé et graphique de progression.
- Résumé copiable pour Strava et export/import JSON dans le prototype initial.
- Déploiement initial sur GitHub Pages ; version historique conservée sous `index-v1.html`.
