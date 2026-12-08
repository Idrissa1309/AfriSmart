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
| 1 — Socle | Authentification, profils, préférences, sessions, rôles, shell Flutter et centre de notifications. | La définition CI `ci.yml.txt` n’est pas déclenchée par GitHub ; déploiement staging et plusieurs opérations de compte prévus. |
| 2 — Agriculture | Exploitations, parcelles, campagnes, plantations, activités, dépenses, recettes, récoltes, synthèse et estimation d'irrigation. | Stocks, événements d'irrigation, météo et analytics dédiées. |
| 3 — Santé | Maladies et workflow éditorial, sources, contacts d'urgence, notes et mesures personnelles avec consentement. | Endpoints dédiés à la prévention et à la nutrition. |
| 4 — Botanique | Catalogue, recherche, fiches, niveaux de preuve et workflow éditorial des plantes. | Identification par image et endpoints dédiés aux préparations. |
| 5 — IA | Assistant à quatre domaines, RAG, garde-fous, historique, citations et journaux de coûts. | Capacités avancées et fournisseurs vision ; les routes absentes listées dans l'API restent prévues. |

Le profil permet de demander la suppression du compte : accès bloqué immédiatement,
code à usage unique pour annuler pendant 7 jours, puis purge automatique des données
et des fiches éditoriales créées par le compte. L’application ne contrôle pas les
backups gérés par Render : le plan actuellement confirmé pour AfriSmart est PostgreSQL
Free / workspace Hobby. Selon la [documentation Render](https://render.com/docs/postgresql-backups),
Free ne fournit pas de sauvegarde logique ; le PITR est réservé aux bases payantes
(fenêtre Hobby de 3 jours, Pro+ de 7 jours). Le script Docker local ne protège pas la
base Render. Une sauvegarde externe chiffrée côté client avec `age`, vers Cloudflare R2
et planifiée quotidiennement par GitHub Actions, est préparée dans
`.github/workflows/backup-render-postgres.yml` et
`infrastructure/docker/scripts/backup-render-postgres-to-r2.sh`. Elle n’est pas active
tant que les secrets/variables Actions, l’accès externe Render et la règle de rétention
R2 ne sont pas configurés et vérifiés. Le guide détaillé de configuration et de
restauration est dans [docs/operations/guide-sauvegarde-render-r2.md](docs/operations/guide-sauvegarde-render-r2.md).

Dans **Settings → Secrets and variables → Actions**, créer les secrets
`RENDER_DATABASE_URL`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, et les variables
`R2_ACCOUNT_ID`, `R2_BUCKET`, `AGE_RECIPIENT` (clé publique `age` uniquement). Le job
reste ignoré tant que la variable `BACKUP_ENABLED` n’est pas exactement `true` ; ne la
définir qu’après configuration des secrets, de la connectivité et de l’expiration R2.
Le jeton R2 doit être limité au bucket de sauvegarde et autoriser lecture/écriture
d’objets afin que le workflow puisse lister et supprimer les anciens dumps. Le workflow
ne reçoit jamais la clé privée `age` : la conserver hors ligne pour la restauration.

Créer dans R2 une [règle de cycle de vie](https://developers.cloudflare.com/r2/buckets/object-lifecycles/)
qui supprime après 7 jours les objets sous le préfixe `afrismart/postgres/`. Le script
supprime aussi les dumps AfriSmart de plus de 7 jours sous ce seul préfixe lors d’une
exécution réussie ; la règle R2 reste nécessaire si le workflow ne s’exécute pas. Les
runners GitHub standard sont gratuits pour un dépôt public ; pour un dépôt privé,
l’utilisation dépend du quota du compte et peut être facturée au-delà
([tarification Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions)).
R2 inclut 10 Go-mois de stockage Standard gratuit ; les données au-delà de cette limite
peuvent être facturées ([tarification R2](https://developers.cloudflare.com/r2/pricing/)).
L’accès depuis un runner GitHub hébergé utilise une adresse IP
changeante : vérifier les restrictions réseau Render avant d’activer le workflow, sans
ouvrir une large plage d’adresses pour le contourner. Cloudflare indique que les objets
expirés sont généralement supprimés sous 24 heures, mais que le traitement peut parfois
prendre plus longtemps. Vérifier également la visibilité du dépôt et le quota de son
compte GitHub avant l’activation ; ils n’ont pas pu être confirmés depuis cet environnement.

Pour restaurer, configurer localement `R2_ACCOUNT_ID`, `R2_BUCKET`,
`AGE_IDENTITY_FILE`, et AWS CLI avec un jeton R2 restreint au bucket ; définir
`POSTGRES_PASSWORD` comme mot de passe temporaire local et l’exporter dans le terminal.
Définir ensuite un répertoire
privé `BACKUP_DIR`, télécharger le dump chiffré et son fichier `.sha256`, vérifier la
somme, puis déchiffrer localement avec la clé privée conservée hors ligne :

```sh
export BACKUP_DIR=/chemin/prive/afrismart-backup
BACKUP_NAME=afrismart-YYYYMMDDTHHMMSSZ.dump.age
BACKUP_KEY="afrismart/postgres/$BACKUP_NAME"
mkdir -m 700 -p "$BACKUP_DIR"
aws s3 cp "s3://$R2_BUCKET/$BACKUP_KEY" "$BACKUP_DIR/" \
  --endpoint-url "https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com" --region auto
aws s3 cp "s3://$R2_BUCKET/$BACKUP_KEY.sha256" "$BACKUP_DIR/" \
  --endpoint-url "https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com" --region auto
(cd "$BACKUP_DIR" && sha256sum -c "$BACKUP_NAME.sha256")
age --decrypt --identity "$AGE_IDENTITY_FILE" \
  --output "$BACKUP_DIR/${BACKUP_NAME%.age}" "$BACKUP_DIR/$BACKUP_NAME"
DUMP_NAME="${BACKUP_NAME%.age}"
(cd "$BACKUP_DIR" && sha256sum "$DUMP_NAME" > "$DUMP_NAME.sha256")

# Le volume et la base sont isolés de la production.
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml up -d db
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml exec db \
  sh -c 'until pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"; do sleep 1; done'
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml exec db \
  sh /scripts/verify-backup-postgres.sh "/backups/$DUMP_NAME"
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml down --volumes
```

Le dump déchiffré contient des données personnelles : le garder uniquement dans un
emplacement local protégé. Le service de vérification monte ce dossier en lecture seule
et utilise un volume PostgreSQL isolé ; `down --volumes` supprime uniquement ce volume de
test. Ne pas utiliser `restore-postgres.sh` contre la base de production pour un test de
restauration. Après le test, supprimer le dump déchiffré et sa somme locale si elle n’est
plus nécessaire. Le script Docker local conserve également ses propres dumps 7 jours,
mais ne remplace pas la copie hors site.

Pour vérifier ponctuellement un dump local sans toucher à la base applicative :

```sh
BACKUP_FILE=/backups/afrismart-YYYYMMDDTHHMMSSZ.dump
docker compose -f infrastructure/docker/docker-compose.prod.yml exec db \
  sh /scripts/verify-backup-postgres.sh "$BACKUP_FILE"
```

Le script restaure dans une base temporaire du même serveur PostgreSQL, vérifie les
tables essentielles et la version Alembic, puis supprime cette base temporaire. Cela
ne remplace ni une restauration hors site, ni la planification périodique du contrôle.

P3 vise une CI Web/Android/iOS, des artefacts de build, des logs JSON corrélés par
`X-Request-Id`, les audits opérationnels et une checklist multiplateforme. La définition
présente dans `.github/workflows/ci.yml.txt` n’est pas un workflow GitHub Actions actif ;
la CI devra être activée séparément. Le staging Docker, la signature iOS et les vrais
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
