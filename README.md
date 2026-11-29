# AfriSmart

Plateforme intelligente au service de l'agriculture, de la santé et du savoir africain — ancrée au Sénégal, devise XOF.

## Structure du monorepo

| Dossier | Contenu |
|---|---|
| `apps/client_flutter` | Client Flutter (Web / Android / iOS) — Riverpod, GoRouter, Dio, design system AfriSmart |
| `backend` | API FastAPI — auth, users, RBAC, sessions, Alembic |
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

Tests : `pytest` (16 tests d'intégration sur SQLite via ASGI, sans service externe).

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

Qualité : `flutter analyze` · `flutter test --dart-define=AFRISMART_API_URL=https://api.example.org/api/v1`.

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

## Socle MVP livré (phase 1)

- **Authentification complète** : inscription (email ou téléphone), connexion, refresh avec rotation,
  déconnexion, mot de passe oublié/réinitialisé, sessions révocables (listing + révocation),
  Argon2id, rate limiting sur le login, journal d'audit.
- **Compte & préférences** : profil, préférences (langue, devise XOF, unités, consentement santé),
  export RGPD, suppression de compte (soft delete).
- **RBAC** : rôles user/contributor/expert/admin, permissions et garde `require_role`.
- **Shell responsive** : sidebar sombre ≥ 1024 px (nav + branding + déconnexion),
  barre de navigation inférieure sur mobile ; landing publique, dashboard, écrans modules
  en préparation, profil et paramètres.
- **i18n** français (gen-l10n), design system (tokens couleurs/espacements/rayons).

## Notes

- **Windows** : activer le *Mode Développeur* pour activer les cibles desktop (liens symboliques) ;
  les cibles Web/Android/iOS ne sont pas affectées.
- **Redis** est provisionné dès maintenant pour les phases suivantes (rate limit distribué, files IA).
- **pgvector** est déjà dans l'image PostgreSQL pour le RAG cloisonné (phase IA).
- Pile full Docker (db + api migrée automatiquement) :
  `docker compose -f infrastructure/docker/docker-compose.yml up --build`.
