# AfriSmart — Conception API (REST /api/v1)

Document 5/7. Surface API consommée par Flutter. Conventions transverses, puis endpoints par domaine (alignés sur le Cahier des charges §12). La spécification OpenAPI est générée par FastAPI ; ce document fixe les contrats et règles.

---

## 1. Conventions transverses

- **Base** : `https://<domaine>/api/v1` — version d'URL unique ; breaking changes = version suivante.
- **Auth** : `Authorization: Bearer <access_token>` ; refresh via `POST /auth/refresh` ; « Se souvenir de moi » allonge la session côté serveur uniquement.
- **Pagination** : `?page=1&page_size=10` (réponse : `items`, `page`, `page_size`, `total`) — le tableau d'administration et toutes les listes.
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

- **Idempotence** : les créations critiques acceptent un `Idempotency-Key` (dépenses, mouvements de stock).
- **Traçabilité** : `X-Request-Id` retourné et loggé.
- **Uploads** : `POST /media` (multipart) renvoie un `file_id` réutilisé dans les objets métier ; validations taille/MIME côté serveur.
- **Streaming IA** : `POST /ai/chat` en SSE (`text/event-stream`) ; événements `token`, `citation`, `safety`, `done`, `abstain`.

---

## 2. Auth et profil

| Méthode & route | Rôle | Notes |
|---|---|---|
| `POST /api/v1/auth/register` | public | nom complet, email **ou** téléphone, mot de passe, consentements. |
| `POST /api/v1/auth/login` | public | identifiant + mot de passe ; retourne access + refresh + session_id. |
| `POST /api/v1/auth/refresh` | session | rotation du refresh. |
| `POST /api/v1/auth/logout` | authentifié | révoque la session courante. |
| `POST /api/v1/auth/password/forgot` / `reset` | public | jetons à usage unique. |
| `GET/PATCH /api/v1/users/me` | authentifié | informations, langue, devise, unités, formats. |
| `GET/PATCH /api/v1/users/me/preferences` | authentifié | modules suivis, notifications, consentement suivi santé (horodaté). |
| `GET /api/v1/users/me/sessions` · `DELETE /sessions/{id}` | authentifié | sessions actives, révocation. |
| `GET /api/v1/users/me/export` | authentifié | archive des données personnelles (asynchrone, lien temporaire). |
| `DELETE /api/v1/users/me` | authentifié | procédure de suppression conforme (délais, audit). |

---

## 3. Agriculture

| Méthode & route | Notes |
|---|---|
| `GET/POST /api/v1/farms` · `GET/PATCH/DELETE /farms/{id}` | CRUD périmètre propriétaire ; `DELETE` = archivage. |
| `GET/POST /api/v1/farms/{id}/plots` · `PATCH/DELETE /plots/{id}` | superficie, sol, eau, irrigation, coordonnées ; **incohérences de superficie retournées en `details`**. |
| `GET/POST /api/v1/campaigns` · `GET/PATCH /campaigns/{id}` | parcelles associées. |
| `GET/POST /api/v1/plantings` · `GET/PATCH /plantings/{id}` | culture, variété, semences, dates, quantité, coûts, densité, stade. |
| `GET/POST /api/v1/activities` · `GET/PATCH/DELETE /activities/{id}` | types : semis… transport + custom ; pièces jointes via `file_id`. |
| `GET/POST /api/v1/expenses` · `GET/PATCH/DELETE /expenses/{id}` | catégories imposées ; corrections tracées (audit). |
| `GET/POST /api/v1/revenues` · `GET/PATCH/DELETE /revenues/{id}` | quantité, prix unitaire, campagne. |
| `GET/POST /api/v1/harvests` · `GET/PATCH /harvests/{id}` | **destination obligatoire** : sold/stored/self_consumed/lost/given. |
| `GET/POST /api/v1/inventory` · `PATCH /inventory/{id}` | articles, seuils d'alerte. |
| `GET/POST /api/v1/inventory/movements` | in/out/loss/adjustment ; ajustements tracés. |
| `GET/POST /api/v1/irrigation/events` · `GET/PATCH /irrigation/events/{id}` | journal manuel. |
| `POST /api/v1/irrigation/estimate` | retourne ETc estimé **+ hypothèses, unités, source météo, données manquantes, avertissement**. |
| `GET /api/v1/agriculture/analytics/campaigns/{id}` | indicateurs calculés backend : dépenses, recettes, résultat brut, coût/ha, rendement, répartitions. |
| `GET /api/v1/agriculture/analytics/farms/{id}` | agrégats par exploitation, séries pour `fl_chart`. |
| `GET /api/v1/agriculture/weather?farm_id=` | observations/forecast référencées (source affichée). |

