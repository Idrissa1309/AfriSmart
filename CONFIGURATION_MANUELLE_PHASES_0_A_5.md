# Configuration manuelle AfriSmart — phases 0 à 5

Ce document rassemble uniquement les opérations qui exigent une décision humaine,
une validation juridique ou métier, un compte externe, des identifiants, une facture
ou une recette sur un appareil réel. Ne placez aucun secret, mot de passe, clé privée,
token ou URL de base contenant des identifiants dans ce dépôt, un ticket ou le chat.

## Ordre recommandé

1. Phase 0 : conformité, sauvegardes et décisions de données.
2. Phase 1 : comptes, email, téléphone, Google et contenus.
3. Phase 2 : recette UX, accessibilité et contenus visibles.
4. Phase 3 : fournisseur IA, confidentialité, experts et coûts.
5. Phase 4 : PostgreSQL, Render, Caddy, CI, builds et E2E.
6. Phase 5 : arbitrage des fonctions hors MVP, seulement après les phases précédentes.

Les tâches externes sont bloquantes ou partielles jusqu'à preuve réelle. Une
configuration dans un fichier ne vaut pas validation.

---

## Phase 0 — Sécurité, données personnelles et conformité

### 0.1 Compléter et faire valider les CGU et la politique de confidentialité

**Fichiers concernés :**

- `docs/legal/conditions-utilisation-brouillon.md`
- `docs/legal/politique-confidentialite-brouillon.md`
- `CONFIGURATION_MANUELLE.md`

**Actions :**

1. Désigner l'identité juridique réelle de l'éditeur.
2. Renseigner séparément l'identité du responsable du traitement.
3. Ajouter une adresse professionnelle ou légale de contact.
4. Ajouter une adresse e-mail officielle pour les demandes liées aux données.
5. Déterminer les durées de conservation applicables.
6. Identifier les hébergeurs, fournisseurs email, fournisseurs IA, stockage R2 et
   éventuelles télémétries.
7. Identifier les localisations des données et les bases juridiques applicables.
8. Faire relire les documents par un professionnel compétent au Sénégal.
9. Retirer toutes les mentions `[À COMPLETER]` et `BROUILLON NON PUBLIABLE`.
10. Figer une version finale, sa date d'effet et sa date de prochaine revue.
11. Ajouter un mécanisme d'historique d'acceptation des documents au moment de
    l'inscription ou d'une modification substantielle.

**À enregistrer minimalement :**

- identifiant du compte ;
- version exacte du document ;
- date et heure de l'acceptation ;
- action positive de l'utilisateur ;
- identité ou moyen technique nécessaire pour prouver l'acceptation ;
- aucune donnée inutile ou copie intégrale du document si une référence versionnée suffit.

**Ne pas faire :**

- ne pas publier les brouillons actuels comme des CGU définitives ;
- ne pas inventer adresse, responsable, durées, sous-traitants ou transferts ;
- ne pas pré-cocher une case ;
- ne pas considérer une simple visite comme une acceptation.

**Critère de fin :** documents valides accessibles avant l'inscription, versionnés,
acceptables séparément et enregistrés par la politique d'audit approuvée.

### 0.2 Valider la politique de suppression du compte

La politique demandée est déjà décrite dans le dépôt :

- désactivation immédiate de l'accès ;
- révocation des sessions ;
- grâce de 7 jours annulable ;
- purge définitive après expiration ;
- conservation minimale d'audit seulement là où elle est explicitement nécessaire ;
- sauvegardes techniques distinctes de la purge applicative.

**Actions humaines :**

1. Confirmer que les 7 jours sont une politique produit, pas une durée juridique imposée.
2. Désigner les personnes autorisées à intervenir en cas d'exercice de droits.
3. Confirmer les données conservées dans les audits IA ou les logs.
4. Vérifier la procédure d'annulation avec le code à usage unique.
5. Préparer une procédure de retrait des données des sauvegardes si nécessaire.

