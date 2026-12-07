# AfriSmart — audit complet et plan de finalisation

**Date :** 6 décembre 2026  
**Périmètre :** dépôt, documentation, client Flutter, API FastAPI, migrations, tests, CI et infrastructure.  
**Nature :** audit statique du code complété par les validations locales indiquées ci-dessous.  
**Modifications applicatives :** aucune pendant cet audit. Ce rapport est le seul livrable créé.

## 1. Synthèse exécutive

AfriSmart est un monorepo comprenant un client Flutter Web/Android/iOS et une API FastAPI/SQLAlchemy/Alembic. Il couvre un produit agricole, sanitaire, botanique et conversationnel, avec authentification, rôles, données utilisateur, notifications et assistant IA/RAG.

Le socle est sérieux et plusieurs risques identifiés dans l’ancien état des lieux `AUDIT_ET_PLAN_ACTION.md` ont depuis été traités : configuration de production plus stricte, rate limiting Redis, reset par email Resend, amorçage administrateur audité, contrôles de santé PostgreSQL/Redis, journalisation corrélée, RAG initialisé au démarrage et continuité des conversations. Les tests backend actuels passent.

**Conclusion : le dépôt est un MVP avancé, mais il n’est pas encore prêt pour une livraison de production à des utilisateurs de données sensibles sans conditions.** Les blocages principaux sont :

1. l’export et la suppression de compte ne couvrent pas les données métier et ne disposent pas de parcours UI ;
2. les conditions et la politique de confidentialité sont acceptées par une case sans documents accessibles dans le dépôt ;
3. plusieurs onglets et actions d’administration sont des espaces réservés, pas des fonctionnalités ;
4. l’authentification Google présente dans les modifications locales n’est ni publiée sur Render ni intégrée au compose de production ;
5. la récupération des comptes téléphone seul n’est pas assurée ;
6. aucun contenu de production ni numéro d’urgence réel n’a été vérifié dans la base Render ;
7. la recette PostgreSQL, restauration, appareils réels et connexion Google avec identifiants de projet n’a pas été faite.

L’estimation d’avancement est **qualitative** : le socle est largement en place, les phases métier 2 à 5 sont partielles, et les phases avancées restent différées. Un pourcentage unique serait trompeur, car les besoins MVP et les fonctions « hors MVP » ne sont pas équivalents.

## 2. Méthode, limites et état du dépôt

L’examen a porté sur `README.md`, `docs/`, `apps/client_flutter/`, `backend/`, `infrastructure/docker/`, `.github/workflows/` et les tests. Les fonctionnalités ont été comparées aux routes API, aux écrans, aux adaptateurs de données et aux spécifications ; la seule présence d’un bouton n’a pas été considérée comme preuve d’implémentation.

Le répertoire de travail était déjà modifié au début de l’audit : des changements OAuth, migration, dépendances et documentation sont **locaux et non commités**. Ils ont été préservés. Les constats les concernant décrivent cet état local et le déploiement Render observé, pas une livraison.

### Validations exécutées

