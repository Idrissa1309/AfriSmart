# AfriSmart — Architecture Backend (Python + FastAPI + PostgreSQL)

Document 3/7. Décrit le service backend indépendant consommé par Flutter via une API REST versionnée sous `/api/v1/`. Conforme au Cahier des charges v2.0 §10.1, §11 et §12 : monolithe modulaire, règles métier et sécurité centralisées, aucune logique sensible dupliquée côté client.

---

## 1. Principes

1. **Backend indépendant** : validation, calculs, autorisations, intégrations et orchestration IA vivent ici. Le client Flutter n'est qu'un consommateur.
2. **Monolithe modulaire** : un seul déploiement au départ, modules découplés par domaine (auth, users, agriculture, health, botanique, ai, admin, notifications) — montée en charge progressive, pas de microservices avant besoin démontré.
3. **Règles métier testées** : les indicateurs (dépenses, recettes, résultat brut, coût/ha, rendement) et l'estimation d'irrigation (ETc = Kc × ET0) sont des fonctions déterministes de la bibliothèque métier, couvertes par des tests unitaires avec cas limites et unités compatibles. L'IA n'invente ni ne recalcule ces chiffres.
4. **Données typées** : montants `NUMERIC` avec devise explicite ; quantités avec unités ; conversions uniquement si définies.
5. **Sécurité à chaque requête** : authentification, RBAC et périmètre de propriété vérifiés côté serveur.

---

## 2. Stack technique

| Composant | Choix | Justification |
|---|---|---|
| Framework | FastAPI (Python 3.12) | Validation Pydantic, OpenAPI auto, async. |
| ORM | SQLAlchemy 2.0 (async) + Alembic | Migrations versionnées et testées. |
| Validation | Pydantic v2 (settings, schémas API) | Typage strict des entrées/sorties. |
| BDD | PostgreSQL 16 + PostGIS + pgvector | Relationnel ; géospatial (parcelles) ; embeddings RAG. |
| Cache/file | Redis (rate limiting, cache lecture, files légères) | Le rate limiting Redis est configurable ; mémoire en développement. |
| Auth | JWT access/refresh, hash Argon2id | Sessions sécurisées, révocation par session. |
| Fichiers | Stockage local/S3-compatible derrière des liens temporaires | Uploads validés, stockage privé. |
| IA | Interface `ProviderAdapter` interchangeable | Fournisseur texte/vision swappable, coûts suivis. |
| Observabilité | Logs structurés JSON, métriques Prometheus, Sentry (sans données sensibles) | Cahier des charges §14. |
| Conteneurisation | Docker + docker-compose (dev/prod) | Environnements reproductibles. |
| Tâches différées | worker léger (RQ/Celery au besoin) | Ingestion RAG, exports, notifications. |

---

## 3. Organisation du dépôt

L'arborescence ci-dessous décrit l'architecture cible, pas seulement les dossiers
déjà créés. À ce jour, les routeurs FastAPI exposés sont `auth`, `users`,
`agriculture`, `health`, `botany`, `ai`, `dashboard` et `notifications`. Les routeurs
dédiés `admin` et `media` sont prévus mais absents ; leurs endpoints sont identifiés
comme tels dans [la conception API](../api/conception-api.md).

Les modules sont séparés dans le code Python, mais les migrations Alembic `0001`
à `0006` créent des tables plates dans le schéma par défaut, sans schémas SQL
PostgreSQL par domaine. Ce choix garde les migrations compatibles avec SQLite pour
la suite de tests ; aucune migration de schémas PostgreSQL nommés n'est présente.

