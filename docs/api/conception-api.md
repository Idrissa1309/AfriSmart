# AfriSmart — Conception API (REST /api/v1)

Document 5/7. Surface API consommée par Flutter. Conventions transverses, puis endpoints par domaine (alignés sur le Cahier des charges §12). La spécification OpenAPI est générée par FastAPI ; ce document fixe les contrats et règles.

## Statut d'implémentation

L'OpenAPI de l'application (`GET /api/openapi.json`) est la source de vérité des
routes réellement exposées. Cette conception décrit à la fois l'existant et la
cible : toute route explicitement marquée **Prévu — non exposé par OpenAPI**
n'est pas disponible dans l'application à ce jour. Le backend expose actuellement
les modules `auth`, `users`, `agriculture`, `health`, `botany`, `ai`, `dashboard`
et `notifications`. Les modules `admin` et `media` ne disposent pas de routeur
dédié. L'arbitrage A-12 retient le dashboard et les notifications ; les autres
fonctionnalités concernées sont reportées (détail §6).

---

## 1. Conventions transverses

- **Base** : `https://<domaine>/api/v1` — version d'URL unique ; breaking changes = version suivante.
- **Auth** : `Authorization: Bearer <access_token>` ; refresh via `POST /auth/refresh` ; « Se souvenir de moi » allonge la session côté serveur uniquement.
- **Pagination cible** : `?page=1&page_size=10` ; non uniformément implémentée.
  Les listes actuelles sont souvent non paginées ; `GET /users` utilise `limit` et `offset`.
- **Filtres/tri** : `?status=`, `?category=`, `?from=`, `?to=`, `?q=` (recherche) ; `?sort=field,-other`.
- **i18n** : `Accept-Language: fr` (wo/ff en extension) ; contenus éditoriaux retournés dans la langue demandée si disponible, fallback fr.
- **Erreurs** (toutes routes) :

```json
{
  "code": "VALIDATION | AUTH | FORBIDDEN | NOT_FOUND | RATE_LIMITED | CONFLICT | SERVER",
  "message": "Texte utilisateur localisable",
  "details": [{ "field": "area_ha", "issue": "superficie incohérente avec les parcelles" }],
  "request_id": "uuid"
}
```

- **Idempotence cible** : `Idempotency-Key` pour les créations critiques ; **prévu, non exposé par OpenAPI**.
- **Traçabilité** : `X-Request-Id` est renvoyé ; sa corrélation systématique dans les journaux relève de l'action A-15.
- **Uploads** : `POST /media` et validations taille/MIME — **prévu, non exposé par OpenAPI**.
- **Streaming IA** : `POST /ai/chat` en SSE (`text/event-stream`) ; événements `token`, `citation`, `safety`, `done`, `abstain`.

---

## 2. Auth et profil

| Méthode & route | Rôle | Notes |
|---|---|---|
| `POST /api/v1/auth/register` | public | nom complet, email **ou** téléphone, mot de passe, consentements. |
| `POST /api/v1/auth/login` | public | identifiant + mot de passe ; retourne access + refresh + session_id. |
| `POST /api/v1/auth/google` | public | ID token Google vérifié par le backend ; crée un compte si `accept_terms=true`, ou ouvre un compte Google lié. Les comptes classiques avec le même email ne sont pas liés automatiquement. |
| `POST /api/v1/auth/refresh` | session | rotation du refresh. |
| `POST /api/v1/auth/logout` | authentifié | révoque la session courante. |
| `POST /api/v1/auth/email/verification/request` | authentifié | demande un code à 6 chiffres envoyé par Resend en staging/production ; le code n'est retourné qu'en développement. |
| `POST /api/v1/auth/email/verification/confirm` | authentifié | confirme le code à usage unique ; changer d'adresse invalide le statut et les codes précédents. |
| `POST /api/v1/auth/password/forgot` / `reset` | public | jeton à usage unique envoyé via Resend en staging/production ; seules les adresses vérifiées peuvent récupérer le compte. |
| `GET/PATCH /api/v1/users/me` | authentifié | informations, langue, devise, unités, formats. |
| `GET/PATCH /api/v1/users/me/preferences` | authentifié | préférences et état courant du consentement santé. Seuls les changements d'état ajoutent un événement versionné. |
| `GET /api/v1/users/me/health-consent-history` | authentifié | historique personnel des octrois/retraits de consentement santé, version et horodatage ; cet historique figure aussi dans l'export. |
| `GET /api/v1/users/me/sessions` · `DELETE /api/v1/users/me/sessions/{id}` | authentifié | sessions et révocation. |
| `GET /api/v1/users/me/export` | authentifié | téléchargement JSON du profil, préférences, historique de consentement santé, sessions (sans jetons), données agricoles détenues, données santé personnelles, contenus éditoriaux créés par l’utilisateur, conversations/messages IA, notifications et dates/actions d’audit. Réponse `no-store`; les mots de passe, empreintes de jetons, IP hachées et détails internes ne sont pas inclus. |
| `DELETE /api/v1/users/me` | authentifié | bloque immédiatement le compte, révoque ses sessions et planifie la purge définitive à 7 jours ; renvoie un code d’annulation à usage unique et l’envoie par Resend si l’adresse est vérifiée. Le code est conservé haché côté serveur. |
| `POST /api/v1/users/deletion/cancel` | public avec code secret | annule une demande non expirée ; le code ne peut être utilisé qu’une fois. Le client l’enregistre dans le stockage sécurisé et l’utilisateur peut le saisir depuis l’écran de connexion. |

