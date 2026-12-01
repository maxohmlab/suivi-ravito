# TODO — Suivi Ravito

Pistes pour les prochaines versions. Leur priorité pourra évoluer selon les retours utilisateurs. L'historique des versions livrées est dans `CHANGELOG.md`.

## Priorité haute

### Mot de passe oublié
- [ ] Lien « Mot de passe oublié ? » sur l'écran de connexion, qui appelle `supabaseClient.auth.resetPasswordForEmail` avec `redirectTo` vers l'URL de l'application.
- [ ] Message neutre après la demande, qui ne révèle pas si un compte existe pour cette adresse.
- [ ] Au retour par le lien reçu (événement `PASSWORD_RECOVERY` de `onAuthStateChange`), afficher un formulaire « nouveau mot de passe » avec confirmation (6 caractères minimum), puis appeler `auth.updateUser`.
- [ ] Point d'attention : `init()` appelle `onSignedIn` dès qu'une session existe. En mode récupération, le formulaire doit s'afficher à la place de l'application.
- [ ] Gérer un lien expiré ou déjà utilisé avec un message clair.
- [ ] Désactiver le bouton pendant l'envoi.
- [ ] Mettre à jour l'onglet Aide, le README et le CHANGELOG.
- [ ] À vérifier dans Supabase : URL de redirection autorisée, modèle d'e-mail de réinitialisation, service d'envoi (SMTP) et limites d'envoi.
- [ ] Tester avec un compte de test, sur la version en ligne.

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
