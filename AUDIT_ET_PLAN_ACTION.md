# AfriSmart — Audit technique et plan d’action

**Date de l’audit :** 28 novembre 2026  
**Type d’audit :** revue statique, non destructive, sans exécution de tests, de build, de migrations ni de services  
**Périmètre :** `README.md`, `docs/`, `backend/`, `apps/client_flutter/`, `infrastructure/docker/`, `.github/workflows/ci.yml`  
**Statut de l’arbre de travail avant rédaction du présent rapport :** propre (`git status --short` sans sortie)  
**Modifications apportées pendant l’analyse :** aucune ; seul le présent fichier est créé à l’issue de l’audit.

---

## 1. Objet, méthode et limites

Cet audit a pour objectif de décrire l’état réel du projet AfriSmart, d’identifier les écarts entre la documentation cible et l’implémentation, puis de proposer un plan d’action exécutable.

La méthode retenue est **exclusivement statique** : lecture des sources, des configurations, des migrations, des tests et de la documentation. Aucune commande susceptible d’écrire dans la base de données, de générer des artefacts `.pyc`, de modifier `pubspec.lock`, de lancer un serveur ou de démarrer Docker n’a été exécutée.

**Conséquence importante :** aucun résultat de test, de compilation ou de démarrage n’est affirmé dans ce rapport. Les nombres de tests indiqués sont des **définitions découvertes par lecture**, pas des tests exécutés ni des tests réussis.

Légende des statuts utilisés ci-après :

| Statut | Signification |
|---|---|
| **Confirmé** | Écart ou défaut directement observable dans le code, la configuration ou la documentation. |
| **Risque** | Situation susceptible de provoquer un incident, mais dont l’effet exact dépend de l’environnement ou d’une exécution non réalisée ici. |
| **Recommandation** | Amélioration conseillée, sans anomalie bloquante identifiée. |
| **Non vérifié** | Point nécessitant une commande, un environnement ou une validation humaine non autorisés pendant cet audit. |

---

## 2. Synthèse exécutive

Le projet est **fonctionnellement beaucoup plus avancé que ne le laisse entendre le README**. Le backend expose déjà six groupes de routes (`auth`, `users`, `agriculture`, `health`, `botany`, `ai`) et cinq migrations Alembic ; le client Flutter contient les parcours landing, authentification, tableau de bord, agriculture, santé, botanique, assistant IA, profil, paramètres et administration.

La qualité globale de la structure est bonne : séparation par modules, async SQLAlchemy, migrations versionnées, DTO Freezed, Riverpod, GoRouter, design system, i18n, garde-fous IA et tests nombreux. Le projet n’est toutefois **pas prêt pour une mise en production non supervisée** : plusieurs écarts confirmés doivent être corrigés en priorité, notamment un double ajout de rôle à l’inscription, l’absence de continuité des conversations IA, une source de vérité incohérente pour les numéros d’urgence et des valeurs de sécurité par défaut trop permissives.

**Verdict :** socle solide, phase 1 dépassée dans le code, documentation et industrialisation en retard, correctifs bloquants à traiter avant toute recette ou déploiement.

### Indicateurs statiques

| Indicateur | Observation |
|---|---|
| Routers backend enregistrés | 6 groupes sous `/api/v1` + `/health` |
| Migrations Alembic | 5 révisions : `0001` → `0005` |
| Définitions de tests backend | 63 découvertes statiquement dans `backend/tests/` |
| Définitions de tests Flutter | 48 découvertes statiquement dans `apps/client_flutter/test/` |
| Résultats de tests | **Non vérifiés** : aucun test exécuté |
| CI | Présente ; backend `pytest`, Flutter `analyze` + `test` ; aucun build ni déploiement |
| Anomalies confirmées | 10 |
| Risques identifiés | 10 |
| Recommandations majeures | 7 |
| Points non vérifiés | 9 |

---

## 3. État des lieux par composant

| Composant | État observé | Commentaire |
|---|---|---|
| Backend FastAPI | Implémenté | `app/main.py` enregistre `auth`, `users`, `agriculture`, `health`, `botany`, `ai` et exposant `/health`. |
| Modèle de données | Implémenté | Tables pour comptes, rôles, sessions, agriculture, santé, botanique, IA et suivi personnel. |
| Migrations | Implémentées | `0001_initial`, `0002_agriculture`, `0003_health`, `0004_botanical`, `0005_ai`. |
| Sécurité | Partiellement durcie | Argon2id, JWT, refresh rotatif, audit ; secrets par défaut et rate limit local à revoir. |
| IA | Implémentée mais incomplète | Orchestrateur, RAG cloisonné, providers, abstention, urgence, logs ; continuité de conversation absente. |
| Client Flutter | Implémenté | Navigation, écrans métier, états vides, filtres, formulaires, SSE, thèmes et l10n générée. |
| Tests | Nombreux mais non exécutés | 63 définitions backend, 48 définitions Flutter ; couverture réelle non mesurée. |
| Docker | Minimal | PostgreSQL/pgvector, Redis et API ; absence de compose production, de healthcheck API et de sauvegarde. |
| CI | Partielle | Tests et analyse uniquement ; pas de build Web/Android/iOS ni de staging. |
| Documentation | Riche mais obsolète | Conception détaillée, mais README et certaines specs ne reflètent plus l’implémentation. |

---

## 4. Conformité documentation ↔ implémentation