| Vérification | Résultat |
|---|---|
| `backend/.venv/Scripts/python.exe -m pytest -q` | **112 tests réussis** |
| `python -m compileall -q app migrations tests` | Réussi |
| Syntaxe YAML des deux Compose et de la CI | Réussie avec PyYAML |
| `git diff --check` | Réussi ; avertissements Windows habituels de conversion LF/CRLF |
| `flutter analyze` | Réussi, aucun problème signalé |
| `flutter test` | **51 tests réussis** |
| `flutter build web --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | Build réussi ; le contrôle préliminaire Wasm signale des incompatibilités de `flutter_secure_storage_web`, sans empêcher le build Web standard |
| `docker compose config` et démarrage Docker | Non exécutés : Docker n’est pas disponible dans cet environnement |
| Render `GET /health` | **HTTP 200**, état `ok`, environnement production au moment du contrôle |
| OpenAPI Render | `/api/v1/auth/login` présent ; `/api/v1/auth/google` absent au moment du contrôle |
| PostgreSQL réel, Resend réel, fournisseur IA réel, OAuth Google réel | Non vérifiés ; identifiants et environnement nécessaires indisponibles |
| Recette visuelle / appareils réels | Non réalisée ; pas de navigateur de recette ni d’appareil Android/iOS vérifié |

Les tests backend utilisent SQLite via ASGI ; ils ne prouvent pas le comportement sur PostgreSQL distant. Les tests Flutter sont principalement des tests widget/repository avec faux services ; ils ne constituent pas une recette E2E contre Render.

## 3. Compréhension du produit et points forts

### Objectif

Le produit cherche à proposer, en français et avec un ancrage sénégalais (XOF), un espace commun pour :

- gérer des exploitations, parcelles, campagnes, plantations, activités, dépenses, recettes et récoltes ;
- consulter des contenus de santé et de botanique avec précautions et sources ;
- suivre facultativement certaines données de santé avec consentement ;
- interroger un assistant IA cloisonné par domaine et appuyé sur un corpus ;
- administrer les utilisateurs et contenus par rôles.

### Points forts constatés

- Séparation compréhensible du monorepo : `apps/client_flutter/`, `backend/`, `infrastructure/docker/`, `docs/`.
- Backend modulaire FastAPI avec schémas validés, migrations, permissions serveur et modèles séparés par domaine.
- Argon2 pour les mots de passe, JWT access/refresh rotatif, révocation de sessions et protection par rôles.
- Rate limiting Redis utilisable en déploiement, limites de configuration de production et intégration Resend.
- Données de santé personnelles séparées des contenus publics et exclues du RAG ; consentement nécessaire au suivi personnel.
- Assistant avec règles de domaine, abstention, orientation urgence, journaux sans texte libre et historique de conversations.
- Client Flutter structuré par fonctionnalités, Riverpod, GoRouter, Dio, gestion de l10n, adaptation desktop/mobile et widgets testés.
- CI existante avec analyse, tests et builds Web/Android ; compose de production, TLS Caddy et scripts de sauvegarde/restauration fournis.
- Plusieurs défauts de l’ancien rapport sont maintenant corrigés : attribution du rôle, conversations IA, amorçage du RAG, provider HTTP asynchrone, configuration production, admin bootstrap, Redis, observabilité.

## 4. Inventaire des fonctionnalités et état actuel

| Domaine | État observé | Limites principales |
|---|---|---|
| Landing et navigation publique | Implémentées | La recette visuelle/réelle et le référencement Web ne sont pas validés. |
| Inscription email/téléphone et connexion mot de passe | API et écrans présents ; tests backend/widget | Création puis connexion sont deux opérations ; vérification d’adresse/téléphone absente. |
| Réinitialisation de mot de passe | API et écran ; email Resend en environnements non développement | Aucun SMS pour compte téléphone seul ; échec d’envoi reste générique côté utilisateur. |
| OAuth Google | Code local partiellement présent | Changements non publiés ; route absente de Render ; configuration Google, origine Web, empreinte Android et expérience réelle non vérifiées. |
| Profil et préférences | Lecture et mise à jour API/UI | Changement d’email/téléphone non vérifié ; choix de langue ne modifie pas la langue réellement affichée. |
| Sessions | Refresh, logout et endpoints de liste/révocation côté API | Pas d’écran utilisateur pour voir/révoquer les sessions. |
| Export/suppression de compte | Endpoints backend présents | Export limité ; suppression logique seulement ; aucun parcours frontend. |
| Dashboard | API d’agrégats et écran | Contenu réel dépend des données en base ; recette sur compte utilisateur réel non réalisée. |
| Notifications | Persistance, lecture/marquage et panneau Flutter | Le périmètre est celui des notifications éditoriales génériques, pas un centre complet de rappels métier. |
| Agriculture | API et écrans pour exploitations, détails, campagnes, plantations, activités, récoltes, finances et estimation d’irrigation | Stocks, événements d’irrigation, météo, cartes et analyses avancées explicitement reportés ; données de recette limitées. |
| Santé | Catalogue/fiches, sources, contacts, workflow éditorial, notes et mesures avec consentement | Prévention/nutrition séparées non livrées ; données réelles et validité des contacts de production non vérifiées. |
| Botanique | Catalogue, recherche, fiches, précautions et workflow d’édition | Identification par image et fonctions avancées non livrées ; contenu à alimenter et valider. |
| Assistant IA | API SSE, choix de domaine, historique, citations, contrôles et continuité | `echo` reste le défaut ; pas d’embeddings/vector search ; qualité/sûreté des réponses d’un fournisseur réel non démontrée. |
| Administration | Liste/recherche utilisateurs et changement de rôles opérationnels | Onglets Contenus/Statistiques/Paramètres sont des placeholders ; « Nouvel utilisateur » n’effectue aucune création. |
| Infrastructure | Compose développement/production, Caddy, Redis, scripts backup/restore | Docker non exécutable ici ; backups manuels locaux sans chiffrement/rétention démontrés ; PostgreSQL réel non testé. |

## 5. Observations classées et recommandations

Les priorités signifient : **Critique** = bloque la mise en production avec données personnelles ; **Élevée** = nécessaire avant lancement public ; **Moyenne** = fiabilité/UX à corriger avant livraison stable ; **Faible** = amélioration secondaire. Les tâches reportées hors MVP ne sont pas des bloqueurs tant que le périmètre n’est pas élargi.

### 5.1 Fonctionnalités manquantes

| ID | Élément, état et emplacement | Besoin / solution | Priorité / dépendances |
|---|---|---|---|
| M-01 | Prévention et nutrition comme routes autonomes ; `backend/app/modules/health/`, API et spécifications | Fonctionnalités absentes et déjà reportées dans A-12. Garder hors MVP ou implémenter après validation clinique, sources et tests éditoriaux. | Faible pour MVP ; dépend de la validation de contenu. |
| M-02 | Identification botanique par image, stocks, météo, analytics agricoles avancées ; backend, Flutter et docs de phases | Non livrés, explicitement phase 6. Ne pas les présenter comme actifs ; les prioriser seulement après besoins et données locales. | Faible / scope ultérieur. |
| M-03 | Statistiques et paramètres d’administration ; `apps/client_flutter/lib/features/admin/presentation/admin_page.dart`, backend | Pas de routes dédiées ni de vues fonctionnelles. Implémenter routes/permissions/écrans ou supprimer/masquer les onglets du MVP. | Élevée pour la cohérence d’interface ; dépend du périmètre admin. |
| M-04 | Administration éditoriale depuis Flutter ; `backend/app/modules/health/`, `botany/`, `apps/client_flutter/` | Des routes éditoriales existent, mais pas de parcours intégré dans l’onglet « Contenus ». Construire un éditeur avec workflow et contrôle de rôle, ou renvoyer vers une console documentée. | Élevée si l’équipe doit alimenter le contenu sans outils externes. |
| M-05 | Gestion des sessions, export et suppression côté client ; `apps/client_flutter/lib/features/settings/`, `features/auth/data/auth_api.dart` | **Export API complété :** l’endpoint renvoie les données détenues par l’utilisateur, sans secrets d’authentification, et interdit la mise en cache. Il reste à ajouter l’action d’export dans Flutter ; la révocation de sessions et la suppression côté client restent à faire selon la politique retenue. | Critique pour la suppression ; l’export reste inaccessible depuis l’interface. |
| M-06 | Récupération des comptes créés avec téléphone seul ; `backend/app/modules/auth/service.py`, `forgot_password_page.dart` | Le flux envoie uniquement un email ; un compte sans email ne reçoit aucun jeton. Ajouter un fournisseur SMS vérifié ou définir clairement une procédure de récupération alternative. | Élevée ; dépend d’un choix de fournisseur et de politique de coûts. |

### 5.2 Fonctionnalités commencées mais incomplètes

| ID | Élément, état et emplacement | Besoin / solution | Priorité / dépendances |
|---|---|---|---|
| T-01 | Google OAuth local, `backend/app/modules/auth/`, migration `0007`, `apps/client_flutter/.../google_sign_in_button*` | Le code et les dépendances sont dans l’arbre de travail, mais Render OpenAPI n’expose pas `/api/v1/auth/google`. Ajouter la variable au compose prod, finaliser Google Cloud Console, publier migration/API et rebuilder Flutter avec les deux identifiants requis. | Élevée ; dépend des identifiants client, des origines Web et du SHA-1 Android. |
| T-02 | Création admin « Nouvel utilisateur », `admin_page.dart` | Le bouton ouvre une boîte de dialogue informative avec uniquement « Annuler ». Remplacer par un vrai flux ou le retirer ; l’inscription publique existe déjà. | Moyenne ; dépend du besoin produit. |
| T-03 | Photo de profil, `features/settings/presentation/profile_page.dart` | « Modifier la photo » affiche « Bientôt disponible » ; aucun stockage média/upload n’est exposé. Cacher l’action ou implémenter upload sécurisé et stockage privé. | Faible ; dépend du service de stockage. |
| T-04 | Consentement d’inscription | La case est obligatoire mais les termes/politique n’ont pas de page/lien retrouvé dans le dépôt. Ajouter les documents versionnés et rendre les liens consultables avant consentement. | Critique ; dépend de validation juridique. |
| T-05 | Initialisation des contenus | Les migrations créent les tables mais n’initialisent pas un catalogue opérationnel de santé/botanique/contacts. Préparer des données éditoriales sourcées et vérifier leur présence sur Render ; ne pas assimiler le corpus de test à des contenus de production. | Élevée ; dépend des éditeurs et experts. |

### 5.3 Fonctionnalités à corriger

| ID | Élément, état et emplacement | Problème et solution proposée | Priorité / dépendances |
|---|---|---|---|
| C-01 | Export et suppression ; `backend/app/modules/users/router.py` | **Partiellement corrigé :** `/users/me/export` inclut les données agricoles détenues, les données santé personnelles, les contributions éditoriales de l’utilisateur, l’historique IA, les notifications, les préférences, les métadonnées de session et les événements d’audit filtrés ; il exclut les secrets d’authentification et détails réseau internes. La suppression reste logique et ne purge/anonymise pas toutes les données : définir conservation/anonymisation avant de la modifier. | **Critique pour la suppression** ; dépend de la politique juridique et de conservation. |
| C-02 | Langue profil/préférences ; `profile_page.dart`, `preferences_card.dart`, `app.dart`, `app/l10n/` | **Corrigé :** les deux interfaces indiquent uniquement le français, seule locale réellement chargée par `AfriSmartApp`. L’enregistrement du profil ne modifie plus une locale sans effet ; réintroduire d’autres choix après traduction et chargement complets. | Moyenne — terminé pour le périmètre français. |
| C-03 | Restauration de session ; `features/auth/data/auth_repository.dart` | `restoreSession()` efface les jetons sur toute `DioException`, y compris une panne réseau passagère, et non uniquement un refresh refusé. Ne supprimer la session que sur réponse d’authentification invalide/révocation ; préserver les jetons et présenter une erreur/reprise en cas d’indisponibilité. | Élevée pour UX et disponibilité. |
| C-04 | Inscription suivie d’une connexion ; `auth_repository.dart`, `auth/service.py` | Après création réussie, le client fait un appel séparé à `/login`. Si le second appel échoue, l’utilisateur voit une erreur alors que le compte existe ; un nouvel essai rencontre un conflit. Retourner une session lors de la création ou afficher clairement que le compte est créé et proposer connexion/reprise. | Moyenne. |
| C-05 | Modification des coordonnées de récupération ; `backend/app/modules/users/router.py`, `UserUpdateIn` | Email et téléphone peuvent être remplacés depuis une session sans vérification de possession. Ajouter vérification email/SMS, état non vérifié et interdiction d’utiliser une coordonnée non vérifiée pour le reset. | Élevée ; dépend du choix de fournisseurs. |
| C-06 | Révocation du consentement santé ; `users/router.py`, `UserPreference` | Le retrait du consentement met `health_consent_at` à `None`, supprimant la date du consentement précédent ; pas de journal spécifique de consentement observé. Conserver une trace datée d’octroi/retrait/version sans conserver inutilement les valeurs médicales. | Élevée ; dépend de la politique de consentement. |
| C-07 | `AFRISMART_GOOGLE_OAUTH_CLIENT_ID` dans le compose prod | La configuration backend accepte l’ID, mais `infrastructure/docker/docker-compose.prod.yml` ne le transmet pas au conteneur. Ajouter la variable optionnelle, vérifier `docker compose config` et les tests de configuration. | Élevée pour l’option Google ; dépend de T-01. |

### 5.4 Fonctionnalités à améliorer

| ID | Élément, état et emplacement | Amélioration proposée | Priorité |
|---|---|---|---|
| A-01 | Références RAG ; `backend/app/ai/retrieval.py`, `models/ai.py` | La recherche charge les chunks du domaine puis les classe lexicalement en Python ; elle ne s’appuie pas sur pgvector/embeddings. Les chunks santé/botanique emploient des intitulés de source génériques (« fiche validée »), même si les modèles possèdent `source_ids`. Ajouter recherche indexée et citations de sources réelles, avec statut/version et lien vérifiable. | Élevée avant volume ou réponses sensibles. |
| A-02 | Fiabilité des réponses externes ; `backend/app/ai/orchestrator.py`, `providers.py` | Les contraintes de sûreté sont en partie des instructions de prompt ; les citations sont celles des passages fournis et ne prouvent pas chaque affirmation du texte généré. Conserver `echo` comme mode sûr tant qu’un validateur de sortie, jeux d’évaluation par domaine et recette experte ne sont pas en place. | Élevée pour tout fournisseur génératif. |
| A-03 | Coûts IA | Rate limiting par utilisateur existe, mais budgets/coûts d’alerte et plafonds monétaires décrits dans les documents ne sont pas opérationnels. Ajouter limites observables et arrêt contrôlé par budget. | Moyenne ; dépend du fournisseur et du modèle économique. |
| A-04 | Protection du corpus RAG en multi-instance ; `ai/lifecycle.py` | L’amorçage vérifie un compteur puis réindexe si vide ; deux instances démarrées simultanément peuvent chacune voir la table vide. Ajouter verrou transactionnel/coordination ou amorçage de déploiement unique avant scaling. | Moyenne ; devient importante en multi-instance. |
| A-05 | Gestion des erreurs réseau | `restoreSession` et certains écrans de profil/settings n’offrent pas le même traitement/reprise d’erreur. Uniformiser les états offline, timeout, erreur API et action de reprise sans masquer les erreurs serveur. | Moyenne. |
| A-06 | Accessibilité/réactivité | Le code contient des contrôles responsive et des widgets réutilisables, mais aucun rapport d’audit clavier/lecteur d’écran/contraste ni de navigation réelle n’a été produit. Ajouter une recette d’accessibilité et corriger sur résultats concrets. | Moyenne. |

### 5.5 Nouvelles fonctionnalités recommandées

| ID | Recommandation et emplacement | Valeur / critères | Priorité |
|---|---|---|---|
| N-01 | Centre de vérification des coordonnées et statut email/téléphone, backend auth/users + UI profil | Aide récupération de compte et notifications fiables ; aucun contact non vérifié ne sert au reset. | Élevée. |
| N-02 | Parcours d’onboarding après inscription | Le document UX prévoit langue et préférences ; le parcours n’est pas intégré. À ajouter uniquement après résolution de la langue et définition des choix nécessaires. | Moyenne. |
| N-03 | Historique d’acceptation des conditions | Version du document, date, identité et retrait/consentement, avec minimisation ; utile pour audit légal. | Élevée ; dépend de validation juridique. |
| N-04 | Recette de restauration automatisée des backups | Exécuter périodiquement une restauration isolée et vérifier tables, migrations et disponibilité ; le hash seul ne prouve pas une restauration exploitable. | Élevée. |

### 5.6 Problèmes techniques et risques

| ID | Problème concret | Emplacement / effet | Priorité |
|---|---|---|---|
| P-01 | Référence de données sensibles incomplète | Modèles métier et `/users/me/export` ; risque de non-conformité si les données sont collectées avant que l’export/suppression soit complet. | Critique |
| P-02 | Pas de recette PostgreSQL du dépôt | `backend/tests/conftest.py` utilise SQLite ; différences SQL, JSONB, timezone et migrations sur PostgreSQL restent non prouvées. | Élevée |
| P-03 | Sauvegarde manuelle sans chiffrement/rétention/stockage distant démontré | `infrastructure/docker/scripts/backup-postgres.sh` écrit un dump sur le volume `/backups`; hash SHA-256 seulement. Définir chiffrement, hors-site, rétention, alertes et restauration testée. | Élevée |
| P-04 | CI iOS absente/ineffective | Seul `.github/workflows/ci.yml` est actif ; le fichier `ios-unsigned.yml.old` n’est pas un workflow reconnu par GitHub Actions. Le README évoque une CI iOS qui n’existe pas comme workflow actif. | Élevée si iOS fait partie de la livraison ; sinon déclarer iOS hors MVP. |
| P-05 | Environnement et données Render non vérifiables par le dépôt | Health Render HTTP 200 vérifie API/DB/Redis, mais pas le parcours inscription, email Resend, fournisseur IA, CORS du frontend ou qualité des données. | Élevée |
| P-06 | Documentation d’installation client générique | `apps/client_flutter/README.md` reste le README initial Flutter ; le README racine annonce encore **87 tests backend** alors que 112 tests backend ont été exécutés (les 51 tests Flutter annoncés sont confirmés). Synchroniser les instructions, résultats et périmètre. | Moyenne |
| P-07 | Documentation d’architecture et schéma de données partiellement cible | Le modèle de données décrit des schémas SQL `core/agriculture/health` et PostGIS, alors que les migrations utilisent des tables plates et l’image PostgreSQL est `pgvector/pgvector`, sans PostGIS. Indiquer clairement cible et choix actuellement déployé. | Moyenne |
| P-08 | Aucun test E2E navigateur/appareil identifié | Tests widget/API simulés ; pas de validation de connexion réelle, CORS du domaine Netlify, redirections web, deep link ou Android physique. | Élevée avant ouverture publique |
| P-09 | Charge RAG croissante | `search_chunks()` lit tous les chunks du domaine ; latence/mémoire augmentent avec le corpus. Ajouter mesure de volume et seuil de bascule vectorielle. | Moyenne |
| P-10 | Amorçage de contenu non prouvé sur Render | Pas de catalogue santé/botanique garanti par les migrations. Le contenu peut dépendre d’actions éditoriales après création admin. Vérifier compte admin, sources, contacts et état public avant démo/lancement. | Élevée |

### 5.7 UI/UX

| ID | Écran/zone | Constat et amélioration | Priorité |
|---|---|---|---|
| UX-01 | Administration | Onglets « Contenus », « Statistiques » et « Paramètres » affichent un état générique de construction ; bouton « Nouvel utilisateur » ouvre un dialogue sans action de création. Masquer ou terminer ces commandes. | Élevée |
| UX-02 | Inscription | Case de consentement non accompagnée de liens utilisables vers les documents juridiques. Afficher les textes/version avant accord. | Critique |
| UX-03 | Profil | Choix de langue Wolof/English non appliqué à l’interface ; ne proposer que les langues réellement prises en charge. | Moyenne |
| UX-04 | Profil | Changement de photo affiche « Bientôt disponible ». Le garder visuellement désactivé ou l’enlever si l’upload n’est pas livré. | Faible |
| UX-05 | Paramètres/sécurité | Pas de contrôle UI des sessions, export ou suppression de compte ; ajouter un parcours explicite avec confirmation et retour d’état. | Élevée |
| UX-06 | Erreurs d’authentification | Le message « Connexion au serveur impossible » ne distingue pas panne réseau, API indisponible ou erreur de configuration. Ajouter un état de diagnostic non sensible et une reprise ; ne pas afficher de secrets ni payload complet. | Moyenne |
| UX-07 | Responsive/accessibilité | Le code est adaptatif, mais aucun audit visuel ou clavier/lecteur d’écran sur navigateur et appareil n’a été exécuté. À traiter via la checklist de recette, pas par refonte spéculative. | Moyenne |

## 6. Feuille de route de finalisation

Les phases sont ordonnées pour réduire les risques avant d’ajouter des fonctions hors MVP. Les chemins cités sont ceux à examiner lors de la tâche ; les fichiers précis peuvent évoluer selon l’implémentation choisie.

### Phase 0 — Conditions de sécurité et de conformité (bloquante)

**Tâches :** C-01, T-04, C-06, N-03.

- Inventorier toutes les données par utilisateur : profil, fermes/finances, santé, conversations IA, notifications, sessions, audits.
- Décider durée de conservation, suppression logique/physique, anonymisation des logs et traitement des obligations légales locales.
- Étendre `/users/me/export` et suppression aux objets inclus dans cette politique ; ajouter audit, confirmation et gestion des sessions.
- Publier les conditions et la politique de confidentialité accessibles depuis inscription et paramètres ; conserver la version acceptée.
- Garder le suivi de consentement santé avec une trace d’octroi et de retrait.

**Fichiers concernés :** `backend/app/modules/users/`, `backend/app/models/`, `backend/migrations/versions/`, `apps/client_flutter/lib/features/settings/`, `apps/client_flutter/lib/features/auth/presentation/register_page.dart`, documentation juridique.

**Tests :** intégration export de tous les domaines, suppression/anonymisation, sessions révoquées, consentement auditable, liens UI.

**Terminé quand :** les données exportées correspondent à l’inventaire validé ; la suppression applique la politique à toutes les tables et ne laisse pas de compte authentifiable ; les documents juridiques sont accessibles et versionnés.

### Phase 1 — Parcours de compte et préparation du lancement

**Tâches :** T-01, M-06, C-03, C-04, C-05, T-05.

- Déployer l’endpoint Google avec migration et configuration ; ajouter l’ID au compose de production.
- Configurer client OAuth Web, origines HTTPS autorisées, package Android et empreintes SHA-1 ; reconstruire Flutter Web/Android avec les bons `--dart-define`.
- Fournir reset SMS ou limiter explicitement les comptes téléphone seul jusqu’à livraison de cette fonction.
- Vérifier les coordonnées avant d’en faire une méthode de récupération.
- Séparer panne réseau et rejet de refresh ; éviter qu’un démarrage hors ligne efface la session.
- Rendre l’inscription atomique côté expérience : session incluse à la création, ou état « compte créé, connexion à effectuer » réessayable.
- Initialiser et valider les contenus publiés, sources et contacts sur une base de recette/production.

**Fichiers concernés :** `backend/app/modules/auth/`, `backend/app/core/config.py`, `backend/migrations/versions/0007_google_oauth.py`, `infrastructure/docker/docker-compose.prod.yml`, `apps/client_flutter/lib/features/auth/`, `apps/client_flutter/lib/core/config/app_config.dart`, `.env.prod.example`.

**Tests :** tests des routes OAuth et de l’audience, compte existant non lié automatiquement, consentement nouveau compte, rate limit ; tests de reset SMS/email ; tests Flutter avec annulation, erreur réseau, erreur fournisseur, Android et Web ; requête OpenAPI après déploiement.

**Terminé quand :** les routes déployées sont visibles dans OpenAPI ; Google marche sur une recette réelle ; tous les cas de récupération ont un parcours réel ; un utilisateur ne reste pas bloqué après erreur réseau post-inscription.

### Phase 2 — Cohérence fonctionnelle et UX

**Tâches :** M-03, M-04, M-05, C-02, T-02, T-03, UX-01 à UX-07.

- Pour chaque écran, décider « fonctionnalité livrée » ou « hors MVP » ; masquer les onglets/actions sans route opérationnelle.
- Terminer l’administration retenue (édition de contenus, statistiques, paramètres), ou documenter une console externe et retirer les placeholders.
- Ajouter dans les paramètres les opérations de sécurité retenues : sessions, export et suppression.
- Ne proposer que les locales réellement disponibles ; activer d’autres langues après traduction/relecture humaine.
- Supprimer les messages statiques « bientôt disponible » quand une action donne l’impression d’être utilisable.
- Tester navigation, responsive, clavier, lecteur d’écran, états chargement/vide/erreur et erreurs réseau.

**Fichiers concernés :** `apps/client_flutter/lib/features/admin/`, `settings/`, `profile_page.dart`, `app/app.dart`, `app/l10n/`, routes API et documentation produit.

**Tests :** widgets pour chaque branche d’onglet/action, tests de routes protégées, vérification que les actions critiques aboutissent à une réponse API et que l’utilisateur voit les erreurs.

**Terminé quand :** aucune action visible n’est un no-op ou placeholder non signalé ; les rôles sont contrôlés par le backend ; la langue affichée correspond à la sélection.

### Phase 3 — IA, contenu et montée en charge maîtrisée

**Tâches :** A-01 à A-04, A-03, P-09, P-10.

- Exiger provenance réelle et validation éditoriale avant publication et ingestion RAG.
- Rendre les citations pointables vers la source/version réelle ; évaluer les réponses avec jeux de questions santé, botanique et agriculture relus par experts.
- Garder le mode `echo` si les garanties de la génération externe ne sont pas démontrées ; vérifier les réponses qui inventent faits/sources et les cas d’urgence.
- Ajouter métriques/quotas de coût explicites, notamment pour fournisseurs externes ; documenter le consentement avant tout envoi de données sensibles.
- Indexer de manière scalable si le corpus grossit ; sérialiser l’amorçage du corpus en déploiement multi-instance.

**Fichiers concernés :** `backend/app/ai/`, `backend/app/modules/ai/`, modèles RAG, migrations, tests IA et documentation de confidentialité.

**Tests :** tests d’isolation inter-domaines, citations traçables, abstention, prompt injection, panne fournisseur, limite coût/utilisateur, réindexation concurrente.

**Terminé quand :** chaque réponse sourcée renvoie à un contenu validé ; les limites coût et confidentialité sont observables ; les résultats d’évaluation sont acceptés par les responsables métier.

### Phase 4 — Fiabilité d’exploitation et livraison multiplateforme

**Tâches :** P-02 à P-08, P-04, P-03.

- Ajouter une CI sur PostgreSQL réel de test pour migration, contraintes, transactions et types timezone/JSON ; garder SQLite seulement pour les tests rapides.
- Formaliser sauvegardes chiffrées, destination hors site, rotation/rétention, alertes et exercices de restauration.
- Activer une workflow iOS valide sur runner macOS ou retirer iOS du périmètre de sortie ; `.yml.old` ne déclenche pas GitHub Actions.
- Produire builds vérifiables et artefacts par plateforme ; ajouter smoke tests après déploiement/staging et parcours E2E Web/Android.
- Mettre à jour README et docs d’architecture/contrats avec les comptes de tests réellement observés et les choix DB effectivement utilisés.
- Vérifier sur Render variables, CORS, migrations, Resend, Redis, contenus et logs sans divulguer de secrets.

**Fichiers concernés :** `.github/workflows/`, `infrastructure/docker/`, scripts backup/restore, `README.md`, `apps/client_flutter/README.md`, docs architecture/API/recette.

**Tests :** `flutter analyze`, `flutter test`, `flutter build web`, `flutter build apk`, iOS sur macOS si cible ; `pytest` sur SQLite et PostgreSQL ; migration upgrade depuis base vide et depuis version précédente ; restauration isolée ; smoke test Render.

**Terminé quand :** CI active par cible livrée ; builds archivés ; restauration réussie ; toutes les routes critiques et scénarios de déploiement sont vérifiés en staging.

### Phase 5 — Fonctions hors MVP

N’engager cette phase qu’après arbitrage produit et validation de données/experts : prévention/nutrition dédiées, stocks, météo, analytics avancées, identification botanique assistée, stockage média et langues locales. Chaque fonction doit obtenir sa source de données, sa politique de sécurité, son test de non-régression et ses critères de refus/incertitude avant apparition dans l’interface.

## 7. Checklist de validation avant livraison

### Produit et contenu

- [ ] Périmètre MVP et fonctions différées visibles dans l’app et la documentation.
- [ ] Catalogue Santé/Botanique et contacts d’urgence contrôlés sur la base de déploiement par des responsables compétents.
- [ ] Chaque contenu publié possède source, auteur/réviseur, statut, date et prochaine révision.
- [ ] Conditions d’utilisation et politique de confidentialité accessibles, versionnées et validées.

### Authentification et données personnelles

- [ ] Inscription email, téléphone, Google Web/Android et refus des doublons validés en staging.
- [ ] Reset mot de passe testé pour chaque type de compte effectivement accepté.
- [ ] Coordonnées de récupération vérifiées ; comptes suspendus/supprimés non authentifiables.
- [ ] Export complet et suppression/anonymisation couvrent toutes les données détenues.
- [ ] Sessions peuvent être listées et révoquées ; panne réseau ne détruit pas les jetons sans raison.
- [ ] Consentement santé horodaté, retirable et traçable.

### Backend et IA

- [ ] Tests backend verts sur SQLite et PostgreSQL de recette.
- [ ] Migrations depuis zéro et depuis la version déployée testées.
- [ ] Health check DB/Redis, rate limiting distribué, erreurs et corrélation `request_id` vérifiés.
- [ ] Modèle IA, confidentialité, citations, coûts et garde-fous évalués avec les responsables métier.
- [ ] Pas de clé, jeton, mot de passe, donnée santé ou texte libre dans logs/artefacts publics.

### Flutter et exploitation

- [ ] `AFRISMART_API_URL` correct au build et HTTPS en release ; CORS autorise uniquement les origines utiles.
- [ ] `flutter analyze`, suite de tests et build de chaque plateforme cible passent en CI.
- [ ] Parcours réels Web, Android et iOS (si livré) documentés ; navigation directe/refresh Web testés.
- [ ] Aucun bouton visible n’est fictif ; états vide/chargement/erreur sont compréhensibles.
- [ ] Backups chiffrés et hors site ; restauration périodique vérifiée ; alertes d’exploitation actives.
- [ ] README et documents API/architecture reflètent le code et les routes OpenAPI réellement déployés.

## 8. Sources principales examinées

- `README.md`, `docs/README.md`, `docs/specifications/produit-ux-ui.md`, `plan-phases-recette.md`, `recette-multiplateforme.md`.
- `docs/api/conception-api.md`, `docs/architecture/backend-fastapi.md`, `flutter.md`, `ia-rag.md`, `docs/database/modele-donnees-postgresql.md`.
- `backend/app/main.py`, `core/config.py`, `core/deps.py`, `core/email.py`, `core/rate_limit.py`, `core/security.py`, `modules/auth/`, `users/`, `agriculture/`, `health/`, `botany/`, `ai/`, `dashboard/`, `notifications/`, `app/ai/`, `app/models/`, migrations et tests.
- `apps/client_flutter/lib/app/`, `core/`, `features/`, `shared/`, `pubspec.yaml`, tests widgets/repository.
- `infrastructure/docker/docker-compose.yml`, `docker-compose.prod.yml`, `backend.Dockerfile`, `Caddyfile`, scripts de sauvegarde/restauration.
- `.github/workflows/ci.yml` et l’ancien fichier `ios-unsigned.yml.old`.

**Ce rapport ne remplace pas une recette métier, une revue juridique ou un audit de sécurité dynamique. Aucun déploiement, changement de configuration Render, appel fournisseur réel ni modification du code applicatif n’a été effectué pendant sa préparation.**
