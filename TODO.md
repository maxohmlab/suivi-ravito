# TODO — Suivi Ravito

Pistes pour les prochaines versions. Leur priorité pourra évoluer selon les retours utilisateurs. L'historique des versions livrées est dans `CHANGELOG.md`.

## V2.16 — en préparation (migration SQL `004`)

### Étapes
- [ ] Requêtes en lecture seule dans le SQL Editor : colonnes et contraintes de `sessions`, définition actuelle de `update_session_with_products`, déclencheurs.
- [ ] Rédiger `sql/004_extras.sql` et le référencer dans le tableau « Migrations SQL » du README.
- [ ] Créer `index-v2.16.html` à partir de `index.html`.
- [ ] Tester avec le compte de test (migration exécutée **avant** le déploiement de la page).
- [ ] Mise en production, puis dater la V2.16 dans `CHANGELOG.md` et retirer cette section du TODO.

### Apports complémentaires (ravitos)
- [ ] But : enregistrer ce qui a été pris aux ravitos, hors produits du catalogue (buffet, boisson, aliments).
- [ ] Trois champs facultatifs sur la séance, en plus de la liste des produits et de leurs quantités : **CHO (g)**, **Sodium (mg)**, **Caféine (mg)**, masqués par défaut et affichés via une option « Apports complémentaires ». Vides = aucun apport complémentaire.
- [ ] Ils **s'ajoutent** aux totaux de la séance et donc aux calculs par heure et aux pourcentages des objectifs (CHO/h, sodium/h), ainsi qu'au total de caféine.
- [ ] À répercuter partout où les totaux servent : résultats et listes de séances, comparaison prévu → réalisé, indicateurs de régularité, graphique, « Copier pour Strava » et « Copier pour l'IA » (en distinguant produits et apports complémentaires).
- [ ] Migration `004` : colonnes `extra_cho_g`, `extra_sodium_mg`, `extra_caffeine_mg` dans `sessions` (numériques, NULL par défaut, ≥ 0 ; noms à confirmer) + mise à jour de `update_session_with_products` (sinon modifier une séance effacerait les apports).

### Aide — cible CHO/h selon la durée (à valider)
- [ ] Ligne d'aide sous « Cible CHO (g/h) » qui suit la durée saisie, sans pré-remplir la cible (même logique que l'aide sodium). Sans durée : tableau résumé.
- [ ] Repères proposés (Jeukendrup 2014, ACSM 2016 — sources et seuils à vérifier, le palier 60–90 g/h est parfois placé à 3 h) :
  - moins d'1 h : pas indispensable (0–30 g/h) ;
  - 1 h à 2 h : 30–60 g/h ;
  - 2 h à 2 h 30 : jusqu'à environ 60 g/h ;
  - plus de 2 h 30 : 60–90 g/h.
- [ ] Texte : au-delà de 60 g/h, mélange glucose + fructose généralement recommandé ; l'intestin s'entraîne, augmenter la cible progressivement ; repères indicatifs, à adapter selon l'intensité et la tolérance.
- [ ] Reprendre ces repères dans l'onglet « Aide », à côté de l'exemple de plan (40 → 75 g/h).

### Caféine
- [ ] Garder un simple total en mg par séance (déjà affiché), sans objectif. La suite (mg/kg, objectif) part en V3 ou plus tard.

## V3 — Fonctionnalités envisagées

### Bibliothèque de produits publics
Le plus gros changement prévu : c'est lui qui justifie le passage de V2.x à V3.x.
- [ ] Permettre aux utilisateurs de partager certains produits.
- [ ] Créer une bibliothèque publique de produits.
- [ ] Distinguer les produits personnels des produits publics.
- [ ] Prévoir validation/modération et gestion des doublons.

### Caféine — suite (V3 ou plus tard)
- [ ] Afficher la caféine en mg/kg : nécessite le poids dans `profiles`, donc une donnée personnelle de plus à collecter et à protéger.
- [ ] Éventuel objectif de caféine par séance (total en mg, pas par heure ; la colonne `target_caffeine_per_hour` existante n'a pas la bonne unité).
- [ ] Tenir compte de la sensibilité individuelle à la caféine, qui limite l'intérêt d'une cible générique.

### Progression
- [ ] Améliorer les indicateurs de progression (premiers indicateurs de régularité livrés en V2.15 : réalisation, dans la cible, exécution moyenne).
- [ ] Garder une interface simple et utile.

### Météo et conditions (incertain)
- [ ] Idée : à l'approche d'une séance prévue, proposer les conditions (frais / tempéré / chaud) utilisées par l'objectif sodium depuis la V2.14.
- [ ] Limite : sans l'heure de la séance, difficile de retenir une température ou une humidité. Il faudrait au minimum ajouter une heure (ou un créneau) à la séance prévue.
- [ ] Privilégier des recommandations compréhensibles et éviter les calculs opaques.

## Principes à conserver
- Garder l'outil simple et rapide.
- Ne pas transformer Suivi Ravito en outil de comptabilité alimentaire exhaustive.
- Prioriser les données utiles à la préparation et à l'exécution.
- Conserver la logique **Planifier → Exécuter → Comparer → Ajuster** et les analyses d'exécution.
- Éviter les fonctionnalités sociales ou prédictives trop complexes sans bénéfice démontré.
- Rester prudent sur tout ce qui ressemble à un conseil médical (sodium, caféine).

## À évaluer avant développement
- [ ] Prioriser les fonctionnalités selon les retours utilisateurs.
- [ ] Définir le modèle de données et les règles de validation pour les produits publics.
- [ ] Déterminer le périmètre réaliste de V3.