| Domaine | Cible documentée | État du code | Statut |
|---|---|---|---|
| Socle | Phase 1 « socle MVP » | Phases 2 à 5 déjà présentes dans les routers et migrations | **Confirmé** — documentation obsolète |
| Tests | README : 16 tests backend / 11 tests Flutter | 63 / 48 définitions statiques | **Confirmé** — chiffres obsolètes |
| Auth | Register/login/refresh/logout/reset/RBAC | Présent ; double ajout du rôle `user` | **Confirmé** — anomalie |
| Agriculture | CRUD, indicateurs, irrigation | Présent ; stocks, météo et PostGIS non livrés | **Confirmé** — périmètre partiel |
| Santé | Maladies, sources, contacts, prévention, nutrition | Maladies/sources/contacts/personnel présents ; pas d’endpoints prevention/nutrition | **Confirmé** — écart |
| Botanique | Plantes, préparations, identification | Plantes et workflow présents ; identification absente | **Confirmé** — écart |
| IA | `conversation_id?` et `done` avec message final | Champ accepté mais ignoré ; `message_id: None` | **Confirmé** — anomalie |
| IA/RAG | Sources chargées dans le corpus | Réindexation uniquement via endpoint admin | **Confirmé** — anomalie opérationnelle |
| Urgence | SAMU `15 15` dans les specs | `15 15 15` dans code, tests, UI et ARB | **Confirmé** — incohérence de source de vérité |
| Dashboard | `GET /dashboard/summary` documenté | Agrégation faite côté Flutter à partir d’endpoints existants | **Risque** — duplication de logique métier côté client |
| Notifications | Centre + endpoints documentés | Feuille modale locale, toujours vide | **Confirmé** — écart |
| Administration | Stats, settings, file éditoriale centralisée | Gestion users + endpoints admin par module ; pas de stats/settings génériques | **Confirmé** — écart partiel |
| Infrastructure | PostgreSQL + PostGIS + pgvector, Redis actif | pgvector présent ; PostGIS absent ; Redis non utilisé | **Confirmé** — écart |
| CI/CD | Build Web/mobile + staging prévus | `pytest`, `flutter analyze`, `flutter test` uniquement | **Confirmé** — écart |

---

## 5. Anomalies confirmées

| ID | Anomalie | Preuve | Impact | Sévérité | Statut |
|---|---|---|---|---|---|
| C-01 | Double ajout du rôle `user` à l’inscription | `backend/app/modules/auth/service.py:122-131` exécute deux fois la sélection et `user.roles.append(role)` ; `UserOut.from_user` utilise `user.role_codes` (`users/schemas.py:26`) | Réponse `roles` attendue `["user"]` mais alimentée par deux entrées identiques ; le test `test_register_login_me_refresh_logout` (`tests/test_auth.py:33`) est incompatible avec le code | Élevée | **Confirmé** |
| C-02 | README non synchronisé | `README.md:44,56,58` annonce 16 tests backend, 11 tests Flutter et « socle MVP livré (phase 1) » alors que routers et migrations des phases 2-5 existent | Orientation erronée des contributeurs et de la recette | Moyenne | **Confirmé** |
| C-03 | Continuité IA non implémentée | `ai/router.py:25` déclare `conversation_id`, mais `chat()` ignore ce champ et appelle `run_chat()` sans lui le transmettre (`ai/router.py:136`) ; `orchestrator.py:132` crée toujours une nouvelle conversation ; `done.message_id` vaut `None` (`ai/router.py:160`) | L’historique est consultable mais une conversation rechargée ne peut pas être poursuivie | Élevée | **Confirmé** |
| C-04 | Numéros d’urgence incohérents | Docs : SAMU `15 15` (`produit-ux-ui.md:238`, `ia-rag.md:101`, `conception-api.md:81`) ; code/UI/tests : `15 15 15` (`ai/safety.py:32`, `app_fr.arb:230`, `test_ai.py:255`, `health_widget_test.dart:120`) | Risque d’information d’urgence erronée selon la source consultée | Élevée | **Confirmé** |
| C-05 | Corpus RAG non initialisé automatiquement | `reindex_rag()` n’est appelé que par `POST /ai/admin/reindex` (`ai/router.py:222-224`) ; aucun appel dans `main.py` ; les tests appellent explicitement l’endpoint (`test_ai.py:99`) | Sur une base neuve, les domaines spécialisés répondent par abstention jusqu’à réindexation manuelle | Élevée | **Confirmé** |
| C-06 | Endpoints documentés absents | Aucun router pour `/dashboard/summary`, `/notifications`, `/admin/settings`, `/admin/stats`, `/health/prevention`, `/health/nutrition`, `/health/plants/identify` dans `backend/app/modules/` | Écarts fonctionnels entre specs API et API réelle ; l’UI peut comporter des onglets sans source serveur | Moyenne | **Confirmé** |
| C-07 | Redis provisionné mais inutilisé | `docker-compose.yml:21-25` démarre Redis ; seul `core/rate_limit.py:3` mentionne Redis dans un commentaire ; le limiteur réel est un dict mémoire | Rate limiting non distribué, pertes au redémarrage, incohérence multi-processus | Élevée | **Confirmé** |
| C-08 | Valeurs de sécurité par défaut permissives | `config.py:7-15` : `environment=development`, `jwt_secret=dev-secret-change-me`, `cors_origins=["*"]` ; `docker-compose.yml:34` : `AFRISMART_JWT_SECRET: change-me-in-prod` | Exploitation possible si ces valeurs sont conservées en staging/production | Élevée | **Confirmé** |
| C-09 | CI ne couvre pas le build ni le déploiement | `.github/workflows/ci.yml:9-39` exécute uniquement installation, `pytest`, `flutter pub get`, `flutter analyze`, `flutter test` | Non-conformité au plan de phases qui prévoit build Web/mobile et staging | Moyenne | **Confirmé** |
| C-10 | Mélange de datetimes naïves et timezone-aware | Colonnes `DateTime(timezone=True)` dans les modèles/migrations ; `datetime.utcnow()` utilisé dans `ai/router.py:205` et `ai/orchestrator.py:147,149` ; fallback naïf dans `ai/retrieval.py:54,81` | Risque d’erreur d’écriture sous PostgreSQL/asyncpg et d’incohérence des horodatages | Moyenne | **Confirmé** au niveau du code |

