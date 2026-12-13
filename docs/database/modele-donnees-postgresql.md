# AfriSmart — Modèle de données PostgreSQL

**État de la documentation :**
- **Implémenté actuellement** : migrations Alembic SQLAlchemy avec tables plates, JSON SQL/JSONB selon le dialecte, SQLite pour les tests rapides et PostgreSQL prévu pour le déploiement.
- **Cible documentée** : schémas `core`, `agriculture` et `health`, PostgreSQL avec GEOGRAPHY/PostGIS et recherche vectorielle pgvector.
- PostGIS et l'indexation vectorielle ne sont pas encore prouvés comme présents dans les migrations ni dans le déploiement. Ils ne doivent pas être présentés comme déjà livrés.

Document 4/7. Dictionnaire de données cible (Cahier des charges §11). Conventions puis entités par schéma. Les migrations Alembic sont versionnées et testées ; ce document fait autorité sur les types et règles.

---

## 1. Conventions générales

| Règle | Application |
|---|---|
| Clés primaires | `UUID` (v4) générés côté backend. |
| Horodatage | `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ` sur chaque table ; timezone UTC. |
| Suppression | Pas de suppression physique des données métier : `deleted_at` (archivage) ; suppression définitive uniquement via les procédures RGPD/CDP. |
| Montants | `NUMERIC(14,2)` **+ colonne devise** `currency CHAR(3)` (défaut `XOF`). Jamais de float. |
| Quantités | `NUMERIC(14,4)` **+ colonne unité** `unit VARCHAR(16)` référencée au catalogue d'unités (`uom` : kg, t, L, ha, mm, h…). Conversions uniquement si définies. |
| Énumérations | Tables de référence ou types ENUM PostgreSQL avec valeurs stables et libellés localisables côté i18n. |
| Textes localisables | Table `translations` (entité, id, langue, champ, valeur) pour contenus éditoriaux multilingues — fr obligatoire, wo/ff en extension. |
| Audit | `AuditLog` pour toutes les actions sensibles (qui, quoi, quand, avant/après partiel). |
| Schemas PostgreSQL | `core` (comptes, contenus, IA), `agriculture`, `health`. |

---

## 2. Schéma `core` — entités communes

### 2.1 Comptes et accès

**`core.users`** — id, full_name, email (unique, nullable si téléphone), phone (unique E.164, nullable si email), password_hash (Argon2id), role_ids[], status (actif/suspendu), locale (fr…), accepted_terms_at, deleted_at, created_at, updated_at.

**`core.roles`** — id, code (user, contributor, expert, admin), name, description.
**`core.permissions`** — id, code (ex. `agriculture.write`, `health.publish`, `admin.users.manage`), description.
**`core.role_permissions`** — role_id, permission_id.

**`core.user_preferences`** — user_id (PK), language, currency (XOF), units_profile (métrique), date_format, module_flags (JSONB : modules suivis), notification_prefs (JSONB), état courant `health_tracking_consent` et date `health_consent_at` (nulle après retrait). L'historique versionné est conservé séparément dans `health_consent_events`; les anciennes dates connues sont importées avec la version `legacy-unversioned`.

**`core.health_consent_events`** — id, user_id, action (`granted`/`revoked`), consent_version, recorded_at. Un événement n'est ajouté qu'au changement d'état ; l'historique est propre au compte et supprimé avec celui-ci.

**`core.sessions`** — id, user_id, refresh_token_hash, device_info, ip_hash, remember_me (bool), expires_at, revoked_at, created_at. Un refresh = une session révocable.

**`core.notifications`** — id, user_id, type (agri_reminder, stock_alert, content_published, system), title, body (jamais de détail médical), payload JSONB, read_at, created_at.

**`core.audit_logs`** — id, actor_user_id, action (code), entity_type, entity_id, diff JSONB, ip_hash, request_id, created_at.

**`core.uploaded_files`** — id, owner_user_id, module (agriculture/health/botanique/profile), mime_type, size_bytes, storage_key, sha256, is_public (false par défaut), created_at.

### 2.2 Contenus éditoriaux (Santé, Botanique, conseil du jour, corpus agricole)

**`core.content_sources`** — id, title, publisher (OMS, FAO, ISRA, ministère, publication…), url, license, document_type, verified_by_user_id, verified_at, created_at. *Registre des sources et licences.*

