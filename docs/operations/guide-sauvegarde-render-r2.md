# Configurer les sauvegardes Render vers Cloudflare R2

Ce guide décrit les actions à effectuer manuellement pour activer les sauvegardes de la
base PostgreSQL Render d’AfriSmart. Le workflow et les scripts sont présents dans le
dépôt, mais aucun compte Cloudflare ou Render n’a été configuré depuis le dépôt.

**Ne communiquez jamais dans une conversation, un ticket ou un commit** l’URL de base de
données, les clés R2 ou la clé privée `age`. Ce guide n’a besoin d’aucune de ces valeurs
en clair dans le dépôt.

## 1. Comprendre le fonctionnement

Le workflow [backup-render-postgres.yml](../../.github/workflows/backup-render-postgres.yml) :

1. s’exécute chaque jour à **02:17 UTC** sur la branche par défaut, ou manuellement
   depuis l’onglet **Actions** ;
2. ne démarre que si la variable GitHub `BACKUP_ENABLED` vaut exactement `true` ;
3. lit l’URL externe Render depuis un secret GitHub et exige TLS ;
4. crée un dump PostgreSQL temporaire, vérifie son format, le chiffre avec `age`, puis
   envoie à R2 uniquement le dump chiffré et son fichier de checksum ;
5. supprime les fichiers temporaires du runner et les anciens objets AfriSmart de plus
   de 7 jours sous le préfixe `afrismart/postgres/`.

La clé privée `age` n’est jamais fournie à GitHub Actions. La règle de cycle de vie R2
est nécessaire comme filet de sécurité si le workflow échoue ou ne s’exécute pas.
L’application effective de l’expiration par R2 est asynchrone et peut parfois prendre
plus de 24 heures.

### Coûts et réseau à vérifier

