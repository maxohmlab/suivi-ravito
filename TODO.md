# TODO — Suivi Ravito

Les éléments ci-dessous sont des pistes pour V3 et les versions suivantes. Leur priorité pourra évoluer selon les retours utilisateurs.

## V3 — Fonctionnalités envisagées

### Objectif sodium personnalisé
- [ ] Ajouter un objectif de sodium/h personnalisé.
- [ ] Permettre de définir cet objectif à partir du profil de sudation.
- [ ] Prendre en compte la température prévue et les conditions de course.
- [ ] Comparer le sodium réellement consommé à l'objectif.

### Bibliothèque de produits publics
- [ ] Permettre aux utilisateurs de partager certains produits.
- [ ] Créer une bibliothèque publique de produits.
- [ ] Distinguer les produits personnels des produits publics.
- [ ] Prévoir validation/modération et gestion des doublons.

### Analyse planifié vs réalisé
- [ ] Étendre l'analyse aux glucides, sodium et caféine.
- [ ] Afficher les écarts entre objectif et consommation réelle.
- [ ] Conserver la logique : **Planifier → Exécuter → Comparer → Ajuster**.

### Profil de course et progression
- [ ] Étudier un profil de course plus complet.
- [ ] Améliorer les indicateurs de progression et de régularité.
- [ ] Garder une interface simple et utile.

### Météo et conditions
- [ ] Évaluer l'intérêt d'une intégration météo, notamment pour contextualiser l'objectif sodium.
- [ ] Privilégier des recommandations compréhensibles et éviter les calculs opaques.

### Apports complémentaires aux ravitaillements
- [ ] Envisager une note qualitative pour les aliments pris en complément (ex. quelques morceaux de pastèque).
- [ ] Ne pas obliger à quantifier précisément les apports inconnus.
- [ ] Ne pas intégrer automatiquement des estimations imprécises dans le calcul CHO/h.

### Partage / visibilité
- [x] Ajouter le lien Suivi Ravito au résumé « Copier pour Strava » (V2.13.1).

## Principes à conserver
- Garder l'outil simple et rapide.
- Ne pas transformer Suivi Ravito en outil de comptabilité alimentaire exhaustive.
- Prioriser les données utiles à la préparation et à l'exécution.
- Conserver la logique planifié → réalisé et les analyses d'exécution.
- Éviter les fonctionnalités sociales ou prédictives trop complexes sans bénéfice démontré.

## À évaluer avant développement
- [ ] Prioriser les fonctionnalités selon les retours utilisateurs.
- [ ] Définir le modèle de données et les règles de validation pour les produits publics.
- [ ] Déterminer le périmètre réaliste de V3.