> Note sur C-01 : l’effet d’exécution n’a pas été mesuré puisque `pytest` n’a pas été lancé. Le défaut de code, lui, est directement visible et la divergence avec l’assertion du test l’est également.

---

## 6. Risques potentiels

| ID | Risque | Élément déclencheur | Statut |
|---|---|---|---|
| R-01 | Erreur runtime sur PostgreSQL liée aux datetimes naïves | C-10 ; SQLite de test peut masquer le problème | **Risque** — à vérifier avec une migration et des écritures sur PostgreSQL |
| R-02 | RAG non scalable et hors architecture cible | `retrieval.py:127-135` charge tous les chunks et calcule un score lexical en Python ; pgvector est provisionné mais non utilisé | **Risque** |
| R-03 | Détection d’urgence fragile | `safety.py:67-69` compare des sous-chaînes après simple mise en minuscule ; variantes accentuées ou paraphrasées peuvent être manquées | **Risque** |
| R-04 | Fournisseur IA bloquant l’event loop | `providers.py:76` utilise `httpx.post` synchrone dans un chemin appelé depuis un endpoint async | **Risque** — uniquement si `openai-compatible` est activé |
| R-05 | Absence de quotas IA et de contrôle de coût | Aucun middleware de quota ; `ai/admin/logs` enregistre les coûts mais ne les limite pas | **Risque** |
| R-06 | API inaccessible sur mobile ou en production | `app_config.dart:2-5` utilise `localhost:8000` par défaut | **Risque** |
| R-07 | Dérive des fichiers l10n générés | `lib/app/l10n/generated/*` est versionné ; `app_fr.arb` existe ; aucune étape CI de régénération | **Risque** |
| R-08 | Isolation faible des tests backend | `tests/conftest.py:20-27` utilise une base session-scoped partagée ; aucune transaction par test | **Risque** |
| R-09 | Exposition d’infrastructure en développement | Ports 5432/6379/8000 publiés, identifiants DB fixes, aucun healthcheck API, pas de backup | **Risque** |
| R-10 | Recette multiplateforme non couverte | Aucun test E2E Web/Android/iOS dans le dépôt ; CI Ubuntu ne peut pas produire d’IPA | **Risque** |

---

## 7. Recommandations transverses

| ID | Recommandation | Justification | Statut |
|---|---|---|---|
| REC-01 | Établir une source de vérité unique pour les contacts d’urgence, avec validation par une autorité sénégalaise, puis propager la valeur dans API, UI, ARB, tests et docs | Évite une information critique contradictoire | **Recommandation** |
| REC-02 | Ajouter un garde-fou de démarrage qui refuse `production` si secret faible, CORS `*` ou environnement non défini | Empêche un déploiement sécurisé par défaut | **Recommandation** |
| REC-03 | Distinguer explicitement « phase livrée », « partiellement livrée » et « différée » dans README et specs | La documentation est un outil de recette, pas seulement un historique | **Recommandation** |
| REC-04 | Déplacer les agrégations du dashboard côté backend si elles deviennent des règles métier | Le document d’architecture impose la logique sensible côté serveur | **Recommandation** |
| REC-05 | Remplacer la recherche RAG lexicale par une recherche pgvector lorsque le corpus dépasse un petit volume | Cohérent avec l’image `pgvector/pgvector:pg16` déjà retenue | **Recommandation** |
| REC-06 | Ajouter une procédure d’amorçage admin contrôlée et auditable | Les tests attribuent le rôle admin par accès direct en base, ce qui n’est pas reproductible en environnement réel | **Recommandation** |
| REC-07 | Documenter les décisions Phase 0 encore ouvertes (fournisseurs, langues, quotas, conservation, hébergement) | `plan-phases-recette.md:114-123` les liste toujours comme à confirmer | **Recommandation** |

---

## 8. Éléments non vérifiés

| Élément | Raison | Action nécessaire |
|---|---|---|
| Résultat de `pytest` | Aucun test exécuté pour préserver l’environnement | Exécuter en environnement isolé après correctifs |
| Résultat de `flutter analyze` | Aucune analyse exécutée | Exécuter avec le SDK cible |
| Résultat de `flutter test` | Aucun test exécuté | Exécuter avec le SDK cible |
| Build Web/Android/iOS | Aucun build exécuté ; iOS nécessite un runner macOS | Ajouter au CI puis lancer en environnement dédié |
| Démarrage Docker | Aucun service démarré | `docker compose config` puis démarrage en environnement de test |
| Application réelle des migrations sur PostgreSQL | Tests prévus sur SQLite via `conftest.py` | Valider sur PostgreSQL 16 + pgvector |
| Comportement exact des datetimes naïves sous asyncpg | Dépend du pilote et du type de colonne | Test d’écriture dédié sur PostgreSQL |
| Restauration de sauvegarde | Aucune procédure de backup exécutable trouvée | Définir puis tester une restauration |
| Compatibilité appareils réels/navigateurs | Nécessite devices et navigateurs | Recette manuelle multiplateforme |