La purge est exécutée par le service API toutes les heures. Les clés étrangères suppriment les données détenues et les fiches éditoriales créées par le compte ; les références d’audit et de journaux IA prévues avec `SET NULL` survivent sans identifiant de compte. Le script de backup Docker supprime les dumps locaux et leurs sommes de contrôle âgés de plus de 7 jours lorsqu’il s’exécute. Le script `verify-backup-postgres.sh` restaure un dump dans une base temporaire du même serveur et vérifie les tables essentielles ainsi que la version Alembic ; il doit être lancé périodiquement et ne remplace pas un test hors site. Le propriétaire confirme que la base Render AfriSmart est actuellement en compute Free / workspace Hobby : selon la [documentation Render](https://render.com/docs/postgresql-backups), le plan Free ne fournit pas de sauvegarde logique et le PITR est réservé aux bases payantes. Le workflow `.github/workflows/backup-render-postgres.yml` et le script `backup-render-postgres-to-r2.sh` préparent une sauvegarde quotidienne chiffrée avec `age` vers Cloudflare R2 et le nettoyage du préfixe dédié après 7 jours. Ils ne protègent la base hébergée qu’après configuration des secrets/variables GitHub, validation de l’accès externe depuis les runners, configuration de l’expiration R2 et test d’une restauration hors site.
| `GET /api/v1/users?q=&limit=&offset=` · `PATCH /api/v1/users/{id}/roles` | admin | liste filtrable et changement de rôles ; ces routes ne sont pas sous `/admin`. |

---

## 3. Agriculture

| Méthode & route | Notes |
|---|---|
| `GET/POST /api/v1/agriculture/farms` · `GET/PATCH/DELETE /farms/{id}` | disponible ; périmètre propriétaire. |
| `GET /api/v1/agriculture/overview` · `GET /farms/{id}/detail` · `GET /farms/{id}/summary?campaign_id=` | disponible ; synthèses et détail d'une exploitation. |
| `GET/POST /api/v1/agriculture/farms/{id}/parcels` | disponible ; parcelles imbriquées sous une exploitation. |
| `GET/POST /api/v1/agriculture/farms/{id}/campaigns` · `PATCH /campaigns/{id}` | disponible ; campagnes imbriquées sous l'exploitation. |
| `GET/POST /api/v1/agriculture/campaigns/{id}/plantings` | disponible ; plantations imbriquées sous la campagne. |
| `GET/POST /api/v1/agriculture/plantings/{id}/activities` · `/harvests` | disponible ; activités et récoltes d'une plantation. |
| `GET/POST /api/v1/agriculture/farms/{id}/expenses` · `/revenues` | disponible ; dépenses et recettes d'une exploitation. |
| `POST /api/v1/agriculture/irrigation/estimate` | disponible ; estimation ETc avec hypothèses, unités, données manquantes et avertissement ; aucune source météo externe. |
| `GET/POST /api/v1/agriculture/inventory` · `/inventory/movements` | **Prévu — non exposé par OpenAPI**. |
| `GET/POST /api/v1/agriculture/irrigation/events` | **Prévu — non exposé par OpenAPI**. |
| `GET /api/v1/agriculture/analytics/campaigns/{id}` · `/analytics/farms/{id}` | **Prévu — non exposé par OpenAPI** ; une synthèse limitée existe via `/farms/{id}/summary`. |
| `GET /api/v1/agriculture/weather?farm_id=` | **Prévu — non exposé par OpenAPI**. |

---

## 4. Santé et Botanique

### 4.1 Santé

| Méthode & route | Notes |
|---|---|
| `GET /api/v1/health/categories` · `/diseases?category=&q=` · `/diseases/{slug}` | disponible ; catégories et fiches publiées uniquement. |
| `GET /api/v1/health/emergency-contacts` | disponible ; contacts actifs, administrables par routes `health/admin`. |
| `GET/POST /api/v1/health/sources` | disponible pour contributeur, expert ou admin. |
| `GET/POST /api/v1/health/admin/diseases` · `GET/PATCH /{id}` · `POST /{id}/transition` | disponible ; workflow éditorial des maladies. |
| `POST /api/v1/health/admin/emergency-contacts` · `PATCH/DELETE /{id}` | disponible pour admin. |
| `GET/POST /api/v1/health/personal/notes` · `PATCH/DELETE /notes/{id}` | disponible ; le consentement santé est requis. |
| `GET/POST /api/v1/health/personal/measurements` · `DELETE /measurements/{id}` | disponible ; pas d'endpoint PATCH pour une mesure. |
| `GET /api/v1/health/prevention?theme=` | **Prévu — non exposé par OpenAPI**. |
| `GET /api/v1/health/nutrition?q=` | **Prévu — non exposé par OpenAPI**. |

### 4.2 Botanique

| Méthode & route | Notes |
|---|---|
| `GET /api/v1/botany/categories` · `/regions` · `/plants?category=&region=&q=` · `/plants/{slug}` | disponible ; catalogue public des fiches publiées. |
| `GET/POST /api/v1/botany/admin/plants` · `GET/PATCH /{id}` · `POST /{id}/transition` | disponible pour l'édition botanique ; workflow éditorial et validation des sources/précautions. Les préparations sont incluses dans la fiche, sans routes séparées. |
| `GET /api/v1/health/plants/{id}/preparations` · `/health/preparations/{id}` | **Prévu — non exposé par OpenAPI** ; l'API actuelle expose les préparations dans les données de fiche botanique. |
| `POST /api/v1/health/plants/identify` | **Prévu — non exposé par OpenAPI** ; identification par image reportée hors MVP (A-12). |
| `GET /api/v1/health/plants/{id}/reviews` | **Prévu — non exposé par OpenAPI**. |

---

## 5. Assistant IA

| Méthode & route | Notes |
|---|---|
| `POST /api/v1/ai/chat` | SSE. Corps : `conversation_id?`, `domain?` (auto-détection sinon forcé), `content`. Événements : `token` (flux), `citation`, `safety` (urgence santé, vérification experte), `abstain` (références insuffisantes), `done` (message final + log id). |
| `GET /api/v1/ai/conversations` · `GET /ai/conversations/{id}` | historique de l'utilisateur (messages + citations). |
| `DELETE /api/v1/ai/conversations/{id}` | suppression par l'utilisateur. |
| `GET /api/v1/ai/domains` | disponible ; domaines et périmètres. |
| `GET /api/v1/ai/admin/logs` · `POST /api/v1/ai/admin/reindex` | disponible pour admin ; journaux IA sans contenu des messages et réindexation RAG. |

Règles : l'utilisateur ne voit que ses conversations ; le domaine Santé n'accède jamais aux données agricoles privées (et inversement) ; les calculs (rendement, résultat brut…) ne sont jamais produits par l'IA — l'assistant renvoie vers les endpoints analytics et **explique** les chiffres existants.

---

## 6. Dashboard, notifications, administration

| Méthode & route | Notes |
|---|---|
| `GET /api/v1/agriculture/overview` · `/farms/{id}/summary` | disponible ; agrégats agricoles détaillés. |
| `GET /api/v1/dashboard/summary` | disponible ; agrégats du dashboard calculés côté serveur et activités génériques du compte courant. Les métriques de santé respectent le consentement et aucune donnée privée n'est renvoyée. |
| `GET /api/v1/notifications?limit=` · `PATCH /api/v1/notifications/{id}/read` · `PATCH /api/v1/notifications/read-all` | disponible ; boîte personnelle, marquage de lecture et événements génériques lors de la publication d'une fiche santé ou botanique. Aucun contenu médical n'est inclus. |
| `GET /api/v1/users?q=&limit=&offset=` · `PATCH /users/{id}/roles` | disponible pour admin ; recherche et gestion des rôles, sans `POST /admin/users` ni statut admin dédié. |
| `GET/POST /api/v1/health/admin/diseases` · `POST /{id}/transition` ; `GET/POST/PATCH /api/v1/botany/admin/plants...` | disponible ; administration éditoriale par module, pas de route générique `/admin/contents`. |
| `GET/POST /api/v1/health/sources` | disponible pour contributeur et rôles supérieurs ; pas de route `/admin/sources`. |
| `GET /api/v1/admin/stats` | **Prévu — non exposé par OpenAPI** ; reporté hors périmètre A-12. |
| `GET/PATCH /api/v1/admin/settings` | **Prévu — non exposé par OpenAPI** ; reporté hors périmètre A-12. |

---

## 7. Limites et quotas

- Rate limiting : login (par IP + identifiant) et IA (par utilisateur) ; Redis configurable, quotas réglables. La limitation des uploads est **prévue**, l'endpoint upload n'étant pas exposé.
- Tailles max : images identification 5 Mo/photo (3 max conseillées), pièces jointes activités 10 Mo.
- Les routes de transition éditoriale exigent le rôle adapté ; la journalisation/audit systématique des actions sensibles reste à compléter (A-15).
- Aucun endpoint n'expose les données d'un autre utilisateur ; les listes publiques (santé, botanique) ne servent que des documents `statut=publié`.