**`core.documents`** — id, domain (agriculture/health/botanique), doc_type (disease_sheet, prevention_article, nutrition_item, plant_sheet, preparation, tip_of_day, technical_doc), slug (unique par langue), status (draft/in_review/validated/published/suspended/archived), current_version_id, published_at, created_by, updated_at.

**`core.document_versions`** — id, document_id, version_no, payload JSONB (contenu structuré du type de fiche), summary_of_changes, created_by, created_at. *Une fiche publiée référence une version précise.*

**`core.reviews`** — id, document_id, version_id, reviewer_user_id, action (submitted/approved/rejected/suspended), comment, created_at. *Traçabilité éditoriale : auteur, réviseur, dates.*

**`core.languages`** — code (fr, wo, ff), name, enabled (fr=true au lancement ; wo/ff=false tant que traductions non validées).

### 2.3 IA

**`core.conversations`** — id, user_id, domain (agriculture/health/botanique/general), title, created_at, updated_at, deleted_at.

**`core.messages`** — id, conversation_id, role (user/assistant/system), content TEXT, citations JSONB (liste de {source_id, document_id, version_id, excerpt_ref}), created_at.

**`core.ai_request_logs`** — id, user_id, conversation_id, message_id, domain, provider, model, model_version, prompt_tokens, completion_tokens, cost_amount NUMERIC(10,4), cost_currency, latency_ms, outcome (answered/abstained/refused/escalated), flags JSONB (urgence santé, vérification experte), created_at. *Minimisation : aucun contenu libre dans les logs.*

---

## 3. Schéma `agriculture`

### 3.1 Exploitations et parcelles

**`agriculture.farms`** — id, owner_user_id, name, manager_name, region, department, commune, village, area_ha NUMERIC(10,2), description, location GEOGRAPHY(Point,4326) nullable, photo_file_id, status (active/archived), created_at, updated_at, deleted_at.

**`agriculture.plots`** — id, farm_id, name, area_ha NUMERIC(10,2), soil_type (réf. `soil_types`), water_source (réf.), irrigation_method (réf.), location GEOGRAPHY nullable, notes, created_at, deleted_at.
*Règle backend : somme des `area_ha` des parcelles vs `farms.area_ha` — incohérence signalée (service de vérification), jamais corrigée automatiquement.*

Tables de référence : `agriculture.soil_types` (code, nom), `agriculture.water_sources`, `agriculture.irrigation_methods`.

### 3.2 Campagnes, cultures, plantations

**`agriculture.campaigns`** — id, farm_id, name, start_date, end_date, status (planned/in_progress/completed/cancelled), notes.

**`agriculture.crop_types`** — id, code (riz, mil, arachide, maïs, maraîchage…), name_fr, (traductions).
**`agriculture.crop_varieties`** — id, crop_type_id, name, description.

**`agriculture.plantings`** — id, campaign_id, plot_id, crop_type_id, crop_variety_id nullable, seed_lot, sowing_date, quantity NUMERIC + unit, cost_amount + currency, density NUMERIC, growth_stage (réf. `growth_stages`), status (planted/growing/harvested/failed), observations, created_at, deleted_at. *Historique cultural = requête sur plantings par plot_id.*

### 3.3 Activités

**`agriculture.activities`** — id, farm_id, plot_id nullable, planting_id nullable, campaign_id, activity_type (réf. `activity_types` : semis, repiquage, irrigation, fertilisation, amendement, désherbage, traitement, entretien, récolte, transport, custom), performed_at DATE, description, quantity NUMERIC nullable + unit, duration_min nullable, cost_amount + currency nullable, labor_days NUMERIC nullable, linked_expense_id nullable, attachments (upload ids), created_by, created_at, deleted_at.