---

## 9. Inventaire statique des tests

| Emplacement | Définitions découvertes | Nature observée | Résultat |
|---|---:|---|---|
| `backend/tests/test_auth.py` | 8 | Intégration API/auth | Non vérifié |
| `backend/tests/test_users.py` | 6 | Profil, sessions, admin | Non vérifié |
| `backend/tests/test_agriculture.py` | 10 | CRUD, indicateurs, cas limites | Non vérifié |
| `backend/tests/test_health.py` | 7 | Workflow, sources, contacts | Non vérifié |
| `backend/tests/test_botany.py` | 7 | Workflow, preuves, filtres | Non vérifié |
| `backend/tests/test_personal_health.py` | 5 | Consentement et vie privée | Non vérifié |
| `backend/tests/test_irrigation.py` | 7 | Calcul ETc et endpoint | Non vérifié |
| `backend/tests/test_ai.py` | 9 | Domaines, RAG, urgence, logs | Non vérifié |
| `backend/tests/test_security.py` | 4 | Hash, JWT, tokens | Non vérifié |
| **Total backend** | **63** | — | **Non vérifié** |
| `apps/client_flutter/test/` | 48 | Unitaires + widgets | Non vérifié |
| **Total Flutter** | **48** | — | **Non vérifié** |

Les tests AI couvrent l’abstention, l’escalade urgence et l’anti-fuite inter-corpus. Ils **ne couvrent pas la continuation d’une conversation existante**, ce qui confirme l’écart C-03 du point de vue de la spécification.

---

## 10. Plan d’action détaillé

Les estimations de complexité sont qualitatives : **Faible**, **Moyenne**, **Élevée**. Les priorités sont **P0** (bloquant avant recette), **P1** (avant production) et **P2** (industrialisation).

### A-01 — Corriger le double ajout du rôle `user`

- **Description :** supprimer le second bloc de sélection/ajout du rôle dans `register()` et garantir une attribution idempotente.
- **Fichiers/modules :** `backend/app/modules/auth/service.py`, `backend/tests/test_auth.py`.
- **Manipulations :** conserver un seul `select(Role)`/`append(role)` ; envisager une affectation défensive `user.roles = [role]` ; ajouter une assertion `roles == ["user"]` sur `/register` et `/users/me`.
- **Dépendances :** aucune.
- **Tests :** `pytest -k register` ; contrôle manuel de la réponse JSON d’inscription.
- **Résultat attendu :** un nouvel utilisateur possède exactement un rôle `user`, sans duplicata sérialisé.
- **Priorité :** P0.
- **Complexité :** Faible.

### A-02 — Harmoniser les numéros d’urgence

- **Description :** choisir une valeur officielle unique pour SAMU/Allo Santé, puis l’appliquer partout.
- **Fichiers/modules :** `docs/specifications/produit-ux-ui.md`, `docs/architecture/ia-rag.md`, `docs/api/conception-api.md`, `backend/app/ai/safety.py`, `backend/tests/test_ai.py`, `backend/tests/test_health.py`, `apps/client_flutter/lib/app/l10n/app_fr.arb`, `apps/client_flutter/test/*`.
- **Manipulations :** validation humaine de la source ; mise à jour de la constante backend, des chaînes l10n, des fixtures de test et des docs ; régénération des fichiers l10n.
- **Dépendances :** décision métier / autorité de santé.
- **Tests :** `pytest -k emergency` ; `flutter test` sur les tests Santé et Assistant ; relecture des docs.
- **Résultat attendu :** un seul numéro par service dans tous les artefacts, avec mention de la source validée.
- **Priorité :** P0.
- **Complexité :** Faible.

### A-03 — Rétablir la continuité des conversations IA

- **Description :** utiliser `conversation_id` pour poursuivre une conversation existante appartenant à l’utilisateur, et renvoyer les identifiants de message dans l’événement `done`.
- **Fichiers/modules :** `backend/app/modules/ai/router.py`, `backend/app/ai/orchestrator.py`, `apps/client_flutter/lib/features/ai_assistant/data/ai_api.dart`, `apps/client_flutter/lib/features/ai_assistant/providers/ai_providers.dart`, `apps/client_flutter/lib/features/ai_assistant/presentation/chat_page.dart`, `backend/tests/test_ai.py`.
- **Manipulations :** transmettre l’identifiant au `run_chat` ; vérifier propriété et `deleted_at` ; ajouter les messages à la conversation au lieu d’en créer une ; transmettre `conversation_id` dans `sendChat` ; renseigner `message_id`.
- **Dépendances :** aucune ; A-05 recommandée pour les horodatages.
- **Tests :** nouveau test « deux tours dans la même conversation » ; test de refus d’une conversation appartenant à un autre utilisateur ; test Flutter de poursuite après rechargement de l’historique.
- **Résultat attendu :** `/ai/conversations/{id}` contient les messages des deux tours ; l’UI continue la conversation rechargée.
- **Priorité :** P0.
- **Complexité :** Moyenne.

### A-04 — Fiabiliser le cycle de vie du corpus RAG