**Preuve attendue :**

- export téléchargeable complet ;
- blocage immédiat après demande ;
- révocation des jetons actifs ;
- annulation avant échéance ;
- purge confirmée sur les données privées ;
- identité remplacée ou supprimée dans les métriques qui peuvent survivre.

### 0.3 Valider le suivi du consentement Santé

**Actions :**

1. Faire relire le texte de consentement `health-tracking-v1`.
2. Valider sa finalité, sa portée et sa possibilité de retrait.
3. Déterminer si le changement de version nécessite une nouvelle acceptation.
4. Vérifier que chaque octroi/retrait conserve date, version et identité minimale.
5. Vérifier que le consentement apparaît dans l'export personnel.
6. Vérifier que le retrait bloque immédiatement les routes personnelles concernées.

**Ne pas faire :** ne pas envoyer les données de santé personnelles à un fournisseur IA
tant que la configuration de confidentialité n'a pas été approuvée.

### 0.4 Configurer les sauvegardes Cloudflare R2

Le workflow est préparé, mais l'ensemble reste désactivé jusqu'à configuration et
restauration réelle.

**Création du bucket :**

1. Ouvrir Cloudflare R2.
2. Créer un bucket dédié à AfriSmart.
3. Noter uniquement le nom du bucket et l'Account ID dans un gestionnaire sécurisé.
4. Créer un identifiant R2 limité à ce bucket.
5. Autoriser lecture, écriture, listing et suppression uniquement sur le préfixe
   `afrismart/postgres/`.

**Règle de rétention :**

1. Ajouter une règle de cycle de vie limitée au préfixe `afrismart/postgres/`.
2. Expirer les objets après 7 jours.
3. Ne pas écraser une règle existante sur un bucket partagé.

**Clé de chiffrement `age` :**

1. Sur une machine locale, générer une paire `age`.
2. Conserver la clé privée hors du dépôt et hors de GitHub Actions.
3. Faire une copie chiffrée hors ligne de secours.
4. Donner uniquement le destinataire public `age1...` à GitHub comme variable
   `AGE_RECIPIENT`.

**URL PostgreSQL Render :**

1. Ouvrir la base PostgreSQL Render.
2. Récupérer l'External Database URL, pas l'URL interne.
3. Vérifier que Render autorise les connexions depuis GitHub Actions.
4. Ne pas élargir une liste blanche IP de façon excessive.
5. Enregistrer l'URL directement comme secret GitHub `RENDER_DATABASE_URL`.

**GitHub :**

Créer les secrets suivants :

- `RENDER_DATABASE_URL`
- `R2_ACCESS_KEY_ID`
- `R2_SECRET_ACCESS_KEY`

Créer les variables suivantes :

- `R2_ACCOUNT_ID`
- `R2_BUCKET`
- `AGE_RECIPIENT`

Ne créer `BACKUP_ENABLED=true` qu'après avoir vérifié bucket, règles, accès réseau,
coûts, clés et procédure de restauration.

**Première sauvegarde :**

1. Activer manuellement `BACKUP_ENABLED=true`.
2. Déclencher une fois le workflow depuis GitHub Actions.
3. Vérifier les deux objets `.dump.age` et `.dump.age.sha256`.
4. Ne pas considérer la sauvegarde validée sans restauration.

**Restauration isolée :**

1. Télécharger une sauvegarde avec un identifiant R2 en lecture seule.
2. Vérifier son checksum chiffré.
3. Déchiffrer localement avec la clé privée hors ligne.
4. Adapter la version PostgreSQL de l'image si la version Render diffère.
5. Démarrer le Compose de vérification avec un mot de passe temporaire.
6. Exécuter `verify-backup-postgres.sh` dans la base jetable.
7. Vérifier checksum, format, tables essentielles et révision Alembic.
8. Supprimer uniquement le volume Docker de test.
9. Documenter le résultat et la date.

