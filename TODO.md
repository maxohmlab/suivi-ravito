# TODO — Suivi Ravito

Pistes pour les prochaines versions. Leur priorité pourra évoluer selon les retours utilisateurs. L'historique des versions livrées est dans `CHANGELOG.md`.

## V2.x — Petites améliorations

### Favoris — suite
- [ ] Inclure les favoris dans l'export JSON (et les restaurer à l'import), y compris ceux portant sur des produits de référence.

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