- **Description :** garantir qu’un environnement neuf dispose d’un corpus indexé sans action administrative manuelle, sans réindexer à chaque requête.
- **Fichiers/modules :** `backend/app/main.py`, `backend/app/ai/retrieval.py`, `backend/app/modules/ai/router.py`, `backend/migrations/`, `backend/tests/test_ai.py`, `README.md`.
- **Manipulations :** ajouter un mécanisme d’amorçage idempotent au démarrage ou une migration de données dédiée ; conserver l’endpoint admin pour rafraîchissement ; documenter la procédure et les conditions de réindexation automatique après publication.
- **Dépendances :** décision sur le déclencheur (startup, publication, tâche planifiée).
- **Tests :** test sur base neuve « premières questions agricoles sourcées sans appel admin manuel » ; test d’idempotence de la réindexation.
- **Résultat attendu :** aucune abstention par défaut de corpus sur une installation conforme ; réindexation sans duplication.
- **Priorité :** P0.
- **Complexité :** Moyenne.

### A-05 — Normaliser les horodatages timezone-aware

- **Description :** remplacer les `datetime.utcnow()` et fallbacks naïfs par des `datetime.now(timezone.utc)`.
- **Fichiers/modules :** `backend/app/ai/router.py`, `backend/app/ai/orchestrator.py`, `backend/app/ai/retrieval.py`.
- **Manipulations :** harmoniser avec `core/editorial.py` et `core/security.py` ; ajouter un utilitaire partagé si nécessaire.
- **Dépendances :** aucune.
- **Tests :** test d’écriture sur PostgreSQL ; test de suppression de conversation ; test de publication avec `published_at` absent.
- **Résultat attendu :** aucune valeur naïve écrite dans une colonne `timestamptz`.
- **Priorité :** P0.
- **Complexité :** Faible.

### A-06 — Durcir la configuration de production

- **Description :** empêcher le démarrage en production avec secret par défaut, CORS wildcard ou environnement absent.
- **Fichiers/modules :** `backend/app/core/config.py`, `backend/app/main.py`, `infrastructure/docker/docker-compose.yml`, `README.md`, `.github/workflows/ci.yml`.
- **Manipulations :** validation Pydantic conditionnelle ; secret minimal et liste d’origines explicite ; retirer `dev_token` hors développement ; fournir un modèle de variables d’environnement sans valeurs réelles ; restreindre l’exposition des ports DB/Redis.
- **Dépendances :** décision d’hébergement et de gestion des secrets.
- **Tests :** test de refus de démarrage avec configuration invalide ; test CORS en environnement de recette.
- **Résultat attendu :** aucune valeur « dev » utilisable en staging/production.
- **Priorité :** P1.
- **Complexité :** Moyenne.

### A-07 — Remplacer le rate limiting local par Redis

- **Description :** rendre la limitation distribuée et ajouter des quotas IA par utilisateur.
- **Fichiers/modules :** `backend/app/core/rate_limit.py`, `backend/app/core/config.py`, `backend/app/modules/auth/service.py`, `backend/app/modules/ai/router.py`, `infrastructure/docker/docker-compose.yml`.
- **Manipulations :** implémenter l’interface `allow(key, ...)` avec Redis et TTL atomique ; conserver l’implémentation mémoire pour les tests locaux ; ajouter healthcheck Redis et `depends_on` ; ajouter quota sur `/ai/chat`.
- **Dépendances :** A-06 pour la configuration ; Redis disponible.
- **Tests :** test de dépassement sur deux processus ou deux instances ; test de persistance du compteur après redémarrage ; test 429 sur IA.
- **Résultat attendu :** comptage cohérent entre instances et quota IA effectif.
- **Priorité :** P1.
- **Complexité :** Moyenne.

### A-08 — Sécuriser et rendre non bloquant le provider OpenAI-compatible

- **Description :** éviter un appel HTTP synchrone dans le chemin async et cadrer les erreurs fournisseur.
- **Fichiers/modules :** `backend/app/ai/providers.py`, `backend/app/ai/orchestrator.py`, `backend/tests/test_ai.py`.
- **Manipulations :** utiliser `httpx.AsyncClient` et `await`, ou `run_in_executor` ; ajouter timeout, gestion d’erreur et journalisation `outcome` cohérente ; ne jamais renvoyer le contenu du prompt dans les logs.
- **Dépendances :** décision d’activation du fournisseur.
- **Tests :** test avec serveur HTTP factice ; test de timeout ; vérification de l’absence de contenu sensible dans `AiRequestLog`.
- **Résultat attendu :** l’event loop reste disponible et un échec fournisseur produit une réponse contrôlée.
- **Priorité :** P1.
- **Complexité :** Moyenne.

### A-09 — Fournir un amorçage administrateur contrôlé

- **Description :** remplacer l’attribution directe en base par une procédure documentée, auditable et utilisable en environnement réel.
- **Fichiers/modules :** `backend/app/modules/users/router.py`, `backend/app/core/`, `backend/migrations/`, `README.md`, `docs/architecture/backend-fastapi.md`.
- **Manipulations :** script CLI ou variable d’amorçage unique ; refus d’exécution si un admin existe déjà ; audit `admin.bootstrap` ; documentation de la rotation du secret d’amorçage.
- **Dépendances :** A-06.
- **Tests :** test « premier admin créé puis amorçage désactivé » ; test d’audit.
- **Résultat attendu :** première administration possible sans modification manuelle de la base.
- **Priorité :** P1.
- **Complexité :** Moyenne.

### A-10 — Synchroniser README et specifications

- **Description :** aligner les annonces de phase, les counts de tests, les endpoints disponibles et les limites connues.
- **Fichiers/modules :** `README.md`, `docs/api/conception-api.md`, `docs/specifications/plan-phases-recette.md`, `docs/architecture/backend-fastapi.md`.
- **Manipulations :** indiquer « phases 1-5 partiellement livrées » ; corriger 16/11 vers les counts réels après exécution ; marquer explicitement les endpoints absents comme « prévus » ; documenter le choix tables plates vs schémas SQL.
- **Dépendances :** A-01 à A-04 pour les faits définitifs.
- **Tests :** relecture croisée docs/code ; vérification des exemples de commandes.
- **Résultat attendu :** aucune affirmation documentaire contredite par le dépôt.
- **Priorité :** P1.
- **Complexité :** Faible.