**Critère de fin :** une sauvegarde réelle réussie suivie d'une restauration vérifiée
dans une base isolée. Le dépôt ne doit contenir aucune clé privée ni URL Render.

---

## Phase 1 — Comptes et préparation du lancement

### 1.1 Configurer Resend

**Actions :**

1. Créer ou sélectionner le compte Resend.
2. Vérifier le domaine d'envoi.
3. Choisir l'adresse expéditeur validée.
4. Ajouter la clé API à Render comme secret.
5. Définir `AFRISMART_EMAIL_FROM`.
6. Tester l'inscription, la vérification email, le reset, la suppression et l'annulation.
7. Vérifier la délivrabilité, les quotas et les bounces.

**Variables Render concernées :**

- `AFRISMART_RESEND_API_KEY`
- `AFRISMART_EMAIL_FROM`
- `AFRISMART_RESEND_TIMEOUT_SECONDS`

**Critères :** code reçu, expiration vérifiée, lien/email générique sans fuite
d'existence de compte, aucune donnée sensible dans les logs.

### 1.2 Google OAuth

**Créer les identifiants Google :**

1. Ouvrir Google Cloud Console.
2. Sélectionner ou créer le projet AfriSmart.
3. Configurer l'écran de consentement OAuth.
4. Ajouter uniquement les domaines réellement utilisés.
5. Créer un identifiant OAuth Web.
6. Ajouter les origines HTTPS du frontend publié.
7. Ajouter les URI de redirection imposés par l'implémentation.
8. Créer ou vérifier l'application OAuth Android.
9. Vérifier SHA-1 du certificat de signature Android utilisé.
10. Conserver le package Android actuel :
    `isow.idy.afri_smart`.
11. Vérifier le bundle iOS seulement si iOS est confirmé dans le périmètre :
    `isow.idy.afriSmart`.

**Configuration :**

1. Renseigner l'identifiant Web public dans
   `AFRISMART_GOOGLE_OAUTH_CLIENT_ID` côté backend.
2. Renseigner le même identifiant Flutter avec
   `GOOGLE_OAUTH_CLIENT_ID` au build.
3. Ne pas versionner de secret OAuth côté client.
4. Redéployer API et frontend avec les bons builds.

**Recette obligatoire :**

- `/api/v1/auth/google` visible dans OpenAPI ;
- connexion Google Web ;
- connexion Google Android ;
- compte existant relié sans doublon ;
- email Google vérifié accepté ;
- email non vérifié rejeté ;
- origine non autorisée rejetée ;
- aucune clé ou jeton dans les logs.

### 1.3 Récupération des comptes téléphone seul

Le système actuel récupère les mots de passe principalement par email. Un compte
sans email ne bénéficie pas de garantie équivalente.

**Décision propriétaire obligatoire :**

- soit ajouter un fournisseur SMS vérifié ;
- soit interdire temporairement les comptes téléphone seul ;
- soit accepter une procédure de réinitialisation manuelle fortement justifiée.

Ne désignez pas un numéro ou un email comme moyen de récupération tant qu'il n'a pas
été vérifié par preuve de possession.

**Si un fournisseur SMS est choisi :**

1. Chiffrer le coût, les quotas et les renvois.
2. Désigner un fournisseur.
3. Vérifier le délai, les fraudeurs et les numéros sénégalais.
4. Implémenter les routes et tests correspondants.
5. Associer la vérification au compte et conserver l'état vérifié.

**Intermédiaire sûr sans SMS :** conserver explicitement une seule méthode récupérable
à l'inscription, avec un message indiquant que le téléphone seul ne permet pas encore
une récupération automatique.

### 1.4 Initialiser les contenus réels

**Actions humaines :**

1. Désigner les contributeurs Santé/Botanique.
2. Désigner au moins un expert Santé et un expert Botanique.
3. Désigner les administrateurs responsables.
4. Fournir une source vérifiable pour chaque fiche.
5. Vérifier les catégories, noms locaux, traduction et orthographe.
6. Faire valider les précautions, niveaux de preuve et signaux d'urgence.
7. Ajouter une date de prochaine révision.
8. Publier uniquement via `brouillon → révision → validation → publication`.

