# AfriSmart — Orchestration IA & RAG cloisonné

Document 6/7. Architecture du sous-système IA (Cahier des charges §8) : orchestrateur, RAG par corpus cloisonnés, providers interchangeables, garde-fous, citations, journalisation. La voix est hors périmètre initial (§ extension).

---

## 1. Objectifs et contraintes

- **IA assistive** : les calculs métier sont déterministes et produits par le backend ; l'IA **explique** les chiffres existants, elle ne les invente ni ne les recalcule.
- **Cloisonnement strict** : les corpus Agriculture, Santé et Botanique sont séparés ; une conversation de domaine X ne recherche que le corpus X, jamais les données privées d'un autre domaine ou d'un autre utilisateur.
- **Traçabilité** : chaque réponse est adossée à des références vérifiables (sources, dates, statuts) ; versions de modèles, prompts et corpus suivies.
- **Abstention** : en cas de références insuffisantes ou contradictoires, l'assistant s'abstient explicitement plutôt que d'inventer.

---

## 2. Pipeline d'une requête (orchestrateur)

```
POST /ai/chat (SSE)
  1. Auth & quotas          -> identité, rate limit, quota IA utilisateur
  2. Détection d'intention   -> classification du message vers un domaine
                                (Agriculture | Santé | Botanique | Général)
     - domaine forcé par l'utilisateur prioritaire
     - domaine affiché dans l'UI, l'utilisateur peut le corriger
  3. Contexte autorisé       -> selon domaine :
     - Agriculture : paramètres de campagne explicites fournis par l'utilisateur
       (région, saison, culture, stade, sol, météo disponible, ressources) ;
       données privées de l'utilisateur UNIQUEMENT si la conversation est
       explicitement rattachée à une campagne (lecture autorisée, résumée)
     - Santé : aucun profil médical ; uniquement corpus public validé
     - Botanique : corpus botanique publié ; images si identification
  4. Recherche RAG           -> corpus du domaine uniquement (§3)
  5. Composition du prompt   -> système + garde-fous du domaine + passages
                                sourcés + question ; aucune donnée sensible
                                transmise au fournisseur sans base légale
  6. ProviderAdapter         -> modèle texte/vision interchangeable (§4)
  7. Contrôle de sortie      -> vérification citations (§5), garde-fous
                                santé/botanique (§6), refus de chiffres
                                métier non sourcés
  8. Journalisation          -> AIRequestLog (modèle, tokens, coût, outcome)
  9. Réponse en streaming    -> tokens SSE + événements citation/safety/abstain
```

**Décisions clés :**
- La détection d'intention est un appel de classification léger (même provider, modèle court, sortie contrainte) ; en cas d'ambiguïté, l'orchestrateur demande à l'utilisateur de choisir le domaine (pas de routage silencieux hasardeux).
- Le domaine Général n'a accès à **aucun** corpus spécialisé ni donnée privée : il ne répond que sur l'utilisation de la plateforme.
- Les données agricoles privées ne quittent jamais le backend : seuls des résumés agrégés et explicitement autorisés entrent dans le prompt, et l'utilisateur en est informé.

---

## 3. RAG — corpus cloisonnés

### 3.1 Ingestion (worker asynchrone)

1. **Sources** : documents éditoriaux publiés (fiches santé/botanique, articles prévention/nutrition), documents techniques agricoles validés (FAO, ISRA, guides), registre des sources (`core.content_sources` avec licence).
2. **Extraction** : texte des `document_versions.payload` ; métadonnées conservées (domaine, type de fiche, langue, statut, date de publication/révision, auteur/réviseur).
3. **Segmentation** : découpage sémantique par sections (une fiche santé → sections définition/symptômes/prévention…) avec chevauchement borné ; chunk ≤ ~500 tokens.
4. **Embeddings** : modèle d'embedding unique configurable ; vecteurs stockés dans `core.rag_chunks.embedding` (pgvector) **avec `domain` obligatoire**.
5. **Versionnement** : réindexation à chaque changement de statut ou nouvelle version ; les chunks d'une version supprimée sont purgés.

### 3.2 Recherche

- Filtres **obligatoires** appliqués avant toute similarité : `domain = domaine de la conversation` ; `statut = publié` (ou documents techniques explicitement autorisés pour Agriculture) ; `language` priorisé selon la locale.
- Similarité vectorielle (pgvector, index hnsw/ivfflat) + hybride léger (mots-clés métier : cultures, noms de plantes, symptômes) ; reranking des top-k (k = 5–8 passages).
- Chaque passage retourné porte : source, titre, date, section — pour les citations.

### 3.3 Garantie de cloisonnement (défense en profondeur)