```
backend/
  app/
    core/                    # config (pydantic-settings), sécurité, DB session,
                             # erreurs, logging, constants, unités & devise
    modules/
      auth/                  # register, login, refresh, logout, reset password
      users/                 # profil, préférences, sessions, export/suppression
      dashboard/             # agrégats serveur et activités récentes génériques
      agriculture/           # farms, plots, campaigns, plantings, activities,
                             # expenses, revenues, harvests, inventory, irrigation,
                             # analytics (calculs), weather
      health/                # diseases, prevention, nutrition, personal (opt-in)
      botanique/             # plants, names, benefits, preparations, warnings,
                             # identification (vision), reviews
      notifications/         # boîte utilisateur, lecture et notifications éditoriales génériques
      admin/                 # prévu : statistiques et paramètres ; utilisateurs
                             # et contenus sont gérés par les modules actuels
      media/                 # prévu : upload, validation MIME/taille, liens temporaires
    ai/
      orchestrator/          # intention -> domaine -> permissions -> pipeline
      assistants/            # agriculture, santé, botanique, général
      retrieval/             # RAG : ingestion, chunking, embeddings, recherche
      providers/             # ProviderAdapter : openai-compatible, autres
      safety/                # garde-fous, classification urgence, abstention
    domain_services/         # calculs agricoles testés, irrigation ETc,
                             # incohérences de superficies, statuts éditoriaux
    integrations/
      weather/               # ANACIM ou fournisseur tiers (adaptateur)
      maps/                  # fournisseur cartographique (choix selon licences)
  migrations/ (Alembic)
  tests/
    unit/                    # domain_services surtout
    integration/             # API + base (compose de test)
    e2e/                     # parcours essentiels
  pyproject.toml
```

Règles de dépendances : les modules ne s'importent que via leurs interfaces publiques ; `ai/` consomme les lectures autorisées des modules (jamais les tables directement) ; `domain_services/` n'a aucune dépendance vers les routes.

---

## 4. Modules et responsabilités

### 4.1 auth
- `POST /register` : nom complet, email **ou** téléphone, mot de passe (politique de robustesse), consentements ; hash **Argon2id** ; compte en statut actif.
- `POST /login` : identifiant + mot de passe ; génère access (courte durée) et refresh (par session, révocable) ; anti brute force (limitation par IP/identifiant, délais progressifs).
- `POST /google` : vérifie côté serveur le jeton Google signé et son audience (`AFRISMART_GOOGLE_OAUTH_CLIENT_ID`), puis crée ou ouvre un compte Google. Un compte classique portant le même email n'est jamais lié automatiquement ; l'inscription Google exige l'acceptation des conditions.
- `POST /refresh`, `POST /logout` (révocation de la session), `POST /password/forgot` et `/reset` (jetons à usage unique, expiration courte). En staging/production, le jeton est envoyé par Resend à une adresse vérifiée ; les comptes sans adresse email vérifiée ne peuvent pas utiliser ce parcours.
- `POST /email/verification/request` et `/confirm` : vérification facultative depuis le profil, par code à usage unique à 6 chiffres. Elle ne bloque pas la connexion ; elle est exigée pour la récupération par email. Un changement d'adresse réinitialise le statut. Les comptes téléphone seul restent utilisables, mais ne peuvent pas récupérer leur accès par SMS.

### 4.2 users
- `GET/PATCH /users/me` : informations, langue, devise, unités, formats.
- Sessions actives (liste, révocation), changement de mot de passe.
- **Export des données personnelles** (archive téléchargeable) et **suppression** (procédure conforme loi 2008-12 / CDP, délais et traçabilité).