**`agriculture.activity_types`** — code, name_fr, is_system (true pour les types fixés ; false pour opérations personnalisées créées par l'admin).

### 3.4 Finances et récoltes

**`agriculture.expenses`** — id, farm_id, campaign_id nullable, category (réf. `expense_categories` : semences, engrais, traitements, main-d'œuvre, eau, matériel, transport, location, autres), label, amount + currency, spent_at DATE, payment_method nullable, activity_id nullable, created_by, created_at, deleted_at. *Corrections tracées : ligne d'ajustement référencée dans AuditLog.*

**`agriculture.expense_categories`** — code, name_fr, is_system, sort_order.

**`agriculture.revenues`** — id, farm_id, campaign_id nullable, label, quantity_sold NUMERIC + unit nullable, unit_price + currency nullable, amount + currency, sold_at DATE, crop_type_id nullable, created_at, deleted_at.

**`agriculture.harvests`** — id, planting_id nullable, farm_id, campaign_id, crop_type_id, harvest_date, quantity NUMERIC + unit, quality_notes, **destination** (sold/stored/self_consumed/lost/given — ENUM obligatoire), quantity_by_destination JSONB, related_revenue_id nullable, created_at, deleted_at. *La distinction vendue/stockée/autoconsommée/perdue/donnée est obligatoire à la saisie.*

### 3.5 Stocks d'intrants

**`agriculture.inventory_items`** — id, farm_id, name, item_type (seed/fertilizer/treatment/tool/other), unit, current_stock NUMERIC, low_stock_threshold NUMERIC nullable, notes, deleted_at.

**`agriculture.inventory_movements`** — id, item_id, movement_type (in/out/loss/adjustment), quantity NUMERIC, movement_at, reason, linked_activity_id nullable, corrected_movement_id nullable (trace de correction), created_by, created_at. *Le stock courant est dérivé des mouvements ; recalcul périodique de cohérence.*

### 3.6 Irrigation et météo

**`agriculture.irrigation_events`** — id, farm_id, plot_id nullable, planting_id nullable, irrigated_at, duration_min, system (réf. irrigation_methods), volume_m3 NUMERIC nullable, volume_measured BOOLEAN (mesuré vs estimé), cost_amount + currency nullable, observations, created_at, deleted_at.

**`agriculture.weather_observations`** — id, farm_id nullable (portée locale) or station_id, observed_at, et0_mm NUMERIC, rain_mm NUMERIC, tmin/tmax, source (manual/anacim/third_party), raw_ref, created_at.

**`agriculture.weather_forecast_references`** — id, farm_id, forecast_date, provider, payload JSONB, fetched_at. *Aucune prévision présentée comme garantie.*

### 3.7 Vues d'analyse (calculs backend testés, matérialisés en vues/cache)

- `agriculture.v_campaign_metrics` : par campagne → dépenses, recettes, résultat brut, coût/ha (si surfaces), rendement (quantité/surface, unités compatibles), répartitions par destination de récolte. Le calcul normatif reste dans `domain_services` (tests unitaires sur cas limites) ; les vues sont des optimisations, jamais une seconde source de vérité divergente.

---

## 4. Schéma `health` — Santé et Botanique

### 4.1 Santé éditoriale

**`health.disease_categories`** — id, code (respiratory/cardiovascular/metabolic/digestive/infectious/dermatological/chronic), name_fr, sort_order.

**`health.diseases`** — id, document_id (fiche = document/version), category_id, name_fr, icd_hint nullable, severity_flags JSONB. *Le contenu structuré (définition, facteurs de risque, symptômes, complications, signes d'alerte/urgence, prévention, informations générales de traitement) vit dans `document_versions.payload` pour bénéficier du workflow et des révisions.*

**`health.prevention_articles`** — id, document_id, theme (sleep, activity, hydration, hygiene, infection_prevention…), checklist JSONB (items à coches).

**`health.nutrition_items`** — id, document_id, item_type (food_sheet/general_recipe), ingredients JSONB (ingrédients locaux), allergens JSONB.

**`health.personal_health_notes`** — id, user_id, recorded_at, title nullable, body TEXT, consent_version, created_at, updated_at, deleted_at. **Création impossible sans `user_preferences.health_tracking_consent = true`.**
**`health.personal_measurements`** — id, user_id, measured_at, metric (réf. restreinte : poids, tension, température, glycémie…), value NUMERIC, unit, deleted_at. *Cloisonnées : jamais agrégées dans l'IA sans consentement ; jamais dans les notifications/logs.*

### 4.2 Botanique

**`health.plants`** — id, document_id, scientific_name (unique), family, description, habitat, distribution, similar_species JSONB, main_parts_used JSONB, created_at, updated_at.

**`health.plant_names`** — id, plant_id, language (fr/wo/ff/…), name, is_verified BOOLEAN, verified_by_user_id, verified_at. *Noms locaux vérifiés uniquement (ex. Nim en Wolof/Pulaar) — les non vérifiés ne sont pas exposés.*

**`health.plant_images`** — id, plant_id, file_id, view_type (leaf/flower/fruit/stem_bark/whole), is_reference BOOLEAN, credit, created_at.

**`health.plant_parts`** — id, plant_id, part (leaf/seed/bark/root/fruit/oil…), notes.

**`health.plant_compounds`** — id, plant_id, compound_name, evidence_level nullable, reference_ids JSONB.

**`health.plant_benefits`** — id, plant_id, **benefit_type (food/traditional/scientific/clinical — le niveau de preuve)**, title, description, study_type nullable (type d'étude, qualité, limites), evidence_grade nullable (selon méthode éditoriale), source_ids JSONB (obligatoire non vide si scientific/clinical), document_id (révision éditoriale), created_at.

**`health.plant_preparations`** — id, plant_id(s) JSONB, preparation_type (food/cosmetic), document_id (fiche complète : ingrédients, quantités, matériel, étapes, durée, conservation, allergènes, hygiène), is_published BOOLEAN, created_at.
**`health.preparation_ingredients`** — id, preparation_id, ingredient_label, quantity NUMERIC nullable, unit nullable, notes.

**`health.plant_warnings`** — id, plant_id nullable, preparation_id nullable, warning_type (allergy/toxicity/contraindication/interaction/vulnerable_population), description, source_ids JSONB, severity. *Si aucune donnée : l'API répond avec la mention « sécurité non établie » (flag computed, pas une ligne).*

**`health.plant_identifications`** — id, user_id, created_at, images (upload ids), top_candidates JSONB ([{plant_id?, scientific_name, local_names, confidence DECIMAL, observed_features}]), expert_review_required BOOLEAN, model_version, disclaimer_ack (l'utilisateur a vu l'avertissement anti-consommation). *Jamais une identification unique/certaine ; le flag expert est posé en cas de confusion toxique possible.*

**`health.plant_references`** — alias de liaison plant ↔ `core.content_sources` (plant_id, source_id, citation_note).
**`health.botanical_reviews`** — id, plant_id/preparation_id, reviewer_user_id, action, comment, created_at (peut réutiliser `core.reviews` via documents ; conservé pour granularité botanique).

---

## 5. RAG / pgvector (extension du schéma core)

**`core.rag_chunks`** — id, document_id, version_id, domain (agriculture/health/botanique), chunk_no, content TEXT, token_count, language, embedding VECTOR(1536) (dimension selon modèle d'embedding choisi), metadata JSONB (statut publication au moment de l'indexation, topics, entités), indexed_at.
Index : `ivfflat` ou `hnsw` sur `embedding` **avec cloisonnement par `domain`** (filtre obligatoire de toutes les recherches) ; index B-tree sur (domain, document_id).

> **État déployé actuel :** les migrations fournissent actuellement une recherche lexicale par domaine stockée dans `rag_chunks`, sans colonne d'embedding ni recherche pgvector. L'architecture ci-dessus décrit la cible à justifier avant la bascule vectorielle.

*Règles d'ingestion (détail pipeline : docs/architecture/ia-rag.md) :* seuls les documents **publiés** (et les documents techniques autorisés pour le domaine Agriculture) sont indexés ; réindexation déclenchée à chaque changement de statut ; les embeddings sont recalculés par version de document.

---

## 6. Migrations et intégrité

- **Alembic** : une migration par changement, réversible, testée sur base de test avec données limites ; migrations exécutées au déploiement (staging puis prod).
- Contraintes fortes : FK explicites, CHECK sur les destinations de récolte et statuts éditoriaux, UNIQUE sur `plants.scientific_name`, `users.email/phone`, `document_versions(document_id, version_no)`.
- Index : propriétaire (`owner_user_id`) sur toutes les tables privées ; (farm_id, campaign_id) pour les agrégats ; GIN sur les JSONB interrogés ; PostGIS GIST sur les colonnes GEOGRAPHY.
- Jeux de données de référence (unités, catégories, types d'activités, langues) chargés par migrations de données versionnées.
- Dictionnaire de données : ce document fait foi ; toute divergence code/document doit être corrigée dans la même PR.