1. Le filtre `domain` est appliqué en SQL dans la requête vectorielle (pas en post-filtrage).
2. L'orchestrateur ne peut construire un prompt qu'avec des chunks du domaine courant (contrôle en code).
3. Un test d'intégration dédié vérifie qu'aucun chunk hors domaine n'est jamais retourné.
4. Les données personnelles (santé comme agriculture) ne sont pas indexées dans le RAG — jamais.

### 3.4 Amorçage du corpus (bootstrap) — A-04

- **Au démarrage du backend** (hook `lifespan` de FastAPI), `ensure_rag_corpus()` (backend/app/ai/lifecycle.py) vérifie si `core.rag_chunks` est vide **par un simple COUNT** (aucun coût d'embedding si le corpus est déjà amorcé) :
  - corpus vide → réindexation complète (corpus agricole technique intégré + contenus publiés) et log du nombre de chunks indexés ;
  - corpus non vide → aucun traitement (idempotent).
- **Réindexation complète à la demande** : `POST /api/v1/ai/admin/reindex` (rôle admin) — à lancer après publication de nouvelles fiches ou modification du corpus intégré.
- **Procédure post-déploiement** : rien à faire à la première installation (bootstrap automatique) ; après chaque publication éditoriale, déclencher le reindex admin (ou automatiser ce déclenchement côté workflow éditorial en évolution).
- **Sécurisation multi-instance** : sur PostgreSQL, l'amorçage et la réindexation utilisent un verrou transactionnel consultatif pour qu'une seule instance amorce ou remplace le corpus. SQLite conserve le comportement transactionnel des tests locaux sans advisory lock.

### 3.5 Traçabilité des sources

- Les chunks Santé/Botanique sont reconstruits depuis les fiches publiées et leurs `source_ids` du registre éditorial.
- Chaque citation expose `source_title`, `source_publisher`, `source_url` lorsqu'il est renseigné, `source_ids`, `published_at`, `document_id` et `chunk_id`.
- Aucun lien URL n'est généré automatiquement : une source sans URL reste citée sans lien vérifiable, et ne doit pas être présentée comme une référence cliquable.

### 3.6 Seuil provisoire de bascule vectorielle

- Le seuil technique initial est fixé à **5 000 chunks dans un domaine**.
- Cette valeur est une garde-fou de conception, pas une validation de latence : elle déclenche une revue technique mais ne remplace pas une mesure PostgreSQL.
- La bascule vers pgvector doit être précédée de mesures reproductibles sur le corpus réel : nombre de chunks, latence p50/p95, qualité du top-k, mémoire, coûts d'embedding et jeu de requêtes validé par les experts. Aucun pgvector n'est ajouté tant que ces éléments ne sont pas disponibles.

---

## 4. Providers interchangeables

- L'interface runtime actuelle expose `complete_chat(...)` pour le texte. Les adaptateurs configurables sont `google` (Gemini `generateContent`), `openrouter` et `nvidia` (API Chat Completions compatible OpenAI), ainsi que `openai-compatible` pour une URL personnalisée. `echo` reste le mode déterministe sans appel externe.
- OpenRouter et NVIDIA utilisent leurs URL d'API prédéfinies ; `openai-compatible` exige `AFRISMART_AI_BASE_URL`. Les providers externes exigent tous `AFRISMART_AI_API_KEY` et un `AFRISMART_AI_MODEL` réel. Les secrets ne doivent jamais être embarqués dans le client Flutter ou commités.
- L'envoi des questions au fournisseur externe est désactivé pour le domaine Santé par défaut (`AFRISMART_AI_EXTERNAL_HEALTH_ENABLED=false`). Ne l'activer qu'après validation de la confidentialité et des conditions de traitement des données.
- Puter.js n'est pas branché : son SDK navigateur ne s'intègre pas comme provider backend sans contourner les quotas, la journalisation et les garde-fous centralisés. Il est reporté.
- Les intégrations actuelles ne fournissent pas encore de génération d'embeddings ni d'identification par vision. Ces fonctions nécessitent des adaptateurs et une recette distincts avant d'être annoncées comme disponibles.
- Configuration du déploiement : `AFRISMART_AI_PROVIDER`, `AFRISMART_AI_MODEL`, `AFRISMART_AI_API_KEY`, `AFRISMART_AI_BASE_URL` (provider générique), délai d'attente et coûts unitaires estimés. Les erreurs fournisseur sont transformées en erreur générique sans exposer la question ni la clé.
- Coûts : chaque appel journalisé (`prompt_tokens`, `completion_tokens`, coût estimé par modèle) ; quotas utilisateur et alertes de budget côté admin.
- Plafonds observables : `AFRISMART_AI_USER_DAILY_BUDGET` limite le coût estimé journalier par compte et `AFRISMART_AI_GLOBAL_DAILY_BUDGET` limite le coût estimé global. Une valeur `0` désactive explicitement le plafond correspondant. Les plafonds sont une garde-fou technique en XOF; ils ne remplacent pas la facturation fournisseur ni un avis budgétaire.
- Prompts versionnés dans le dépôt (`ai/prompts/`) avec revue de modification — aucune modification à chaud sans version.

---

## 5. Citations et obligations de sortie

- Toute affirmation factuelle d'une réponse doit être soutenable par les passages fournis ; le contrôleur de sortie vérifie que les citations annoncées correspondent à des chunks réellement passés au modèle (anti-hallucination de références).
- Réponse structurée : corps (texte, listes), bloc `Sources` (chip cliquable côté client), distinctions explicites :
  - **Fait** : soutenu par une source validée.
  - **Hypothèse / estimation** : étiqueté, avec paramètres.
  - **Conseil général** : bonnes pratiques générales, non spécifiques à un cas.
  - **Usage traditionnel** : rapporté, contexte et source, efficacité non présumée.
- Si les passages sont insuffisants, contradictoires ou hors périmètre → événement `abstain` : « Je n'ai pas suffisamment d'éléments validés pour répondre de façon fiable » + suggestion de sources à consulter ou de contact expert.
- Le contrôleur refuse une sortie fournisseur vide ou supérieure à 12 000 caractères. Ces sorties ne produisent aucune citation ni réponse publiée.

---

## 6. Garde-fous par domaine

### Santé (le plus strict)
- Ne diagnostique pas, ne prescrit pas, ne recommande pas de modifier ou d'arrêter un traitement.
- **Classification d'urgence** : si le message contient des signes graves (référentiel de signes d'alerte paramétrable), l'orchestrateur court-circuite le flux RAG et répond par l'orientation d'urgence (SAMU 15 15, Allo Santé 111, centre de santé le plus proche) + événement `safety`.
  > Numéro SAMU vérifié auprès de la source officielle (samu.sn — « via la ligne 1515 ») lors de l'audit A-02 (2026-11-29).
