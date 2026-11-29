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
| Cache/file | Redis (rate limiting, cache lecture, files légères) | Optionnel au démarrage, prévu. |
| Auth | JWT access/refresh, hash Argon2id | Sessions sécurisées, révocation par session. |
| Fichiers | Stockage local/S3-compatible derrière des liens temporaires | Uploads validés, stockage privé. |
| IA | Interface `ProviderAdapter` interchangeable | Fournisseur texte/vision swappable, coûts suivis. |
| Observabilité | Logs structurés JSON, métriques Prometheus, Sentry (sans données sensibles) | Cahier des charges §14. |
| Conteneurisation | Docker + docker-compose (dev/prod) | Environnements reproductibles. |
| Tâches différées | worker léger (RQ/Celery au besoin) | Ingestion RAG, exports, notifications. |

---

## 3. Organisation du dépôt

```
backend/
  app/
    core/                    # config (pydantic-settings), sécurité, DB session,
                             # erreurs, logging, constants, unités & devise
    modules/
      auth/                  # register, login, refresh, logout, reset password
      users/                 # profil, préférences, sessions, export/suppression
      agriculture/           # farms, plots, campaigns, plantings, activities,
                             # expenses, revenues, harvests, inventory, irrigation,
                             # analytics (calculs), weather
      health/                # diseases, prevention, nutrition, personal (opt-in)
      botanique/             # plants, names, benefits, preparations, warnings,
                             # identification (vision), reviews
      notifications/         # préférences, envoi, centre
      admin/                 # users mgmt, contenus/sources, stats, settings
      media/                 # upload, validation MIME/taille, liens temporaires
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
- `POST /refresh`, `POST /logout` (révocation de la session), `POST /password/forgot` et `/reset` (jetons à usage unique, expiration courte).
- OAuth Google/Facebook derrière un flag de configuration, désactivé par défaut au MVP.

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
- Botanique : plantes, noms locaux vérifiés (Wolof/Pulaar), bénéfices à 4 niveaux de preuve (alimentaire, traditionnel, études, clinique), préparations alimentaires/cosmétiques encadrées, précautions ou « sécurité non établie ».
- `POST /health/plants/identify` : upload d'image(s) → modèle vision via ProviderAdapter → candidats avec confiance + éléments observés + limites ; **aucune sortie ne valide la consommation** ; drapeau « vérification experte requise » en cas de confusion toxique possible.

### 4.5 ai (voir document 6)
- `POST /ai/chat` (streaming), `GET /ai/conversations`, gestion des messages ; journalisation `AIRequestLog` (modèle, version, tokens, coût, domaine) sans données privées dans les logs.

### 4.6 admin
- Gestion utilisateurs (rôles Utilisateur/Contributeur/Expert/Administrateur, statut actif/suspendu), recherche et pagination.
- Contenus : file éditoriale, registre des sources et licences, signalements, retrait rapide (statut suspendu).
- Statistiques : usage par module, utilisateurs actifs, questions IA par domaine, coûts IA agrégés.
- Paramètres : contacts d'urgence (SAMU 15 15, Allo Santé 111…), catégories de dépenses, unités, langues activées, quotas IA.

### 4.7 notifications & media
- Notifications par type (rappels agricoles, alertes de stock, contenus publiés) ; **aucun détail médical** dans le texte des notifications ni des logs.
- Media : validation taille/type MIME, réencodage images, stockage privé, URLs temporaires signées ; virus scan à prévoir selon hébergement.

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
| Brute force / abus | Rate limiting (Redis) par IP et par identifiant sur auth et IA ; quotas par utilisateur sur l'IA. |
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
- Métriques : latence par route, taux d'erreur, requêtes IA (tokens, coût), files d'attente.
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