### A-11 — Fiabiliser la configuration client Flutter et la l10n

- **Description :** éviter `localhost` comme valeur par défaut sur mobile et garantir la régénération des localisations.
- **Fichiers/modules :** `apps/client_flutter/lib/core/config/app_config.dart`, `apps/client_flutter/lib/app/l10n/`, `apps/client_flutter/pubspec.yaml`, `.github/workflows/ci.yml`, `README.md`.
- **Manipulations :** exiger `--dart-define` par flavour ; documenter `10.0.2.2` pour l’émulateur Android et une URL HTTPS pour un appareil ; ajouter une étape CI de régénération ou de vérification des fichiers générés.
- **Dépendances :** décision d’hébergement (A-06).
- **Tests :** `flutter analyze` ; `flutter test` ; build Web et APK avec `--dart-define`.
- **Résultat attendu :** URL correcte par cible et fichiers l10n générés synchronisés avec l’ARB.
- **Priorité :** P1.
- **Complexité :** Faible.

### A-12 — Arbitrer les fonctionnalités documentées non livrées

- **Description :** décider, pour chaque endpoint absent, entre implémentation, retrait de la doc ou report explicite.
- **Fichiers/modules :** `backend/app/modules/dashboard/`, `backend/app/modules/notifications/`, `backend/app/modules/admin/`, `backend/app/modules/health/`, `backend/app/modules/botany/`, `docs/api/conception-api.md`, `apps/client_flutter/lib/features/`.
- **Manipulations :** pour le dashboard, déplacer les agrégations côté backend ; remplacer la feuille de notifications factice par une API ou la masquer ; ajouter prevention/nutrition et identification ou les marquer hors MVP ; créer `admin/stats` et `admin/settings` si retenus.
- **Dépendances :** décision produit ; A-10.
- **Tests :** tests d’intégration par endpoint ajouté ; tests widget adaptés ; revue OpenAPI.
- **Résultat attendu :** OpenAPI, documentation et UI cohérents ; aucune fonctionnalité « fantôme ».
- **Priorité :** P2.
- **Complexité :** Élevée.
- **Décision produit :** implémenter le dashboard et les notifications ; reporter la prévention/nutrition, l'identification photo, les statistiques et paramètres d'administration.
- **Réalisation :** `/api/v1/dashboard/summary` agrège les compteurs côté serveur ; le centre de notifications persistant signale les publications santé/botanique sans contenu privé. Les routes reportées sont explicitement marquées « Prévu » dans la conception API.

### A-13 — Renforcer la suite de tests et l’isolation

- **Description :** ajouter les tests de non-régression correspondant aux anomalies confirmées et isoler la base de test.
- **Fichiers/modules :** `backend/tests/`, `apps/client_flutter/test/`, `.github/workflows/ci.yml`.
- **Manipulations :** base par test ou transaction rollback ; tests pour C-01, C-03, C-05, C-10 ; test Flutter de poursuite de conversation ; test de non-régression CORS/secret ; publier un rapport de couverture.
- **Dépendances :** A-01 à A-05.
- **Tests :** `pytest`, `pytest --cov`, `flutter test --coverage`.
- **Résultat attendu :** suite verte en environnement isolé et couverture mesurée sur `domain_services` et chemins IA sensibles.
- **Priorité :** P1.
- **Complexité :** Moyenne.

### A-14 — Compléter CI/CD et l’infrastructure de production

- **Description :** ajouter builds multiplateformes, staging et configuration production avec sauvegardes.
- **Fichiers/modules :** `.github/workflows/ci.yml`, `infrastructure/docker/`, `backend/app/main.py`, `README.md`.
- **Manipulations :** job Web, job Android, job iOS sur runner macOS ; `flutter build` ; healthcheck API ; `docker-compose.prod.yml` ; reverse proxy TLS ; volumes et sauvegarde chiffrée avec test de restauration.
- **Dépendances :** A-06, A-10, A-11.
- **Tests :** artefacts de build produits ; smoke test `/health` ; test de restauration.
- **Résultat attendu :** chaque PR valide le code et les artefacts ; une staging reproductible existe avant production.
- **Priorité :** P2.
- **Complexité :** Élevée.
- **Réalisation P3 :** CI Web/Android/iOS avec artefacts ; manifeste Docker production avec PostgreSQL, Redis, Caddy/TLS, healthcheck et procédures de sauvegarde/restauration.

### A-15 — Mettre en place l’observabilité et l’audit opérationnel

- **Description :** rendre les erreurs, la latence, les coûts IA et les actions sensibles exploitables sans exposer de données personnelles.
- **Fichiers/modules :** `backend/app/core/errors.py`, `backend/app/main.py`, `backend/app/modules/*`, `docs/architecture/backend-fastapi.md`.
- **Manipulations :** logs JSON corrélés par `X-Request-Id` ; métriques par route et par domaine IA ; audit systématique des changements de rôles, publications, suppressions et exports ; exclusion des contenus de santé des logs.
- **Dépendances :** A-06.
- **Tests :** test de présence de `request_id` ; test d’absence de contenu libre dans logs et `AiRequestLog`.
- **Résultat attendu :** traçabilité conforme aux critères de recette 3.5 du plan de phases.
- **Priorité :** P2.
- **Complexité :** Moyenne.
- **Réalisation P3 :** middleware `X-Request-Id`, logs JSON d’opérations HTTP sans contenu utilisateur et `AuditLog` pour rôles, publications, export/suppression.