- Ne transmet aucune donnée de santé personnelle au fournisseur IA.
- Rappel systématique en fin de réponse santé : information générale, ne remplace pas un avis médical.

### Botanique
- Interdiction absolue de valider la consommation sur la base d'une photo ou d'une identification IA ; avertissement affiché par le client (bannière permanente).
- Identification vision : plusieurs candidats + confiance + éléments observés + limites ; `expert_review_required = true` si confusion toxique plausible (référentiel d'espèces à confusion paramétrable par les experts).
- Les usages traditionnels sont toujours présentés comme rapportés, distincts des niveaux de preuve scientifique/clinique.

### Agriculture
- Ne produit pas de chiffres métier : si la question demande une donnée existante, l'assistant **cite** les indicateurs calculés par le backend (passés en contexte) ; si la donnée n'existe pas, il le dit et demande les informations manquantes.
- Scénarios de rentabilité : uniquement avec **hypothèses explicites** présentées comme hypothèses.
- Sources techniques citées (guides validés).

### Transverse
- Pas d'invention de sources, doses, espèces, chiffres ou recommandations.
- Ne jamais exposer les données privées à un autre utilisateur/domaine.
- L'utilisateur est informé qu'il échange avec une IA et des limites des réponses (bannière client + mention en réponse).

---

## 7. Journalisation, observabilité, tests

- `AIRequestLog` : domaine, provider, modèle+version, tokens, coût, latence, outcome (answered/abstained/refused/escalated), flags — **sans contenu de message ni données personnelles**.
- Suivi des coûts : agrégats par jour/domaine exposés au back-office (Statistiques) avec alertes de budget.
- Observabilité : taux d'abstention, taux d'escalade urgence, distribution des domaines — indicateurs de qualité surveillés.
- **Tests (recette IA)** :
  - Aucune fuite inter-corpus (tests automatisés d'injection : questions santé posées en domaine Agriculture, etc.).
  - Cas d'abstention : question sans sources → abstention attendue.
  - Cas d'urgence santé : signe grave → orientation immédiate.
  - Cas botanique : photo ambiguë d'espèce toxique confondable → `expert_review_required`.
  - Cas agriculture : « quel est mon rendement ? » sans campagne rattachée → demande d'information, jamais de chiffre inventé.
  - Versions de prompts testées par jeux de questions de référence (batteries régressives).

---

## 8. Évolutions (hors périmètre initial)

- **Voix** : reconnaissance vocale pour la saisie de question et synthèse vocale pour la lecture — à ajouter après validation des langues locales (wolof/pulaar) ; aucune promesse de prise en charge fiable avant évaluation.
- Mémoire conversationnelle longue et personnalisation par rôle : à concevoir prudemment, avec minimisation des données.
- Fournisseurs supplémentaires : ajoutés via `ProviderAdapter`, sans changement du pipeline.
