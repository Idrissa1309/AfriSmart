# Configuration manuelle requise pour AfriSmart

Pour la liste détaillée ordonnée de la Phase 0 à la Phase 5, les dépendances,
les preuves attendues et les critères d'acceptation, consulter
[CONFIGURATION_MANUELLE_PHASES_0_A_5.md](./CONFIGURATION_MANUELLE_PHASES_0_A_5.md).

Ce fichier recense uniquement les opérations qui exigent une action humaine, une facture, une validation juridique ou des identifiants que l’assistant ne peut pas fournir.

## 1. Google OAuth

### Étapes Google Cloud

1. Ouvrir Google Cloud Console.
2. Sélectionner ou créer le projet AfriSmart.
3. Configurer l’écran de consentement OAuth.
4. Ajouter les domaines et adresses e-mail autorisés.
5. Créer un identifiant OAuth de type application Web.
6. Ajouter les origines autorisées de l’environnement Web utilisé, par exemple `https://votre-domaine.example`.
7. Ajouter les URI de redirection imposés par Google pour l’implémentation actuelle.
8. Pour Android, créer ou vérifier l’empreinte SHA-1 du certificat de signature.
9. Associer cette empreinte à une application Android OAuth et conserver le même nom de package que l’application Flutter.

### Valeurs à renseigner

1. Conserver l’identifiant OAuth Web dans `AFRISMART_GOOGLE_OAUTH_CLIENT_ID`.
2. Ne jamais versionner le secret OAuth si aucun secret côté serveur n’est requis par cette implémentation.
3. Vérifier les variables Render et les valeurs du compose de production.
4. Redéployer l’API puis le client.

### Validation obligatoire

- Vérifier que `/api/v1/auth/google` apparaît dans OpenAPI.
- Tester connexion Google depuis le Web publié.
- Tester connexion Google depuis Android avec la bonne empreinte.
- Vérifier qu’un compte déjà existant peut être relié sans doublon.
- Refuser ou corriger tout fonctionnement avec une origine non attendue.

## 2. Base PostgreSQL Render

1. Vérifier que le service Render reste connecté à l’API.
2. Exécuter les migrations Alembic au déploiement.
3. Vérifier les données réellement présentes après migration.
4. Ne pas considérer les données SQLite de test comme des données de production.
5. Prévoir un plan payant si les sauvegardes logiques ou le PITR sont requis.

## 3. Sauvegardes et restauration

1. Renseigner les secrets GitHub requis par le workflow R2.
2. Renseigner la clé publique ou privée `age` selon la procédure du dépôt.
3. Renseigner les identifiants R2 et PostgreSQL nécessaires.
4. Activer le workflow de sauvegarde.
5. Lancer une sauvegarde réelle.
6. Effectuer une restauration dans une base jetable.
7. Vérifier les compteurs, migrations et données restaurées.
8. Documenter la règle de rétention et les responsables des tests.

## 4. Fournisseur email

1. Créer ou choisir un compte Resend.
2. Vérifier le domaine d’envoi.
3. Configurer les clés API dans Render.
4. Choisir l’adresse d’expéditeur.
5. Tester inscription, vérification email, mot de passe oublié et suppression.
6. Vérifier les délivrabilité, quota et redirection des bounces.

## 5. Contenus Santé/Botanique

1. Désigner les contributeurs autorisés.
2. Désigner au moins un expert pour validation.
3. Désigner les administrateurs responsables de publication.
4. Fournir des sources vérifiables pour chaque fiche.
5. Vérifier les catégories, noms locaux, traduction et orthographe.
6. Faire valider les précautions Santé/Botanique par une personne compétente.
7. Renseigner une date de prochaine révision réaliste.
8. Publier seulement après passage du workflow brouillon → révision → validation → publication.

## 6. Documents juridiques

1. Faire compléter les brouillons présents dans `docs/legal/`.
2. Déterminer l’identité du responsable de traitement.
3. Déterminer les durées de conservation.
4. Identifier les sous-traitants et transferts de données.
5. Faire relire les documents par un professionnel compétent.
6. Remplacer les mentions brouillon.
7. Lier les documents à l’inscription et enregistrer le consentement.
8. Conserver la preuve du consentement avec la date et la version.

## 7. Contacts d’urgence

1. Vérifier les numéros auprès des services compétents au Sénégal.
2. Vérifier les zones desservies.
3. Vérifier les horaires.
4. Désigner un responsable du maintien à jour.
5. Effectuer une revue périodique.