- Le plan Render Free confirmé ne fournit pas de sauvegardes logiques ni de PITR
  ([documentation Render](https://render.com/docs/postgresql-backups)).
- Le niveau gratuit R2 comprend 10 Go-mois de stockage Standard ; une taille supérieure
  peut être facturée ([tarification R2](https://developers.cloudflare.com/r2/pricing/)).
  Sept dumps ne sont gratuits que si le volume total reste dans le quota.
- Les runners GitHub standard sont gratuits pour les dépôts publics. Pour un dépôt privé,
  l’utilisation dépend du quota du compte et peut être facturée au-delà
  ([tarification Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions)).
  Vérifiez la visibilité du dépôt et la page de facturation Actions avant activation.
- Les adresses IP des runners GitHub hébergés changent. Vérifiez que l’URL externe de
  Render accepte ces connexions. **N’ouvrez pas une large plage d’adresses IP pour
  contourner une restriction.** Si une liste blanche stricte est obligatoire, arrêtez-vous
  et choisissez une méthode d’exécution compatible avant d’activer ce workflow.

## 2. Créer le bucket Cloudflare R2

1. Dans le tableau de bord Cloudflare, ouvrir **R2 Object Storage** et créer un bucket
   dédié à AfriSmart, par exemple `afrismart-backups`.
2. Copier l’**Account ID** Cloudflare et noter le nom exact du bucket. Ne pas les mettre
   dans un fichier de configuration commité.
3. Créer des identifiants S3 R2 limités à ce bucket avec les permissions **Object Read &
   Write**. Le job doit pouvoir téléverser, lister et supprimer les objets de sauvegarde.
   Copier l’Access Key ID et le Secret Access Key dans un gestionnaire de mots de passe
   temporairement ; ils seront ajoutés aux secrets GitHub à l’étape 5.
4. Ouvrir les paramètres du bucket, section **Object Lifecycle Rules**, et ajouter une
   règle :
   - filtre/prefix : `afrismart/postgres/` ;
   - expiration/suppression des objets après : `7 days`.
   Voir la [documentation des règles de cycle de vie R2](https://developers.cloudflare.com/r2/buckets/object-lifecycles/).
5. Si le bucket contient déjà d’autres règles, les conserver. La règle doit être limitée
   au préfixe ci-dessus pour ne pas supprimer d’autres objets.
6. Vérifier dans l’interface que la règle est activée et qu’elle vise le bon bucket et le
   bon préfixe.

Ne pas configurer le cycle de vie en remplaçant toute la configuration d’un bucket
partagé : une configuration complète peut écraser ses règles existantes.

## 3. Générer la paire de clés `age`

Cette opération se fait sur votre ordinateur, pas dans GitHub Actions :

1. Installer `age` depuis sa [source officielle](https://github.com/FiloSottile/age) pour
   votre système.
2. Créer un dossier protégé **hors du dépôt** et générer l’identité privée :

   ```sh
   mkdir -p "$HOME/.config/afrismart"
   age-keygen -o "$HOME/.config/afrismart/age-identity.txt"
   ```

3. Protéger ce fichier contre l’accès d’autres utilisateurs et en conserver une copie
   chiffrée hors ligne (gestionnaire de mots de passe sécurisé ou support protégé).
   **Ne pas le commiter, l’envoyer à GitHub ou le coller dans un message.** Sans cette
   clé privée, les sauvegardes chiffrées ne pourront pas être déchiffrées.
4. Extraire uniquement le destinataire public :

   ```sh
   age-keygen -y "$HOME/.config/afrismart/age-identity.txt"
   ```

   La sortie est une clé publique qui commence normalement par `age1`. C’est cette valeur
   qui sera utilisée comme variable GitHub `AGE_RECIPIENT`. Le script actuel attend un
   destinataire unique ; la rotation ou l’ajout de destinataires nécessite une mise à jour
   du workflow/script avant de changer de clé.

## 4. Récupérer l’URL externe de Render

1. Dans le tableau de bord Render, ouvrir la base PostgreSQL AfriSmart.
2. Repérer la section **Connections** et copier l’**External Database URL**. Ne pas
   utiliser l’URL interne : le runner GitHub n’est pas dans le réseau privé Render.
3. Cette URL contient un identifiant et un mot de passe. Ne pas la coller dans un terminal
   avec une valeur littérale, dans un ticket ou dans ce fichier ; l’enregistrer directement
   comme secret GitHub à l’étape suivante.
4. Vérifier les restrictions d’accès réseau de la base et la version majeure PostgreSQL
   affichée par Render. Le workflow impose `PGSSLMODE=require`.

Si Render ne permet pas la connexion depuis un runner GitHub hébergé sans ouvrir une plage
réseau trop large, **ne pas activer le workflow**. Il faudra d’abord choisir un runner ou
un planificateur qui respecte la politique d’accès réseau.

## 5. Ajouter secrets et variables dans GitHub

Dans le dépôt GitHub : **Settings → Secrets and variables → Actions**.

### Secrets

Créer ces trois *repository secrets* (les valeurs ne seront pas visibles après
enregistrement) :

| Nom exact | Valeur |
|---|---|
| `RENDER_DATABASE_URL` | URL externe PostgreSQL copiée depuis Render |
| `R2_ACCESS_KEY_ID` | Access Key ID de l’identifiant S3 R2 limité au bucket |
| `R2_SECRET_ACCESS_KEY` | Secret Access Key correspondant |

### Variables

Créer ces *repository variables* :

| Nom exact | Valeur |
|---|---|
| `R2_ACCOUNT_ID` | Account ID Cloudflare de 32 caractères hexadécimaux |
| `R2_BUCKET` | Nom exact du bucket R2 |
| `AGE_RECIPIENT` | Clé publique `age1...` seulement, jamais la clé privée |

Le préfixe R2 est fixé dans le workflow à `afrismart/postgres`. Il n’est pas nécessaire de
créer une variable pour celui-ci.

**Ne créez pas encore `BACKUP_ENABLED=true`.** Tant que cette variable est absente ou
différente de `true`, le job est ignoré et ne consomme pas de runner. N’activez pas une CI
ou un autre workflow en renommant ses fichiers dans le cadre de cette configuration : la
sauvegarde est indépendante.

## 6. Lancer et contrôler la première sauvegarde

Avant le lancement, confirmer que le bucket, la règle de rétention, les trois secrets,
les trois variables et l’accès réseau sont corrects.

1. Dans **Settings → Secrets and variables → Actions → Variables**, créer
   `BACKUP_ENABLED` avec la valeur exacte `true`.
2. Dans l’onglet **Actions**, ouvrir **Encrypted Render PostgreSQL backup**, cliquer sur
   **Run workflow**, choisir la branche par défaut et lancer le workflow.
3. Attendre la fin du job et vérifier qu’il est vert. En cas d’échec, lire le message
   d’erreur dans les logs sans copier/coller d’URL ou de secret. Corriger la cause et
   relancer manuellement.
4. Dans le bucket R2, vérifier la présence de deux objets sous
   `afrismart/postgres/` :
   - `afrismart-<date-UTC>.dump.age` ;
   - `afrismart-<date-UTC>.dump.age.sha256`.
5. Ne considérez pas la protection comme validée avant d’avoir réussi le test de
   restauration isolée de la section suivante.

Une fois activé, le workflow planifié s’exécutera tous les jours à 02:17 UTC. Vérifiez
régulièrement l’historique **Actions** et les alertes GitHub afin de détecter les échecs.

## 7. Tester une restauration dans une base isolée

Le test ci-dessous ne restaure jamais dans la base Render. Il déchiffre une copie locale,
puis utilise le [Compose de vérification](../../infrastructure/docker/docker-compose.backup-check.yml)
et le [script verify-backup-postgres.sh](../../infrastructure/docker/scripts/verify-backup-postgres.sh)
pour restaurer le dump dans une base temporaire.

### 7.1 Télécharger et vérifier le dump chiffré

Sur votre ordinateur, disposer d’AWS CLI configuré avec un identifiant R2 limité en
lecture au bucket (de préférence un identifiant distinct du jeton d’écriture du workflow).
Dans un terminal Bash, définir :

```sh
export R2_ACCOUNT_ID='votre-account-id'
export R2_BUCKET='votre-bucket'
export AGE_IDENTITY_FILE="$HOME/.config/afrismart/age-identity.txt"
export BACKUP_DIR="$HOME/afrismart-restore"
mkdir -m 700 -p "$BACKUP_DIR"
```

Lister les objets pour repérer le dump voulu :

```sh
aws s3 ls "s3://$R2_BUCKET/afrismart/postgres/" --recursive \
  --endpoint-url "https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com" \
  --region auto
```

Copier le nom complet du dump `.dump.age` souhaité, puis lancer les commandes suivantes
dans la même session en remplaçant la date :

```sh
BACKUP_NAME='afrismart-YYYYMMDDTHHMMSSZ.dump.age'
BACKUP_KEY="afrismart/postgres/$BACKUP_NAME"
aws s3 cp "s3://$R2_BUCKET/$BACKUP_KEY" "$BACKUP_DIR/" \
  --endpoint-url "https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com" --region auto
aws s3 cp "s3://$R2_BUCKET/$BACKUP_KEY.sha256" "$BACKUP_DIR/" \
  --endpoint-url "https://$R2_ACCOUNT_ID.r2.cloudflarestorage.com" --region auto
(cd "$BACKUP_DIR" && sha256sum -c "$BACKUP_NAME.sha256")
age --decrypt --identity "$AGE_IDENTITY_FILE" \
  --output "$BACKUP_DIR/${BACKUP_NAME%.age}" "$BACKUP_DIR/$BACKUP_NAME"
DUMP_NAME="${BACKUP_NAME%.age}"
(cd "$BACKUP_DIR" && sha256sum "$DUMP_NAME" > "$DUMP_NAME.sha256")
```

La première somme vérifie le fichier **chiffré téléchargé**. Le nouveau fichier
`$DUMP_NAME.sha256` est calculé sur le dump déchiffré, car le vérificateur de restauration
doit contrôler ce fichier.

### 7.2 Restaurer dans le Compose isolé

Vérifier que la version PostgreSQL de l’image `pgvector/pgvector:pg16` dans le Compose
correspond à la version majeure de la base Render. Si Render utilise une autre version,
adapter l’image de vérification avant le test ; ne pas conclure à une sauvegarde invalide
sur la seule base d’un décalage de versions.

Saisir un mot de passe **temporaire, local et différent** de celui de Render. La commande
`read -s` évite de l’ajouter à l’historique du terminal :

```sh
read -r -s -p "Mot de passe temporaire pour le conteneur de test : " POSTGRES_PASSWORD
printf '\n'
export POSTGRES_PASSWORD
```

Démarrer le service PostgreSQL dédié, attendre qu’il soit prêt, puis lancer le contrôle :

```sh
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml up -d db
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml exec db \
  sh -c 'until pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"; do sleep 1; done'
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml exec db \
  sh /scripts/verify-backup-postgres.sh "/backups/$DUMP_NAME"
```

Un résultat réussi confirme le checksum, le format du dump, la restauration dans une base
temporaire, la présence de tables essentielles et la version Alembic. Le script supprime
la base temporaire après le contrôle. À la fin, arrêter et supprimer **le volume de test
uniquement** :

```sh
docker compose -p afrismart-backup-check \
  -f infrastructure/docker/docker-compose.backup-check.yml down --volumes
```

Cette commande supprime le volume Docker isolé de vérification. Elle ne supprime pas le
fichier de sauvegarde source. Après le test, effacer le dump déchiffré et son checksum
local s’ils ne sont plus nécessaires :

```sh
rm -f -- "$BACKUP_DIR/$DUMP_NAME" "$BACKUP_DIR/$DUMP_NAME.sha256"
```

Ne lancez pas [restore-postgres.sh](../../infrastructure/docker/scripts/restore-postgres.sh)
sur la production pour tester une sauvegarde : ce script applique une restauration
destructive à la base ciblée.
Une restauration d’urgence en production doit être planifiée séparément, avec validation
de l’impact sur les données et idéalement une restauration préalable sur une nouvelle
base isolée.

## 8. Checklist d’activation

- [ ] Bucket R2 dédié créé ; nom et Account ID vérifiés.
- [ ] Identifiants R2 limités au bucket, permissions lecture/écriture nécessaires.
- [ ] Règle R2 activée pour le préfixe `afrismart/postgres/`, expiration à 7 jours.
- [ ] Clé publique `AGE_RECIPIENT` enregistrée ; clé privée conservée hors ligne.
- [ ] URL **externe** Render enregistrée dans `RENDER_DATABASE_URL`.
- [ ] `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_ACCOUNT_ID`, `R2_BUCKET` et
      `AGE_RECIPIENT` enregistrés dans le bon champ GitHub (secret ou variable).
- [ ] Restrictions réseau Render et coûts Actions/R2 vérifiés.
- [ ] `BACKUP_ENABLED=true` défini seulement après ces vérifications.
- [ ] Exécution manuelle terminée avec succès et deux objets observés dans R2.
- [ ] Restauration réelle testée dans le Compose PostgreSQL isolé.
- [ ] Clé privée jamais ajoutée au dépôt, à GitHub Actions ou aux logs.