### 4.3 agriculture
- CRUD exploitations/parcelles/campagnes/plantations/activités/dépenses/recettes/récoltes/stocks/irrigations avec **périmètre propriétaire** : toute requête filtre par `owner_id` (et partages futurs via politique d'accès).
- Vérifications à l'écriture : unités connues, cohérences de superficies (somme des parcelles vs exploitation — alerte), dates cohérentes avec la campagne.
- **domain_services/agriculture_metrics** (pur, testé) :
  - `dépenses = somme des dépenses validées du périmètre` ;
  - `recettes = somme des recettes validées` ;
  - `résultat brut = recettes − dépenses` (coûts inclus précisés dans la réponse) ;
  - `coût/ha = dépenses ÷ surface concernée` (si connue) ;
  - `rendement = production ÷ surface` (unités compatibles, sinon refus explicite).
- **domain_services/irrigation** : `ETc = Kc × ET0` avec pluie efficace, stade de culture (Kc), surface, sol, efficacité du système ; retourne toujours les **hypothèses, unités, source météo, données manquantes** et l'avertissement « estimation indicative ».
- WeatherObservation / WeatherForecastReference : import depuis l'adaptateur météo (ANACIM ou tiers vérifié : couverture, quotas, licence) ou saisie manuelle.

### 4.4 health & botanique
- Lecture publique des contenus **publiés uniquement** (`statut=publié`), avec sources, auteur/réviseur, dates de publication et révision.
- Workflow éditorial : brouillon → en révision → validé → publié → suspendu → archivé ; transitions réservées aux rôles Contributeur/Expert/Administrateur, chaque transition horodatée (Review).
- Botanique (`/api/v1/botany`) : catalogue et workflow des fiches ; préparations sont des données de fiche, sans routes distinctes.
- Prévention, nutrition, routes de préparation distinctes et identification (`POST /health/plants/identify`) sont **prévues, non exposées par OpenAPI**. Aucune identification vision n'est actuellement fournie.

### 4.5 ai (voir document 6)
- `POST /ai/chat` (streaming), `GET /ai/conversations`, gestion des messages ; journalisation `AIRequestLog` (modèle, version, tokens, coût, domaine) sans données privées dans les logs.

### 4.6 admin
- Gestion actuelle des utilisateurs : `/api/v1/users` (recherche `q`, `limit`, `offset`) et `/api/v1/users/{id}/roles`.
- Contenus et sources : routes éditoriales sous `/api/v1/health/admin`, `/api/v1/health/sources` et `/api/v1/botany/admin`.
- Statistiques (`/api/v1/admin/stats`) et paramètres (`/api/v1/admin/settings`) sont **prévus, non exposés par OpenAPI**.

### 4.7 notifications & media
- Notifications serveur : événements à la publication des fiches santé et botaniques, liste par utilisateur et marquage comme lu. Les titres et messages restent génériques et ne contiennent jamais de détail médical.
- Dashboard : `GET /api/v1/dashboard/summary` centralise les compteurs ; les indicateurs de suivi santé ne sont comptés que si le consentement est actif. Les activités n'exposent ni titre ni contenu de notes ou conversations.
- Upload/media (validation, stockage privé, liens temporaires) : **prévu, aucun endpoint à ce jour**.

---

## 5. Sécurité (Cahier des charges §13)

| Exigence | Implémentation |
|---|---|
| HTTPS obligatoire | TLS terminé au reverse proxy ; HSTS. |
| Hashage mots de passe | Argon2id (paramètres documentés). |
| Sessions | JWT access (5–15 min) + refresh rotatif par session ; révocation côté serveur ; « Se souvenir de moi » allonge la durée du refresh. |
| Contrôle d'accès | Dépendances FastAPI par route (`require_auth`, `require_role(...)`, `scoped_to_owner`) — périmètre vérifié à chaque requête. |
| CSRF/XSS | API stateless avec Bearer ; Web : cookies uniquement si nécessaire avec SameSite + CSRF token ; sorties HTML jamais injectées. |
| Injection SQL | SQLAlchemy paramétré exclusivement ; pas de SQL concaténé. |
| Brute force / abus | Rate limiting Redis par IP à l'inscription, à la connexion et à la réinitialisation ; limite aussi par identifiant sur les demandes de reset ; quotas par utilisateur sur l'IA. |
| Fichiers | Liste blanche MIME, taille max, réencodage, stockage privé, liens temporaires. |
| Secrets | Hors du code et du dépôt (`pydantic-settings` + env/secrets manager) ; `.env` jamais committé. |
| Sauvegardes | Chiffrées, rétention documentée, **tests de restauration** planifiés. |
| Journalisation | `AuditLog` pour actions sensibles (rôles, publications, suppressions, exports) ; logs structurés sans données de santé. |
| Données de santé | Minimisation, consentements horodatés, cloisonnement strict ; aucun envoi de données sensibles à un fournisseur IA sans base légale et garanties (anonymisation avant prompt). |
| Conformité | Vérification au droit sénégalais : loi n° 2008-12 et exigences CDP ; registre des traitements à produire en phase 0. |

---

## 6. Erreurs API et observabilité

- Format d'erreur unique (voir docs/api/conception-api.md) : `code` stable, `message` utilisateur (localisable), `details` (champs de validation), `request_id`.
- Corrélation : `X-Request-Id` propagé client ↔ backend ↔ logs.
- Middleware HTTP JSON : horodatage UTC, niveau, méthode, route, statut et durée sans corps ni paramètres.
- Métriques opérationnelles : latence par route, taux d'erreur, requêtes IA (tokens, coût), files d'attente.
- Audit : `AuditLog` pour changements de rôles, transitions éditoriales, export et suppression de compte, avec identifiant d'acteur, entité et `request_id`.
- Confidentialité : aucun titre de fiche, contenu santé, note personnelle, message IA ou mot de passe dans les logs structurés.
- Sentry/erreurs : empreintes sans contenu utilisateur ; PII exclue des stack traces.

---

## 7. Déploiement (Docker)

```
infrastructure/docker/
  docker-compose.yml          # dev : api, postgres+postgis+pgvector, redis, worker
  docker-compose.prod.yml     # prod : api (uvicorn+gunicorn), reverse proxy TLS,
                              # postgres, redis, worker, volumes et backups
```

- Configuration externalisée (env) ; migrations Alembic exécutées au déploiement ; healthchecks (`/health`) ; environnement de **staging** avec données de test avant mise en production.
- En staging/production, définir `AFRISMART_RESEND_API_KEY` et `AFRISMART_EMAIL_FROM` (domaine expéditeur vérifié chez Resend) ; le service refuse de démarrer sans ces valeurs. Configurer aussi `AFRISMART_EMAIL_VERIFICATION_TOKEN_EXPIRE_MINUTES`, `AFRISMART_EMAIL_VERIFICATION_RATE_LIMIT_ATTEMPTS`, `AFRISMART_EMAIL_VERIFICATION_RATE_LIMIT_WINDOW_SECONDS` et `AFRISMART_EMAIL_VERIFICATION_SUBMISSION_RATE_LIMIT_ATTEMPTS` si les valeurs par défaut ne conviennent pas. Les limites d'inscription, de demande et de saisie des codes sont distribuées via Redis.
- Pour Google OAuth, créer un ID client OAuth Web dans Google Cloud Console, configurer `AFRISMART_GOOGLE_OAUTH_CLIENT_ID` dans Render et fournir le même ID au build Flutter via `--dart-define=GOOGLE_OAUTH_CLIENT_ID=...`. Pour Android, enregistrer `isow.idy.afri_smart` et l'empreinte SHA-1 de signature dans Google Cloud Console ; pour le Web, autoriser l'origine exacte du frontend. Le backend valide l'audience et l'adresse email vérifiée; aucune clé client secrète n'est embarquée dans Flutter.
- `/health` vérifie PostgreSQL et Redis avec un délai court ; `/health/live` indique uniquement que le processus HTTP répond. Le démarrage Docker applique encore les migrations pour rester compatible avec un service Render à instance unique ; avant tout déploiement multi-instance, exécuter `alembic upgrade head` en pré-déploiement (fonction disponible sur les Web Services Render payants), puis retirer les migrations de la commande de démarrage.
- Pour Render payant, le même découplage est activable sans modifier l'image : configurer `alembic upgrade head` comme commande de pré-déploiement, puis mettre `AFRISMART_MIGRATE_ON_STARTUP=false`. Sur le plan gratuit, laisser cette variable à `true` (pas de commande de pré-déploiement disponible).
- Sauvegarde BDD quotidienne chiffrée + restauration testée ; politique de rétention documentée.

## 8. Amorçage initial de l'administrateur

Après les migrations, définir temporairement `AFRISMART_ADMIN_BOOTSTRAP_TOKEN`
(au moins 32 caractères) dans l'environnement du backend puis exécuter
`python -m app.cli.bootstrap_admin`. Le CLI collecte l'identité et le mot de passe
de façon interactive, refuse toute création dès qu'un administrateur existe et
inscrit `admin.bootstrap` dans `AuditLog`. Le jeton est à retirer du gestionnaire
de secrets dès le succès ; s'il est conservé provisoirement, le remplacer par un
nouveau jeton aléatoire dans le gestionnaire de secrets puis redémarrer le backend.
L'existence de l'administrateur empêche tout nouvel amorçage. Le mot de passe
courant se renouvelle ensuite via le parcours de compte.