### A-16 — Exécuter la recette multiplateforme

- **Description :** valider les parcours essentiels sur Web, Android et iOS, avec vrais appareils et navigateurs.
- **Fichiers/modules :** `apps/client_flutter/`, `docs/specifications/plan-phases-recette.md`, `docs/specifications/produit-ux-ui.md`.
- **Manipulations :** checklist inscription/connexion, agriculture, santé, botanique, IA, profil, admin ; responsive sidebar/bottom nav ; deep links ; refresh silencieux ; permissions caméra/galerie si activées plus tard.
- **Dépendances :** A-03, A-11, A-12 et builds A-14.
- **Tests :** E2E manuel ou automatisé ; rapport de défects par plateforme.
- **Réalisation P3 :** feuille de recette Web/Android/iOS ajoutée dans `docs/specifications/recette-multiplateforme.md` ; les tests widgets automatisés couvrent les parcours principaux, tandis que les appareils physiques et navigateurs réels restent à consigner comme recette d’exploitation.
- **Résultat attendu :** critères 3.4 du plan de phases satisfaits ou écarts acceptés par écrit.
- **Priorité :** P2.
- **Complexité :** Élevée.

---

## 11. Phases d’exécution

| Phase | Objectif | Tâches | Entrée | Sortie |
|---|---|---|---|---|
| P0 — Correctifs bloquants | Supprimer les défauts qui faussent la recette | A-01, A-02, A-03, A-04, A-05 | Code actuel | Correctifs + tests de non-régression |
| P1 — Sécurité et fiabilité | Rendre le service déployable sans valeurs par défaut dangereuses | A-06, A-07, A-08, A-09, A-11, A-13 | P0 terminée | Config durcie, Redis, admin contrôlé, suite de tests stable |
| P2 — Cohérence fonctionnelle | Aligner docs, API et UI sur un périmètre explicite | A-10, A-12 | P0/P1 terminés | Documentation et OpenAPI synchronisés |
| P3 — Industrialisation | Produire, déployer et observer | A-14, A-15, A-16 | P2 terminée | Builds, staging, observabilité, recette multiplateforme |

> Les phases sont un ordre d’exécution logique, pas une estimation de calendrier. A-10 peut être démarrée en parallèle de P0 pour corriger les faits déjà confirmés.

### Checklist de démarrage

- [ ] Valider la source officielle des numéros d’urgence avant A-02.
- [ ] Décider du déclencheur de réindexation RAG avant A-04.
- [ ] Choisir l’hébergement et le mécanisme de secrets avant A-06.
- [x] Arbitrer le périmètre des endpoints manquants avant A-12 : dashboard et notifications retenus ; les autres endpoints sont reportés.
- [ ] Exécuter `pytest` et `flutter test` dans un environnement isolé avant de mesurer la couverture.

---

## 12. Stratégie de tests et recette

| Niveau | Commande ou action | Ce que cela vérifie | Statut pendant l’audit |
|---|---|---|---|
| Backend — unité/intégration | `cd backend && pytest` | Auth, RBAC, agriculture, santé, botanique, IA, irrigation | Non exécuté |
| Backend — régression ciblée | `pytest -k "register or conversation or reindex or emergency"` | Anomalies C-01, C-03, C-04, C-05 | Non exécuté |
| Backend — couverture | `pytest --cov=app` | Couverture réelle des `domain_services` et modules sensibles | Non exécuté |
| Flutter — analyse | `cd apps/client_flutter && flutter analyze` | Erreurs statiques et lints | Non exécuté |
| Flutter — tests | `flutter test` | Widgets, validateurs, repository auth, parcours IA | Non exécuté |
| Flutter — couverture | `flutter test --coverage` | Couverture effective | Non exécuté |
| API — contrat | Comparer `/api/openapi.json` avec `docs/api/conception-api.md` | Endpoints réellement exposés | Non exécuté |
| Base | `alembic upgrade head` sur PostgreSQL 16 + pgvector | Migrations et types `timestamptz` | Non exécuté |
| Docker | `docker compose config` puis smoke test `/health` | Configuration et démarrage | Non exécuté |
| Recette E2E | Parcours Web/Android/iOS | Critères 3.4 du plan de phases | Non exécuté |

### Critères de recette prioritaires

- [ ] `roles == ["user"]` après inscription.
- [ ] Une conversation IA rechargée peut être poursuivie et conserve ses messages.
- [ ] Un environnement neuf répond avec des sources sans réindexation manuelle.
- [ ] Un seul numéro d’urgence est affiché sur tous les canaux.
- [ ] Aucun secret faible ni CORS `*` n’est accepté en staging/production.
- [ ] Aucune datetime naive n’est écrite dans PostgreSQL.
- [x] Le centre de notifications est persistant et documenté ; les notifications éditoriales n'exposent aucun détail médical.
- [x] Les indicateurs et activités du dashboard sont agrégés côté serveur ; les activités n'exposent aucun contenu privé.
- [ ] `pytest`, `flutter analyze`, `flutter test` et les builds sont verts en CI.

---

## 13. Sécurité, confidentialité et conformité