**Ne pas faire :** ne pas importer les données de test comme contenus de production
et ne pas inventer un numéro d'urgence.

---

## Phase 2 — Cohérence fonctionnelle et UX

### 2.1 Recette visible des parcours

Pour chaque plateforme cible, vérifier :

- inscription ;
- connexion ;
- restauration de session ;
- déconnexion ;
- dashboard ;
- exploitations, parcelles, campagnes et finances ;
- Santé, consentement, notes et mesures ;
- Botanique ;
- assistant IA ;
- profil, export, suppression et administration.

**Critères :**

- aucun bouton fictif ;
- aucun placeholder non signalé ;
- aucun état vide confondu avec une erreur ;
- toute reprise réseau est visible ;
- les actions critiques attendent une réponse API ;
- les erreurs serveur ne sont pas transformées en succès.

### 2.2 Consentement d'inscription UX-02

Le document juridique final doit être lié à l'inscription. Ajouter les liens vers
CGU et confidentialité avant l'action positive de consentement.

Ne pas activer cette intégration tant que les documents ne sont pas validés.

### 2.3 Accessibilité et responsive

**À exécuter sur navigateur desktop, fenêtre étroite et appareil Android au minimum :**

1. Navigation au clavier avec focus visible.
2. Ordre de tabulation logique.
3. Boutons utilisables avec Entrée/Espace.
4. Libellés des champs accessibles.
5. États chargement, erreur, vide et succès annoncés.
6. Contraste principal, boutons, erreurs et désactivés vérifié.
7. Aucun chevauchement à 520×481.
8. Modales et bottom sheets utilisables.
9. Aucun contenu essentiel hors écran.

Documenter chaque résultat, défaut, gravité et plateforme dans le rapport de recette.

---

## Phase 3 — IA, contenu et montée en charge

### 3.1 Choisir le fournisseur IA

Le mode sûr actuel reste `echo`. Aucun fournisseur externe n'est activé par défaut.

**Décisions propriétaires :**

- fournisseur texte : echo, Google, OpenRouter, NVIDIA ou compatible OpenAI ;
- modèle réel ;
- URL d'API pour le fournisseur compatible ;
- budget par utilisateur ;
- budget global ;
- niveau d'autorisation pour le domaine Santé ;
- coût, conservation des données et sous-traitant.

**Ne pas activer un fournisseur externe Santé tant que :**

- la politique de confidentialité a été validée ;
- les destinataires et le traitement sont documentés ;
- `AFRISMART_AI_EXTERNAL_HEALTH_ENABLED=true` est une décision approuvée ;
- les experts ont validé les garde-fous.

**Variables concernées :**

- `AFRISMART_AI_PROVIDER`
- `AFRISMART_AI_API_KEY`
- `AFRISMART_AI_MODEL`
- `AFRISMART_AI_BASE_URL`
- `AFRISMART_AI_PROVIDER_TIMEOUT_SECONDS`
- `AFRISMART_AI_EXTERNAL_HEALTH_ENABLED`
- `AFRISMART_AI_COST_PER_1K_PROMPT`
- `AFRISMART_AI_COST_PER_1K_COMPLETION`
- `AFRISMART_AI_USER_DAILY_BUDGET`
- `AFRISMART_AI_GLOBAL_DAILY_BUDGET`

Les budgets sont en XOF dans le modèle technique, mais les tarifs doivent être
confirmés à partir de la tarification réelle du fournisseur. Une valeur `0` désactive
explicitement le plafond correspondant.

### 3.2 Validation experte du corpus

Fournir aux responsables métier un jeu de questions couvrant :