---

## 4. Santé et Botanique

### 4.1 Santé

| Méthode & route | Notes |
|---|---|
| `GET /api/v1/health/diseases?category=&q=` | catégories cliniques (respiratoire… chronique) ; **publiés uniquement**. |
| `GET /api/v1/health/diseases/{slug}` | fiche : définition, facteurs de risque, symptômes, complications, **signes d'alerte**, prévention, traitements reconnus (généraux), **sources, auteur/réviseur, dates**. |
| `GET /api/v1/health/prevention?theme=` | articles prévention avec checklists. |
| `GET /api/v1/health/nutrition?q=` | fiches alimentaires et recettes générales. |
| `GET /api/v1/health/emergency-contacts` | SAMU 15 15, Allo Santé 111, pharmacies de garde (paramétrable admin). |
| `GET/POST/PATCH/DELETE /api/v1/health/personal/notes` · `/measurements` | **403 si consentement absent** ; export/suppression incluses. |

### 4.2 Botanique

| Méthode & route | Notes |
|---|---|
| `GET /api/v1/health/plants?q=&category=&region=` | recherche et filtres (catégorie, région). |
| `GET /api/v1/health/plants/{id}` | fiche : nom scientifique, famille, **noms locaux vérifiés par langue**, description, habitat, espèces ressemblantes, parties utilisées, images, **bénéfices à 4 niveaux** (food/traditional/scientific/clinical), références, **précautions ou flag `safety_not_established`**. |
| `GET /api/v1/health/plants/{id}/preparations` · `GET /api/v1/health/preparations/{id}` | fiches préparations (ingrédients, étapes, conservation, allergènes, hygiène) + précautions affichées en tête. |
| `POST /api/v1/health/plants/identify` | 1..n images (multipart) → candidats `[{plant_id?, scientific_name, local_names, confidence, observed_features}]`, `expert_review_required`, **disclaimer obligatoire dans la réponse**. |
| `GET /api/v1/health/plants/{id}/reviews` | historique éditorial botanique. |

---

## 5. Assistant IA

| Méthode & route | Notes |
|---|---|
| `POST /api/v1/ai/chat` | SSE. Corps : `conversation_id?`, `domain?` (auto-détection sinon forcé), `content`. Événements : `token` (flux), `citation`, `safety` (urgence santé, vérification experte), `abstain` (références insuffisantes), `done` (message final + log id). |
| `GET /api/v1/ai/conversations` · `GET /ai/conversations/{id}` | historique de l'utilisateur (messages + citations). |
| `DELETE /api/v1/ai/conversations/{id}` | suppression par l'utilisateur. |
| `GET /api/v1/ai/domains` | domaines disponibles et périmètres (transparence du cloisonnement). |

Règles : l'utilisateur ne voit que ses conversations ; le domaine Santé n'accède jamais aux données agricoles privées (et inversement) ; les calculs (rendement, résultat brut…) ne sont jamais produits par l'IA — l'assistant renvoie vers les endpoints analytics et **explique** les chiffres existants.

---

## 6. Dashboard, notifications, administration

| Méthode & route | Notes |
|---|---|
| `GET /api/v1/dashboard/summary` | KPIs par module + variations mensuelles, activité récente, conseil du jour (document publié). |
| `GET /api/v1/notifications` · `PATCH /notifications/{id}/read` · `PATCH /notifications/read-all` | centre de notifications. |
| `GET /api/v1/admin/users?q=&page=` · `POST /admin/users` · `PATCH /admin/users/{id}` | rôles, statuts ; recherche + pagination ; actions auditées. |
| `GET /api/v1/admin/contents?status=` · `POST /admin/contents/{id}/transition` | file éditoriale ; transitions statuts validées serveur (brouillon→révision→validé→publié→suspendu→archivé). |
| `GET/POST /api/v1/admin/sources` · `PATCH /admin/sources/{id}` | registre des sources et licences. |
| `GET /api/v1/admin/stats` | usage par module, utilisateurs actifs, questions IA par domaine, coûts agrégés. |
| `GET/PATCH /api/v1/admin/settings` | contacts d'urgence, catégories, unités, langues activées, quotas IA. |

---

## 7. Limites et quotas

- Rate limiting (Redis) : auth (par IP + identifiant), IA (par utilisateur, quotas configurables), uploads.
- Tailles max : images identification 5 Mo/photo (3 max conseillées), pièces jointes activités 10 Mo.
- Toutes les routes admin et de transition éditoriale exigent `require_role(...)` et écrivent dans `AuditLog`.
- Aucun endpoint n'expose les données d'un autre utilisateur ; les listes publiques (santé, botanique) ne servent que des documents `statut=publié`.