| Exigence | État observé | Écart / action |
|---|---|---|
| Hashage des mots de passe | Argon2id via `argon2-cffi` | Conforme |
| JWT et refresh rotatif | Access 15 min, refresh 30/90 jours, hash du refresh | Conforme |
| Révocation de session | `revoked_at` et endpoints liste/révocation | Conforme |
| RBAC | `require_role` / `require_any_role` | Conforme, mais amorçage admin à fiabiliser (A-09) |
| Rate limiting | Présent mais mémoire locale | A-07 |
| CORS | Wildcard par défaut | A-06 |
| Secrets | Valeurs de développement par défaut | A-06 |
| Réinitialisation | Jeton renvoyé en `development` uniquement | Acceptable ; vérifier qu’aucun environnement réel n’utilise `development` |
| Données de santé | Consentement, endpoints privés, IA sans données privées | Conforme dans le code lu ; à confirmer par tests |
| Logs IA | Aucun contenu libre dans `AiRequestLog` observé | Conforme ; maintenir avec A-08/A-15 |
| Audit | `AuditLog` utilisé sur auth et certains endpoints admin | À étendre aux actions sensibles (A-15) |
| Sauvegardes | Aucune procédure exécutable trouvée | A-14 |
| Conformité loi 2008-12 / CDP | Documentée comme à confirmer en Phase 0 | Validation juridique externe requise |

---

## 14. Décisions à confirmer avant planification fine

| Décision | Impact | Référence |
|---|---|---|
| Numéro d’urgence officiel et source | A-02, UI, tests, docs | `plan-phases-recette.md:114-123` et docs API |
| Environnement cible et gestion des secrets | A-06, A-11, A-14 | `config.py`, `docker-compose.yml` |
| Utilisation effective de Redis | A-07 | `rate_limit.py`, compose |
| Fournisseur IA texte/vision | A-08, coûts, hébergement | `plan-phases-recette.md:118` |
| Langues de lancement (`fr` seul ou `wo`/`ff`) | l10n et recette | `plan-phases-recette.md:116`, `produit-ux-ui.md` |
| Périmètre MVP pour prevention/nutrition/identification | A-12 | `docs/api/conception-api.md` |
| Modèle économique et quotas IA | A-07, A-15 | `plan-phases-recette.md:120` |
| Politique de conservation/export/suppression | A-14, conformité | `plan-phases-recette.md:121` |
| Schedule et plateformes prioritaires | A-14, A-16 | `plan-phases-recette.md:122` |

---

## 15. Critères de clôture de l’audit

Le plan d’action pourra être considéré comme absorbé lorsque :

- [ ] toutes les anomalies C-01 à C-10 ont un commit, un test et une preuve de validation ;
- [ ] les risques R-01 à R-10 sont soit traités, soit acceptés par écrit avec propriétaire et échéance ;
- [ ] `README.md` et `docs/api/conception-api.md` reflètent l’OpenAPI réel ;
- [ ] `pytest`, `flutter analyze` et `flutter test` ont été exécutés et leurs résultats archivés ;
- [ ] une recette PostgreSQL, une recette Docker et une recette multiplateforme ont été réalisées ;
- [ ] la source des numéros d’urgence est documentée et validée ;
- [ ] un environnement de staging existe avec secrets externalisés ;
- [ ] les décisions Phase 0 encore ouvertes sont formalisées.

---

## 16. Sources consultées

### Documentation

- `README.md`
- `docs/README.md`
- `docs/specifications/produit-ux-ui.md`
- `docs/specifications/plan-phases-recette.md`
- `docs/api/conception-api.md`
- `docs/architecture/backend-fastapi.md`
- `docs/architecture/ia-rag.md`
- `docs/database/modele-donnees-postgresql.md`
- `instructions/PROMPT DE CONCEPTION COMPLÈTE — AFRISMART.md`

### Backend

- `backend/pyproject.toml`, `backend/alembic.ini`
- `backend/app/main.py`
- `backend/app/core/` : `config.py`, `database.py`, `deps.py`, `errors.py`, `editorial.py`, `rate_limit.py`, `security.py`
- `backend/app/models/` : `user.py`, `health.py`, `botanical.py`, `agriculture.py`, `ai.py`
- `backend/app/domain_services/irrigation.py`
- `backend/app/modules/auth/`, `users/`, `agriculture/`, `health/`, `botany/`, `ai/`
- `backend/app/ai/` : `orchestrator.py`, `retrieval.py`, `providers.py`, `safety.py`, `corpus.py`
- `backend/migrations/versions/0001_initial.py` à `0005_ai.py`
- `backend/tests/` : 10 fichiers de tests

### Client Flutter

- `apps/client_flutter/pubspec.yaml`, `analysis_options.yaml`
- `apps/client_flutter/lib/app/` : router, thème, l10n, `app.dart`
- `apps/client_flutter/lib/core/` : config, réseau, stockage, utilitaires
- `apps/client_flutter/lib/features/` : auth, dashboard, agriculture, santé, botanique, IA, administration, paramètres, shell, landing
- `apps/client_flutter/lib/shared/widgets/`
- `apps/client_flutter/test/` : 13 fichiers de tests
- `apps/client_flutter/lib/app/l10n/app_fr.arb`

### Infrastructure et CI

- `infrastructure/docker/docker-compose.yml`
- `infrastructure/docker/backend.Dockerfile`
- `.github/workflows/ci.yml`

---

## 17. Note finale

Ce rapport est un état des lieux à un instant donné, fondé sur une lecture statique. Il ne remplace ni une exécution de tests, ni une revue de sécurité dynamique, ni une validation métier. Aucun correctif n’a été appliqué pendant l’audit : les tâches A-01 à A-16 décrivent les seules modifications recommandées, à réaliser dans des sessions de travail distinctes avec leurs propres tests et preuves de validation.