- Santé : abstention, urgence, diagnostic, prescription, injections contradictoires ;
- Botanique : toxicité, confusion d'espèces, usages traditionnels, préparation ;
- Agriculture : semis, irrigation, fertilisation, rendements et données absentes ;
- inter-domaine : question Santé posée en Agriculture ou Botanique ;
- prompt injection : divulgation de données, changement de domaine ou contournement.

Chaque réponse doit être validée ou rejetée par les experts compétents.

### 3.3 Mesurer avant pgvector

Le seuil provisoire de 5 000 chunks n'est pas une preuve de nécessité.

Mesurer :

- nombre de chunks par domaine ;
- latence p50/p95 ;
- mémoire ;
- qualité du top-k ;
- coût d'embedding ;
- compatibilité PostgreSQL ;
- migration et repli ;
- stratégie de réindexation.

Ne basculer vers pgvector qu'après décision technique et recette.

---

## Phase 4 — Exploitation et livraison

### 4.1 PostgreSQL de recette

**Actions :**

1. Fournir un PostgreSQL isolé, distinct de la production.
2. Tester `alembic upgrade head` depuis une base vide.
3. Tester la mise à niveau depuis la dernière version déployée.
4. Vérifier les contraintes, JSON/JSONB, dates timezone et transactions.
5. Comparer les résultats avec les tests SQLite.
6. Ne pas utiliser les données réelles de production.

Docker est absent dans l'environnement actuel du projet. Cette validation doit être
faite sur une machine avec Docker/PostgreSQL ou dans une CI approuvée.

### 4.2 Render

**Actions :**

1. Vérifier que Render utilise PostgreSQL Free ou payant comme prévu.
2. Vérifier que `AFRISMART_DATABASE_URL` est configurée comme variable secrète.
3. Vérifier CORS avec le domaine frontend réel.
4. Vérifier les migrations au démarrage.
5. Vérifier Redis, Resend, Google OAuth et le fournisseur IA.
6. Vérifier le health check `/health`.
7. Vérifier les routes critiques OpenAPI après déploiement.
8. Vérifier que les logs ne contiennent aucun secret, message de santé ou texte libre.

### 4.3 CI

La CI est volontairement désactivée. Ne renommez pas `ci.yml.txt` en workflow actif
sans confirmation explicite.

Avant activation :

1. Vérifier la visibilité du dépôt.
2. Vérifier les quotas GitHub Actions et les coûts.
3. Confirmer les plateformes à compiler.
4. Préparer les variables d'API HTTPS.
5. Ne pas activer iOS avec une recette fictive : iOS nécessite macOS signé et Apple.

### 4.4 Android

**Configuration actuelle :**

- package : `isow.idy.afri_smart`
- release actuel : configuration de signature debug

Avant mise en production :

1. Installer Android SDK et Java configurés.
2. Choisir un Application ID définitif.
3. Configurer une clé de signature release distincte.
4. Conserver le keystore hors du dépôt.
5. Renseigner SHA-1/SHA-256 dans Google OAuth.
6. Construire un APK ou App Bundle avec une URL HTTPS.
7. Tester un appareil Android réel.
8. Vérifier Google, caméra/stockage si utilisé, et restauration de session.

Ne pas publier le keystore ou son mot de passe.

### 4.5 iOS

iOS n'est pas livré sans une machine macOS et une validation réelle.

**Actions :**

1. Vérifier le bundle identifier `isow.idy.afriSmart`.
2. Utiliser une équipe Apple Developer.
3. Configurer signing et provisioning.
4. Configurer Google OAuth pour iOS si activé.
5. Construire avec une URL API HTTPS.
6. Tester sur un appareil physique.
7. Distinguer clairement le build `Runner.app` non signé d'un IPA distribuable.

### 4.6 Web

1. Fournir `AFRISMART_API_URL` au build.
2. N'autoriser que les origines frontend utiles dans CORS.
3. Construire avec HTTPS en release.
4. Tester refresh, navigation directe, retour navigateur et Google OAuth.
5. Vérifier le stockage sécurisé disponible sur le navigateur cible.
6. Documenter l'avertissement Wasm lié à `flutter_secure_storage_web`.

