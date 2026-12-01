# TODO — Suivi Ravito

Pistes pour les prochaines versions. Leur priorité pourra évoluer selon les retours utilisateurs. L'historique des versions livrées est dans `CHANGELOG.md`.

## V2.15 — périmètre prévu (sans migration SQL)

### Copier pour l'IA
- [x] Bouton « Copier pour l'IA » sur une séance réalisée : résumé **Markdown** copié dans le presse-papiers (comme « Copier pour Strava »), lisible par Claude, ChatGPT, etc.
- [x] Contenu : course visée et semaine, date, durée, conditions, notes ; objectifs vs réalisé (CHO/h, Na/h, caféine) ; produits et quantités ; comparaison prévu → réalisé si la séance est liée ; profil de sudation ; tendance des 3 à 5 dernières séances réalisées.
- [x] Aucune donnée personnelle (e-mail, identifiants).

### Indicateurs de régularité du plan
- [x] Afficher au-dessus du graphique, à partir des séances existantes :
  - taux de réalisation (prévisions converties en séances réalisées) ;
  - séances réalisées dans la cible CHO et dans l'objectif sodium (ex. « 6/8 ») ;
  - écart moyen à la cible.
- [x] Rester simple : 3 indicateurs au maximum.

### Caféine dans le plan de prise
- [x] Placer les produits caféinés dans la seconde moitié de la séance au lieu de les répartir comme les autres gels (aujourd'hui un gel CAF peut tomber à 0:20).

### Sodium sans profil de sudation
- [x] Aide : fourchette indicative souvent citée (sources à vérifier), sans pré-remplir l'objectif.
- [x] Avertissement : pas un avis médical ; avis médical en cas d'hypertension ou de problème rénal ; l'hyponatrémie est surtout liée à un excès de boisson.

## Plus tard (migration SQL nécessaire, à regrouper dans `004`)

### Apports complémentaires aux ravitaillements
- [ ] Utile surtout en trail/ultra (ravitos « buffet ») ; en attendant, le champ notes suffit.
- [ ] Liste courte : libellé + CHO estimé facultatif, affichée « hors calcul ».
- [ ] Ne pas obliger à quantifier précisément les apports inconnus.
- [ ] Ne pas intégrer automatiquement des estimations imprécises dans le calcul CHO/h.
- [ ] Migration : colonne `sessions.extras` + mise à jour de `update_session_with_products` (sinon modifier une séance effacerait les apports).

### Caféine — suite
- [ ] Afficher la caféine en mg/kg (nécessite un poids dans `profiles`).
- [ ] Éventuel objectif caféine par séance (total en mg, pas par heure ; la colonne `target_caffeine_per_hour` existante n'a pas la bonne unité).

## V3 — Fonctionnalités envisagées

### Bibliothèque de produits publics
- [ ] Permettre aux utilisateurs de partager certains produits.
- [ ] Créer une bibliothèque publique de produits.
- [ ] Distinguer les produits personnels des produits publics.
- [ ] Prévoir validation/modération et gestion des doublons.

### Analyse planifié vs réalisé
- [x] Étendre l'analyse aux glucides, sodium et caféine (V2.14).
- [ ] Afficher les écarts entre objectif et consommation réelle : % et zones par séance faits (V2.14) ; écart moyen sur le plan (V2.15).
- [ ] Conserver la logique : **Planifier → Exécuter → Comparer → Ajuster**.

### Profil de course et progression
- [ ] Étudier un profil de course plus complet.
- [ ] Améliorer les indicateurs de progression (régularité : voir V2.15).
- [ ] Garder une interface simple et utile.

### Météo et conditions
- [ ] Évaluer l'intérêt d'une intégration météo pour pré-remplir les conditions de la séance (frais / tempéré / chaud) utilisées par l'objectif sodium depuis la V2.14.
- [ ] Privilégier des recommandations compréhensibles et éviter les calculs opaques.

## Principes à conserver
- Garder l'outil simple et rapide.
- Ne pas transformer Suivi Ravito en outil de comptabilité alimentaire exhaustive.
- Prioriser les données utiles à la préparation et à l'exécution.
- Conserver la logique planifié → réalisé et les analyses d'exécution.
- Éviter les fonctionnalités sociales ou prédictives trop complexes sans bénéfice démontré.
- Rester prudent sur tout ce qui ressemble à un conseil médical (sodium, caféine).

## À évaluer avant développement
- [ ] Prioriser les fonctionnalités selon les retours utilisateurs.
- [ ] Définir le modèle de données et les règles de validation pour les produits publics.
- [ ] Déterminer le périmètre réaliste de V3.
