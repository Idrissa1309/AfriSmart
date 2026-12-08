# AfriSmart

Plateforme intelligente au service de l'agriculture, de la santé et du savoir africain — ancrée au Sénégal, devise XOF.

## Structure du monorepo

| Dossier | Contenu |
|---|---|
| `apps/client_flutter` | Client Flutter (Web / Android / iOS) — Riverpod, GoRouter, Dio, design system AfriSmart |
| `backend` | API FastAPI — auth, users, agriculture, santé, botanique, IA, dashboard et notifications |
| `infrastructure/docker` | Services de développement : PostgreSQL 16 + pgvector, Redis, image API |
| `docs` | Conception complète : produit/UX/UI, architectures, API, modèle de données, IA/RAG, plan de phases |
| `instructions` | Cahier des charges, maquettes et prompt de conception d'origine |

## Démarrage rapide

### 1. Base de données

Option A — Docker (recommandé) :

```bash
docker compose -f infrastructure/docker/docker-compose.yml up -d db
```

Option B — PostgreSQL local : créer une base `afri_smart` accessible via
`postgresql+asyncpg://afri_smart:afri_smart@localhost:5432/afri_smart`
(ou personnaliser via la variable `AFRISMART_DATABASE_URL`).

Option C — essai rapide sans serveur : `AFRISMART_DATABASE_URL=sqlite+aiosqlite:///./afri_smart.db`

### 2. Backend

```bash
cd backend
python -m venv .venv
.venv/Scripts/activate        # Windows (Git Bash) ; source .venv/bin/activate sinon
pip install -e ".[dev]"
cp -n .env.example .env       # Git Bash/Linux/macOS, seulement si .env absent
# PowerShell : if (!(Test-Path .env)) { Copy-Item .env.example .env }
alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

`AFRISMART_ENVIRONMENT` est obligatoire. En staging/production, le backend refuse
le secret JWT par défaut, un secret de moins de 32 caractères, CORS `*` et le
limiteur mémoire ou Redis local par défaut : injecter un secret JWT aléatoire, les
origines exactes autorisées, `AFRISMART_RATE_LIMIT_BACKEND=redis` et l'URL Redis
du fournisseur backend.
Ne placez aucun secret backend dans Netlify ni dans le bundle Flutter.

Documentation interactive : http://localhost:8000/api/docs

Tests backend : `python -m pytest -q` (**123 tests** vérifiés le 7 décembre 2026 ; SQLite via ASGI, sans service externe).

### 3. Client Flutter

Chaque cible doit recevoir l'URL de l'API au build ou au lancement via
`--dart-define=AFRISMART_API_URL=...` ; aucune URL implicite n'est intégrée.

```bash
cd apps/client_flutter
flutter pub get
flutter run -d chrome --dart-define=AFRISMART_API_URL=http://localhost:8000/api/v1
# Emulateur Android : http://10.0.2.2:8000/api/v1
# Appareil physique et Netlify : URL HTTPS publique de l'API
```

Pour Netlify, définir `AFRISMART_API_URL` dans les variables de build et lancer
`flutter build web --dart-define=AFRISMART_API_URL=$AFRISMART_API_URL`. Configurer
la même origine Netlify explicitement dans `AFRISMART_CORS_ORIGINS` côté backend.
En release, le client refuse toute URL API qui n'utilise pas HTTPS.

Qualité : `flutter analyze` · `flutter test --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` (**61 tests** vérifiés le 7 décembre 2026). L’URL `.invalid` est une valeur réservée aux tests et n’est pas contactée.

### Amorçage initial de l'administrateur

Après les migrations et avant toute création manuelle d'admin, injecter
temporairement `AFRISMART_ADMIN_BOOTSTRAP_TOKEN` (au moins 32 caractères), puis
exécuter `python -m app.cli.bootstrap_admin` depuis `backend`. Le CLI demande le
nom, l'email et le mot de passe sans les exposer dans les arguments du processus.
Il refuse l'opération si un administrateur existe et écrit l'action `admin.bootstrap`
dans l'audit. Retirer immédiatement le jeton de l'environnement / du gestionnaire
de secrets après succès ; s'il doit être conservé plus longtemps, le remplacer par
un nouveau jeton aléatoire dans le gestionnaire de secrets puis redémarrer le service.
Toute nouvelle exécution est ensuite bloquée par la présence de l'administrateur.
La rotation ultérieure du mot de passe se fait depuis le compte.

## État de livraison — phases 1 à 5 partiellement livrées

Les phases décrivent la cible fonctionnelle, pas une déclaration que tous leurs
livrables sont achevés. Les routes effectivement publiées sont celles de l'OpenAPI
FastAPI (`/api/openapi.json`).

| Phase | Éléments disponibles dans le dépôt | Partiel / non livré |
|---|---|---|
| 1 — Socle | Authentification, profils, préférences, sessions, rôles, shell Flutter, CI et centre de notifications. | Déploiement staging et plusieurs opérations de compte prévues. |
| 2 — Agriculture | Exploitations, parcelles, campagnes, plantations, activités, dépenses, recettes, récoltes, synthèse et estimation d'irrigation. | Stocks, événements d'irrigation, météo et analytics dédiées. |
| 3 — Santé | Maladies et workflow éditorial, sources, contacts d'urgence, notes et mesures personnelles avec consentement. | Endpoints dédiés à la prévention et à la nutrition. |
| 4 — Botanique | Catalogue, recherche, fiches, niveaux de preuve et workflow éditorial des plantes. | Identification par image et endpoints dédiés aux préparations. |
| 5 — IA | Assistant à quatre domaines, RAG, garde-fous, historique, citations et journaux de coûts. | Capacités avancées et fournisseurs vision ; les routes absentes listées dans l'API restent prévues. |

Le profil permet de demander la suppression du compte : accès bloqué immédiatement,
code à usage unique pour annuler pendant 7 jours, puis purge automatique des données
et des fiches éditoriales créées par le compte. L’application ne contrôle pas les
backups gérés par Render : configurer leur rétention à 7 jours maximum séparément.

P3 complète la recette industrielle avec une CI Web/Android/iOS, des artefacts
de build, des logs JSON corrélés par `X-Request-Id`, les audits opérationnels et
une checklist multiplateforme. Le staging Docker, la signature iOS et les vrais
appareils restent dépendants de l’environnement d’exploitation.

Le tableau de bord consomme `/api/v1/dashboard/summary`, qui agrège les indicateurs
côté serveur. Le centre persistant de notifications est alimenté lors de la
publication des contenus santé et botanique ; il ne contient aucun détail médical.
Le périmètre A-12 est arbitré : prévention/nutrition, identification par image,
statistiques et paramètres d'administration restent reportés et sont marqués
« Prévu » dans la conception API.

## Notes

- **Windows** : activer le *Mode Développeur* pour activer les cibles desktop (liens symboliques) ;
  les cibles Web/Android/iOS ne sont pas affectées.
- **Redis** est provisionné dès maintenant pour les phases suivantes (rate limit distribué, files IA).
- **pgvector** est déjà dans l'image PostgreSQL pour le RAG cloisonné (phase IA).
- Pile full Docker (db + api migrée automatiquement) :
  `docker compose -f infrastructure/docker/docker-compose.yml up --build`.