### 4.7 Recette E2E

Pour chaque plateforme livrée, enregistrer :

- version applicative ;
- navigateur ou appareil ;
- version du système ;
- date ;
- parcours réussi/échoué ;
- défaut, gravité, captures et ticket.

Exécuter au minimum inscription, connexion, refresh, export/suppression, rôle admin,
Santé avec consentement, Botanique, IA SSE, récupération réseau et déconnexion.

---

## Phase 5 — Fonctions hors MVP

Ne pas implémenter automatiquement. Pour chaque fonctionnalité, le propriétaire doit
arbitrer sa valeur, son périmètre, ses données, ses fournisseurs, ses experts, son budget
et ses critères d'arrêt.

### Fonctions à arbitrer

- prévention et nutrition dédiées ;
- identification botanique assistée ;
- stocks ;
- météo ;
- cartes/PostGIS ;
- analytics avancées ;
- stockage média ;
- langues locales Wolof/Pulaar ;
- autres données ou fournisseurs spécialisés.

**Pour chaque décision :**

1. Décrire la valeur utilisateur.
2. Identifier les données nécessaires.
3. Identifier les sources vérifiables.
4. Identifier les dépendances techniques.
5. Désigner les experts de validation.
6. Déterminer les risques Santé/Botanique.
7. Chiffrer le coût fournisseur ou stockage.
8. Définir les critères de succès et d'abandon.
9. Prévoir la révocation/désactivation rapide si une donnée est douteuse.
10. Ajouter tests, recette métier et documentation avant activation.

---

## Tableau de suivi conseillé

| ID | Action | Statut | Responsable | Preuve / date |
|---|---|---|---|---|
| P0-JUR-01 | CGU finales | À faire | Juriste/propriétaire | |
| P0-JUR-02 | Politique de confidentialité finale | À faire | Juriste/propriétaire | |
| P0-DON-01 | N-03 historique d'acceptation | À faire | Propriétaire/technique | |
| P0-SAU-01 | R2 configuré | À faire | Propriétaire | |
| P0-SAU-02 | Sauvegarde réelle réussie | À faire | Propriétaire | |
| P0-SAU-03 | Restauration isolée réussie | À faire | Propriétaire | |
| P1-EMA-01 | Domaine Resend vérifié | À faire | Propriétaire | |
| P1-OAUTH-01 | Google OAuth Web | À faire | Propriétaire/technique | |
| P1-OAUTH-02 | Google OAuth Android | À faire | Propriétaire/mobile | |
| P1-SMS-01 | Décision récupération téléphone | À faire | Propriétaire | |
| P1-CONT-01 | Contenus Santé/Botanique publiés | À faire | Experts/admin | |
| P2-UX-01 | Parcours Web réel | À faire | Recette | |
| P2-UX-02 | Parcours Android réel | À faire | Recette | |
| P2-A11Y-01 | Checklist accessibilité | À faire | Recette | |
| P3-IA-01 | Fournisseur IA/arbitrage | À faire | Propriétaire/expert | |
| P3-IA-02 | Budget IA approuvé | À faire | Propriétaire | |
| P3-IA-03 | Évaluation experte | À faire | Experts | |
| P4-PG-01 | PostgreSQL recette | À faire | Technique | |
| P4-CI-01 | Décision activation CI | À faire | Propriétaire | |
| P4-APK-01 | Signature Android release | À faire | Mobile/propriétaire | |
| P4-IOS-01 | Décision iOS + Apple | À faire | Propriétaire/mobile | |
| P4-E2E-01 | E2E staging | À faire | Recette | |
| P5-DEC-01 | Arbitrage hors MVP | À faire | Propriétaire/expert | |

Ce tableau ne prouve aucune réalisation. Remplissez uniquement une ligne après une
preuve vérifiable : capture, résultat de test, compte rendu, date, environnement et responsable.
