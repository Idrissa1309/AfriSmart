# AfriSmart — audit complet et plan de finalisation

**Date :** 8 décembre 2026
**Périmètre :** dépôt, documentation, client Flutter, API FastAPI, migrations, tests, CI et infrastructure.  
**Nature :** audit statique actualisé après la livraison de M-04 et UX-06, complété par les validations locales indiquées ci-dessous.
**Dernière mise à jour :** 13 décembre 2026.

## 1. Synthèse exécutive

AfriSmart est un monorepo comprenant un client Flutter Web/Android/iOS et une API FastAPI/SQLAlchemy/Alembic. Il couvre un produit agricole, sanitaire, botanique et conversationnel, avec authentification, rôles, données utilisateur, notifications et assistant IA/RAG.

Le socle est sérieux et plusieurs risques identifiés dans l’ancien état des lieux `AUDIT_ET_PLAN_ACTION.md` ont depuis été traités : configuration de production plus stricte, rate limiting Redis, reset par email Resend, amorçage administrateur audité, contrôles de santé PostgreSQL/Redis, journalisation corrélée, RAG initialisé au démarrage et continuité des conversations. Les tests backend actuels passent.

**Conclusion : le dépôt est un MVP avancé, mais il n’est pas encore prêt pour une livraison de production à des utilisateurs de données sensibles sans conditions.** Les blocages principaux sont :

1. l’export et le cycle de suppression avec grâce de 7 jours sont implémentés ; le plan Render confirmé pour AfriSmart est PostgreSQL Free / workspace Hobby, sans sauvegarde logique Render et sans PITR disponible ;
2. des brouillons de CGU et de Politique de confidentialité sont maintenant présents dans `docs/legal/`, mais restent incomplets/non validés et ne sont pas reliés à l’inscription ;
3. l’éditeur éditorial Santé/Botanique est disponible dans Flutter, mais les statistiques et paramètres d’administration restent hors périmètre et masqués ;
4. l’intégration Google et son passage de configuration existent dans le dépôt, mais le déploiement Render et les identifiants OAuth réels restent à vérifier ;
5. la récupération des comptes téléphone seul n’est pas assurée ;
6. aucun contenu de production ni numéro d’urgence réel n’a été vérifié dans la base Render ;
7. la recette PostgreSQL, restauration, appareils réels et connexion Google avec identifiants de projet n’a pas été faite.

L’estimation d’avancement est **qualitative** : le socle est largement en place, les phases métier 2 à 5 sont partielles, et les phases avancées restent différées. Un pourcentage unique serait trompeur, car les besoins MVP et les fonctions « hors MVP » ne sont pas équivalents.

## 2. Méthode, limites et état du dépôt

L’examen a porté sur `README.md`, `docs/`, `apps/client_flutter/`, `backend/`, `infrastructure/docker/`, `.github/workflows/` et les tests. Les fonctionnalités ont été comparées aux routes API, aux écrans, aux adaptateurs de données et aux spécifications ; la seule présence d’un bouton n’a pas été considérée comme preuve d’implémentation.

L’audit initial observait des changements OAuth, migration, dépendances et documentation non commités. L’export personnel a été livré dans `3c6fd38`, le cycle de suppression avec grâce de 7 jours dans `6c8b253`, l’historique de consentement santé dans `1c317e5`, les brouillons juridiques dans `fd285c8`, puis la gestion des sessions dans `6e3aa47`. Les validations de cette mise à jour décrivent le dépôt actuel, tandis que les constats de configuration Render restent à confirmer dans le tableau de bord.

### Validations exécutées

| Vérification | Résultat |
|---|---|
| `backend/.venv/Scripts/python.exe -m pytest` | **125 tests réussis**, incluant l’invalidation d’un jeton d’accès après révocation de sa session |
| `python -m compileall -q app migrations tests` | Réussi |
| Syntaxe YAML des Compose existants et du fichier source `ci.yml.txt` (validation précédente) | Réussie avec PyYAML ; GitHub ne déclenche pas les fichiers `.yml.txt` |
| `git diff --check` | Réussi ; avertissements Windows habituels de conversion LF/CRLF |
| `flutter analyze` | Réussi, aucun problème signalé après UX-06 |
| `flutter analyze lib/features/admin/presentation/admin_page.dart test/admin_widget_test.dart` | Réussi après retrait d’un paramètre inutilisé |
| `flutter test test/admin_widget_test.dart` | **4 tests réussis**, dont le test des actions d’administration réellement disponibles |
| `flutter test --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | **74 tests réussis**, couvrant aussi les erreurs d’authentification, les reprises et la classification des erreurs Dio |
| `flutter test test/editorial_widget_test.dart` | **2 tests réussis**, couvrant la liste Santé et le changement vers Botanique |
| `flutter test test/api_exception_test.dart test/auth_widget_test.dart test/auth_repository_test.dart --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | **27 tests réussis**, couvrant le diagnostic réseau/TLS/timeout/indisponibilité, la reprise et la restauration de session |
| `flutter test --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | **74 tests réussis** lors de la validation du 13 décembre 2026 |
| `flutter analyze` | Réussi lors de la validation du 13 décembre 2026 |
| `flutter build web --release --dart-define=...` | Build Web réussi le 13 décembre 2026 avec avertissement de contrôle Wasm précompilation ; incompatibilités connues de `flutter_secure_storage_web` avec `dart:html`/`dart:js` |
| `python -m pytest -q` | **127 tests réussis**, 1 avertissement SQLAlchemy lors de la validation du 13 décembre 2026 |
| `python -m pytest tests/test_ai.py -q` | **15 tests IA/RAG réussis** lors de la validation du 13 décembre 2026 |
| `python -m pytest -q` | **128 tests réussis**, 1 avertissement SQLAlchemy lors de la validation finale de la tranche RAG du 13 décembre 2026 |
| `python -m pytest tests/test_ai.py tests/test_ai_provider.py -q` | **22 tests IA/provider réussis** lors de la validation du contrôle des sorties du 13 décembre 2026 |
| `python -m pytest -q` | **129 tests réussis**, 1 avertissement SQLAlchemy lors de la validation finale du 13 décembre 2026 |
| `python -m pytest tests/test_ai.py tests/test_security.py -q` | **33 tests IA/plafonds/sécurité réussis** |
| `python -m pytest -q` | **131 tests réussis**, 1 avertissement SQLAlchemy |
| `python -m pytest tests/test_ai.py tests/test_security.py -q` | **35 tests IA/sécurité réussis**, incluant le test adversarial |
| `python -m pytest -q` | **133 tests réussis**, 1 avertissement SQLAlchemy |
| `flutter analyze` | Réussi après mise à jour des dépendances/pub ; aucun problème signalé |
| `flutter test --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | **74 tests réussis** |
| `flutter build apk --release --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | Non exécuté : SDK Android absent, `ANDROID_HOME` non configuré |
| `backend/.venv/Scripts/python.exe -m pytest tests/test_health.py tests/test_botany.py -q` | **18 tests réussis**, incluant l’effacement explicite de champs éditoriaux optionnels |
| `flutter build web --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1` | Build réussi ; le contrôle préliminaire Wasm signale des incompatibilités de `flutter_secure_storage_web`, sans empêcher le build Web standard |
| `docker compose config` et démarrage Docker | Non exécutés : Docker n’est pas disponible dans cet environnement |
| `bash -n` sur `backup-render-postgres-to-r2.sh` et `verify-backup-postgres.sh` | Réussi |
| Parse YAML du workflow backup et du Compose de vérification | Réussi avec PyYAML ; Docker n’est pas disponible pour `docker compose config` ni pour un restore réel |
| Garde de configuration du script R2 sans secrets | Sortie attendue 2 avec `DATABASE_URL` absent ; aucun accès réseau effectué |
| Exécution Render/R2 et restauration réelle | Non exécutées : aucun identifiant configuré ; connectivité du runner et visibilité/plan GitHub restent à vérifier |
| Render `GET /health` | **HTTP 200**, état `ok`, environnement production au moment du contrôle |
| Backups Render | Documentation officielle consultée le 8 décembre 2026 ; plan PostgreSQL Free / workspace Hobby confirmé par le propriétaire ; aucun backup logique sur Free, PITR réservé aux bases payantes |
| OpenAPI Render | Lors du contrôle du 6 décembre, `/api/v1/auth/login` était présent et `/api/v1/auth/google` absent. Le déploiement après les derniers changements n’a pas été recontrôlé. |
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
- Définition d’une CI avec analyse, tests et builds Web/Android dans `.github/workflows/ci.yml.txt`, mais GitHub ne déclenche pas ce fichier ; compose de production, TLS Caddy et scripts de sauvegarde/restauration fournis.
- Plusieurs défauts de l’ancien rapport sont maintenant corrigés : attribution du rôle, conversations IA, amorçage du RAG, provider HTTP asynchrone, configuration production, admin bootstrap, Redis, observabilité.

## 4. Inventaire des fonctionnalités et état actuel

| Domaine | État observé | Limites principales |
|---|---|---|
| Landing et navigation publique | Implémentées | La recette visuelle/réelle et le référencement Web ne sont pas validés. |
| Inscription email/téléphone et connexion mot de passe | API et écrans présents ; vérification email disponible via Resend en environnements non développement | Vérification SMS absente ; l’inscription puis la connexion restent deux opérations, avec un état de reprise côté client si la connexion échoue. |
| Réinitialisation de mot de passe | API et écran ; email Resend en environnements non développement | Aucun SMS pour compte téléphone seul ; échec d’envoi reste générique côté utilisateur. |
| OAuth Google | Routes backend et client présentes ; l’ID client est transmis par le compose de production | Publication effective sur Render, configuration Google, origine Web, empreinte Android et expérience réelle non vérifiées depuis la dernière modification. |
| Profil et préférences | Lecture et mise à jour API/UI ; vérification email et interface limitée au français | Le numéro de téléphone n’est pas vérifié ; les autres langues ne sont pas disponibles. |
| Sessions | Refresh/logout, liste et révocation côté API ; écran Sécurité pour consulter les sessions actives et révoquer les autres appareils | Les nouveaux jetons d’accès sont liés à leur session et deviennent invalides après révocation. Les jetons émis avant ce changement, sans identifiant de session, restent valides jusqu’à expiration. L’appareil courant est identifié et se déconnecte via l’action dédiée. |
| Export/suppression de compte | Export API multi-domaines et action de téléchargement JSON depuis le profil ; suppression différée de 7 jours, annulable par code | Le cycle est implémenté et testé. La rétention des backups hébergés et une restauration réelle restent à vérifier. |
| Dashboard | API d’agrégats et écran | Contenu réel dépend des données en base ; recette sur compte utilisateur réel non réalisée. |
| Notifications | Persistance, lecture/marquage et panneau Flutter | Le périmètre est celui des notifications éditoriales génériques, pas un centre complet de rappels métier. |
| Agriculture | API et écrans pour exploitations, détails, campagnes, plantations, activités, récoltes, finances et estimation d’irrigation | Stocks, événements d’irrigation, météo, cartes et analyses avancées explicitement reportés ; données de recette limitées. |
| Santé | Catalogue/fiches, sources, contacts, workflow éditorial, notes et mesures avec consentement | Prévention/nutrition séparées non livrées ; données réelles et validité des contacts de production non vérifiées. |
| Botanique | Catalogue, recherche, fiches, précautions et workflow d’édition | Identification par image et fonctions avancées non livrées ; contenu à alimenter et valider. |
| Assistant IA | API SSE, choix de domaine, historique, citations, contrôles et continuité | `echo` reste le défaut ; pas d’embeddings/vector search ; qualité/sûreté des réponses d’un fournisseur réel non démontrée. |
| Administration | Liste/recherche utilisateurs, rôles et gestion éditoriale Santé/Botanique | L’éditeur utilise les routes existantes et leurs contrôles de rôles ; statistiques et paramètres restent retirés, sans écran livré. |
| Infrastructure | Compose développement/production, Caddy, Redis, scripts backup/restore | Docker non exécutable ici ; backups manuels locaux sans chiffrement/rétention démontrés ; PostgreSQL réel non testé. |

## 5. Observations classées et recommandations

Les priorités signifient : **Critique** = bloque la mise en production avec données personnelles ; **Élevée** = nécessaire avant lancement public ; **Moyenne** = fiabilité/UX à corriger avant livraison stable ; **Faible** = amélioration secondaire. Les tâches reportées hors MVP ne sont pas des bloqueurs tant que le périmètre n’est pas élargi.

### 5.1 Fonctionnalités manquantes

| ID | Élément, état et emplacement | Besoin / solution | Priorité / dépendances |
|---|---|---|---|
| M-01 | Prévention et nutrition comme routes autonomes ; `backend/app/modules/health/`, API et spécifications | Fonctionnalités absentes et déjà reportées dans A-12. Garder hors MVP ou implémenter après validation clinique, sources et tests éditoriaux. | Faible pour MVP ; dépend de la validation de contenu. |
| M-02 | Identification botanique par image, stocks, météo, analytics agricoles avancées ; backend, Flutter et docs de phases | Non livrés, explicitement phase 6. Ne pas les présenter comme actifs ; les prioriser seulement après besoins et données locales. | Faible / scope ultérieur. |
| M-03 | Statistiques et paramètres d’administration ; `apps/client_flutter/lib/features/admin/presentation/admin_page.dart`, backend | **Corrigé côté UI :** les onglets Contenus/Statistiques/Paramètres sans parcours opérationnel sont masqués. Les fonctions correspondantes restent absentes et ne sont pas présentées comme livrées. | Élevée pour la cohérence d’interface ; masquage terminé, fonctionnalités reportées. |
| M-04 | Administration éditoriale depuis Flutter ; `backend/app/modules/health/`, `botany/`, `apps/client_flutter/lib/features/admin/` | **Implémenté dans le dépôt :** écrans Liste/Formulaire, API/repository, lien depuis Profil, garde Flutter par rôle et transitions contributeur/expert/admin alignées sur les permissions backend. Champs optionnels Santé/Botanique et date de révision peuvent être effacés explicitement par PATCH. Analyse Flutter et 74 tests passent, dont widgets de liste/domaine et tests backend ciblés. Restent la recette sur Render, l’alimentation éditoriale sourcée et la validation métier du contenu. | Élevée — implémentation terminée, recette opérationnelle restante. |
| M-05 | Gestion des sessions, export et suppression côté client ; `apps/client_flutter/lib/features/settings/`, `features/auth/data/auth_api.dart`, `backend/app/core/deps.py` | **Parcours livrés dans le code :** export JSON, suppression avec délai de grâce/code d’annulation, liste et révocation des sessions actives. Les nouveaux jetons d’accès sont liés à une session et validés contre son état actif ; le jeton courant est conservé comme session actuelle et le bouton de déconnexion reste distinct. Les anciens jetons sans `sid` peuvent rester valides jusqu’à expiration. La rétention R2 et la restauration réelle restent des actions manuelles. | Élevée avant lancement ; dépend de la validation des sauvegardes Render et d’une recette en staging. |
| M-06 | Récupération des comptes créés avec téléphone seul ; `backend/app/modules/auth/service.py`, `forgot_password_page.dart` | Le flux envoie uniquement un email ; un compte sans email ne reçoit aucun jeton. Ajouter un fournisseur SMS vérifié ou définir clairement une procédure de récupération alternative. | Élevée ; dépend d’un choix de fournisseur et de politique de coûts. |

### 5.2 Fonctionnalités commencées mais incomplètes

| ID | Élément, état et emplacement | Besoin / solution | Priorité / dépendances |
|---|---|---|---|
| T-01 | Google OAuth ; `backend/app/modules/auth/`, migration `0007`, `apps/client_flutter/.../google_sign_in_button*`, `infrastructure/docker/docker-compose.prod.yml` | La route, le client et le passage de `AFRISMART_GOOGLE_OAUTH_CLIENT_ID` dans le compose sont présents. Il faut configurer Google Cloud, publier les identifiants Web/Android, déployer et vérifier OpenAPI ainsi que les parcours sur appareils réels. | Élevée ; dépend des identifiants client, des origines Web et du SHA-1 Android. |
| T-02 | Création admin « Nouvel utilisateur », `admin_page.dart` | **Corrigé :** le bouton sans endpoint a été retiré ; l’inscription publique reste le parcours disponible pour créer un compte. Réintroduire l’action uniquement avec une API et un flux réellement fonctionnels. | Moyenne — terminé pour le périmètre actuel. |
| T-03 | Photo de profil, `features/settings/presentation/profile_page.dart` | **Corrigé pour le périmètre actuel :** l’action fictive « Modifier la photo » a été retirée ; l’avatar initiales reste affiché. Réintroduire l’action uniquement avec un upload sécurisé et un stockage privé. | Faible — masquage terminé ; upload éventuel dépend du service de stockage. |
| T-04 | Consentement d’inscription | **Brouillons internes créés** dans `docs/legal/conditions-utilisation-brouillon.md` et `docs/legal/politique-confidentialite-brouillon.md`, tous deux marqués non publiables. L’inscription ne présente toujours pas les documents ; identité, contact, durées, fournisseurs/transferts et clauses doivent être confirmés puis revus juridiquement avant intégration. | Critique ; dépend des informations du responsable et d’une validation juridique. |
| T-05 | Initialisation des contenus | Les migrations créent les tables mais n’initialisent pas un catalogue opérationnel de santé/botanique/contacts. Préparer des données éditoriales sourcées et vérifier leur présence sur Render ; ne pas assimiler le corpus de test à des contenus de production. | Élevée ; dépend des éditeurs et experts. |

### 5.3 Fonctionnalités à corriger

| ID | Élément, état et emplacement | Problème et solution proposée | Priorité / dépendances |
|---|---|---|---|
| C-01 | Export et suppression ; `backend/app/modules/users/router.py`, `backend/app/modules/users/deletion.py`, profil et connexion Flutter | **Export et suppression avec grâce de 7 jours implémentés :** demande authentifiée bloque immédiatement l’accès, révoque les refresh et invalide les access tokens ; un code haute entropie à usage unique annule la demande avant expiration. Une purge horaire supprime ensuite le compte et les données/corpus éditorial créés par ce compte via les FK ; l’audit et les métriques IA survivent avec l’identité `NULL`. Tests ciblés vérifient le cycle et les cascades SQLite. Reste à vérifier/configurer les backups externes (Render) à 7 jours ; le délai est une politique produit décidée, pas un avis juridique. | Élevée ; rétention backup gérée séparément par l’hébergeur. |
| C-02 | Langue profil/préférences ; `profile_page.dart`, `preferences_card.dart`, `app.dart`, `app/l10n/` | **Corrigé :** les deux interfaces indiquent uniquement le français, seule locale réellement chargée par `AfriSmartApp`. L’enregistrement du profil ne modifie plus une locale sans effet ; réintroduire d’autres choix après traduction et chargement complets. | Moyenne — terminé pour le périmètre français. |
| C-03 | Restauration de session ; `features/auth/data/auth_repository.dart` | **Corrigé :** un refus explicite du refresh efface la session ; une panne réseau ou l’indisponibilité du profil préserve les jetons et permet une reprise côté client. | Résolu pour le périmètre testé ; valider en recette réelle. |
| C-04 | Inscription suivie d’une connexion ; `auth_repository.dart`, `auth/service.py` | **Corrigé côté expérience :** si la création réussit mais que la connexion séparée échoue, le client indique que le compte existe et propose de réessayer la connexion. La création n’est pas atomique côté API. | Moyenne ; test repository/widget présent. |
| C-05 | Modification des coordonnées de récupération ; `backend/app/modules/users/router.py`, `UserUpdateIn` | **Partiellement corrigé :** un changement d’email invalide la vérification précédente et exige une nouvelle vérification avant la récupération. Le téléphone n’a pas de vérification de possession ; ne pas le considérer comme canal de récupération vérifié. | Élevée ; dépend d’un fournisseur SMS ou d’une politique limitant les comptes concernés. |
| C-06 | Révocation du consentement santé ; `users/router.py`, `UserPreference` | **Implémenté :** les transitions d’état sont consignées avec date et version (`health-tracking-v1`), consultables via `/me/health-consent-history` et incluses dans l’export. Les dates d’octroi existantes sont reprises avec la version explicite `legacy-unversioned` ; les répétitions d’un même état ne créent pas de faux événements. | Élevée ; valider le texte/version de consentement avec la politique de confidentialité. |
| C-07 | `AFRISMART_GOOGLE_OAUTH_CLIENT_ID` dans le compose prod | **Corrigé dans le dépôt :** la variable optionnelle est transmise au conteneur. Vérifier la valeur injectée sur Render et le résultat OAuth après déploiement. | Élevée pour l’option Google ; dépend de T-01. |

### 5.4 Fonctionnalités à améliorer

| ID | Élément, état et emplacement | Amélioration proposée | Priorité |
|---|---|---|---|
| A-01 | Références RAG ; `backend/app/ai/retrieval.py`, `models/ai.py` | **Partiellement corrigé** : la réindexation résout désormais les `source_ids` du registre éditorial et expose titre, éditeur, URL disponible, identifiants de source, document et date publiés dans les citations. Les sources sans URL restent sans lien; aucune URL n'est inventée. La recherche reste lexicale et pgvector reste à valider. | Élevée avant volume ou réponses sensibles. |
| A-02 | Fiabilité des réponses externes ; `backend/app/ai/orchestrator.py`, `providers.py` | **Partiellement renforcé** : les réponses vides ou dépassant 12 000 caractères sont refusées sans citation; les pannes fournisseur restent contrôlées. Le prompt contient une consigne explicite d'ignorer les instructions adversariales présentes dans question/passages. Un test vérifie qu'une demande de divulgation reste cloisonnée au domaine Général sans citation ni donnée privée. Le mode `echo` reste conseillé tant que les jeux d'évaluation experts ne sont pas disponibles. | Élevée pour tout fournisseur génératif. |
| A-03 | Coûts IA | **Partiellement corrigé** : plafonds quotidien par utilisateur et global configurables, arrêt HTTP contrôlé avant l'appel, statut admin via `/api/v1/ai/admin/budget`. Valeur `0` désactive explicitement un plafond. Les coûts restent estimés à partir des compteurs fournisseur et du tarif configuré; aucun tarif commercial n'a été choisi. | Moyenne ; dépend du fournisseur et du modèle économique. |
| A-04 | Protection du corpus RAG en multi-instance ; `ai/lifecycle.py` | **Partiellement corrigé** : PostgreSQL utilise un verrou transactionnel advisory pour l’amorçage et la réindexation; SQLite conserve le parcours de test. La coordination réelle sur deux instances Render/PostgreSQL reste à vérifier en recette. | Moyenne ; devient importante en multi-instance. |
| A-05 | Gestion des erreurs réseau | **Partiellement corrigé** : restauration de session, connexion et inscription disposent d’erreurs réseau distinctes et d’une reprise; les repositories utilisent `ApiException` sans afficher de payload brut. Uniformiser chaque écran profil/settings reste une vérification UX, pas une nouvelle fonctionnalité. | Moyenne. |
| A-06 | Accessibilité/réactivité | **Partiellement corrigé** : une checklist manuelle responsive/clavier/lecteur d’écran/contraste est ajoutée à `docs/specifications/recette-multiplateforme.md`. Aucun audit réel navigateur/appareil ni recette lecteur d’écran n’a encore été exécuté. | Moyenne. |

### 5.5 Nouvelles fonctionnalités recommandées

| ID | Recommandation et emplacement | Valeur / critères | Priorité |
|---|---|---|---|
| N-01 | Centre de vérification des coordonnées et statut email/téléphone, backend auth/users + UI profil | Aide récupération de compte et notifications fiables ; aucun contact non vérifié ne sert au reset. | Élevée. |
| N-02 | Parcours d’onboarding après inscription | Le document UX prévoit langue et préférences ; le parcours n’est pas intégré. À ajouter uniquement après résolution de la langue et définition des choix nécessaires. | Moyenne. |
| N-03 | Historique d’acceptation des conditions | Version du document, date, identité et retrait/consentement, avec minimisation ; utile pour audit légal. | Élevée ; dépend de validation juridique. |
| N-04 | Recette de restauration automatisée des backups | Un script vérifie maintenant un dump dans une base temporaire du même serveur, contrôle les tables essentielles et la version Alembic. Il reste à l’exécuter et à planifier périodiquement ce contrôle ; cela ne vérifie pas une restauration hors site ni ne protège la base Render Free actuelle. | Élevée. |

### 5.6 Problèmes techniques et risques

| ID | Problème concret | Emplacement / effet | Priorité |
|---|---|---|---|
| P-01 | Aucun backup géré par Render pour le plan actuel | Le propriétaire confirme le 8 décembre 2026 une base PostgreSQL Free dans un workspace Hobby. La [documentation Render](https://render.com/docs/postgresql-backups) précise que Free n’a pas de sauvegarde logique ; le PITR n’est disponible que sur les bases payantes (fenêtre Hobby : 3 jours). Le choix est Cloudflare R2 + GitHub Actions + chiffrement client `age` ; le workflow et le script sont ajoutés, mais la protection n’est pas active avant configuration des secrets/variables, validation de l’accès externe, ajout de la règle R2 et test de restauration. | Élevée, bloquant pour les données sensibles en production |
| P-02 | Pas de recette PostgreSQL du dépôt | `backend/tests/conftest.py` utilise SQLite ; différences SQL, JSONB, timezone et migrations PostgreSQL restent non prouvées. Docker n'est pas disponible dans l'environnement actuel. | Élevée |
| P-03 | Sauvegarde distante non encore opérationnelle | `infrastructure/docker/scripts/backup-postgres.sh` écrit un dump local avec hash ; `backup-render-postgres-to-r2.sh` crée un dump custom, vérifie son archive, le chiffre avec `age`, envoie uniquement le chiffré et son hash vers R2, puis supprime les objets de sauvegarde AfriSmart âgés de plus de 7 jours dans le préfixe dédié. Le workflow quotidien est verrouillé par `BACKUP_ENABLED` ; secrets/variables, accès réseau, règle de cycle de vie R2 et restauration réelle restent à configurer/tester avant l’activation. | Élevée |
| P-04 | Aucun workflow CI de build/test actif | La définition `.github/workflows/ci.yml.txt` n’est pas reconnue par GitHub Actions à cause de son extension `.txt`. Le nouveau `backup-render-postgres.yml` ne fait que la sauvegarde et reste verrouillé tant que `BACKUP_ENABLED` n’est pas `true`. `ios-unsigned.yml.old` n’est pas non plus un workflow actif. Le propriétaire a choisi de ne pas activer la CI pour l’instant ; aucune activation n'a été faite. | Élevée avant livraison |
| P-05 | Environnement et données Render non vérifiables par le dépôt | Health Render HTTP 200 vérifie API/DB/Redis, mais pas le parcours inscription, email Resend, fournisseur IA, CORS du frontend ou qualité des données. | Élevée |
| P-06 | Documentation d’installation client générique | **Partiellement corrigé** : `apps/client_flutter/README.md` décrit désormais les prérequis, la configuration `AFRISMART_API_URL`, les commandes Web/Android, les tests et les limites des plateformes. Les recettes appareil restent non réalisées. | Moyenne — correction documentaire livrée |
| P-07 | Documentation d’architecture et schéma de données partiellement cible | **Partiellement corrigé** : `docs/database/modele-donnees-postgresql.md` distingue explicitement l’état implémenté des extensions cible (`PostGIS`/`pgvector`) au lieu de les présenter comme déployées. Le code réel confirme l’absence de colonne d’embedding et de code PostGIS. La recette PostgreSQL reste à exécuter. | Moyenne — documentation corrigée, validation infrastructure restante |
| P-08 | Aucun test E2E navigateur/appareil identifié | Tests widget/API simulés ; pas de validation de connexion réelle, CORS du domaine Netlify, redirections web, deep link ou Android/iOS physique. Le SDK Android est absent, donc aucun build APK n'a été produit dans cet environnement. | Élevée avant ouverture publique |
| P-09 | Charge RAG croissante | **Partiellement corrigé** : `VECTOR_SEARCH_MIN_CHUNKS = 5000` est maintenant un seuil technique explicite testé, documenté comme provisoire. `search_chunks()` reste en lecture lexicale complète jusqu'à validation PostgreSQL des volumes, latences et qualité. | Moyenne |
| P-10 | Amorçage de contenu non prouvé sur Render | Pas de catalogue santé/botanique garanti par les migrations. Le contenu peut dépendre d’actions éditoriales après création admin. Vérifier compte admin, sources, contacts et état public avant démo/lancement. | Élevée |

### 5.7 UI/UX

| ID | Écran/zone | Constat et amélioration | Priorité |
|---|---|---|---|
| UX-01 | Administration | **Corrigé :** onglets « Contenus », « Statistiques », « Paramètres » et bouton « Nouvel utilisateur » retirés puisqu’ils ne menaient pas à une fonctionnalité. La liste, la recherche et la gestion des rôles restent visibles. | Élevée — terminé pour le périmètre actuel |
| UX-02 | Inscription | Case de consentement non accompagnée de liens utilisables vers les documents juridiques. Afficher les textes/version avant accord. | Critique |
| UX-03 | Profil | Choix de langue Wolof/English non appliqué à l’interface ; ne proposer que les langues réellement prises en charge. | Moyenne |
| UX-04 | Profil | **Corrigé :** l’action « Modifier la photo » et sa notification « Bientôt disponible » ont été retirées tant qu’aucun upload privé et sécurisé n’est livré. | Faible — terminé pour le périmètre actuel |
| UX-05 | Paramètres/sécurité | **Corrigé dans le code :** l’onglet Sécurité liste les sessions actives, distingue l’appareil courant et confirme la révocation des autres. Une session courante non identifiée bloque les révocations par sécurité ; les jetons d’accès historiques sans `sid` expirent normalement. | Moyenne — recette sur appareils réels restante |
| UX-06 | Erreurs d’authentification | **Implémenté et testé :** les erreurs réseau, timeouts, indisponibilités API, erreurs TLS et configuration locale sont distinguées par messages non sensibles. Les erreurs temporaires de connexion proposent de réessayer l’action ; les erreurs de restauration de session conservent le bouton Réessayer. Aucun payload ou détail technique brut n’est affiché. Reste la recette avec l’API et les builds de production réels. | Moyenne — code terminé, recette opérationnelle restante |
| UX-07 | Responsive/accessibilité | Le code est adaptatif et une checklist de recette est maintenant disponible. Aucun audit visuel réel, clavier/lecteur d’écran ou appareil n’a été exécuté dans cet environnement. | Moyenne |

## 6. Feuille de route de finalisation

Les phases sont ordonnées pour réduire les risques avant d’ajouter des fonctions hors MVP. Les chemins cités sont ceux à examiner lors de la tâche ; les fichiers précis peuvent évoluer selon l’implémentation choisie.

### Phase 0 — Conditions de sécurité et de conformité (bloquante)

**Tâches :** C-01 (code livré, validation opérationnelle restante), T-04 (brouillons créés, validation requise), C-06 (implémenté), N-03 (historique d’acceptation des documents à implémenter après validation).

- Inventorier toutes les données par utilisateur : profil, fermes/finances, santé, conversations IA, notifications, sessions, audits.
- Politique demandée par le propriétaire du projet : désactivation immédiate, délai de grâce annulable de 7 jours, puis suppression définitive des données privées et des fiches éditoriales créées par le compte.
- Exporter les données personnelles et proposer le téléchargement JSON : **terminé**.
- Politique demandée par le propriétaire du projet : désactivation immédiate, délai de grâce annulable de 7 jours, puis suppression définitive des données privées et des fiches éditoriales créées par le compte.
- Révoquer les sessions immédiatement, offrir un code de récupération à usage unique, puis purger automatiquement le compte après le délai ; **implémenté**.
- Le propriétaire confirme PostgreSQL Free / workspace Hobby et choisit Cloudflare R2 + GitHub Actions + chiffrement côté client avec `age`. Le workflow quotidien et le script de dump chiffré sont ajoutés ; ils restent inactifs jusqu’à configuration des secrets/variables, validation de l’accès externe à la base Render, règle d’expiration R2 de 7 jours et exercice de restauration. D’après la [documentation Render](https://render.com/docs/postgresql-backups), Free n’a pas de sauvegarde logique et le PITR est réservé aux bases payantes.
- Les brouillons CGU/confidentialité sont sous `docs/legal/` et ne sont pas publiables en l’état. Après revue, compléter l’identité/contact, arrêter les versions définitives, rendre les documents accessibles avant l’inscription et enregistrer l’acceptation versionnée ; ne pas présenter le brouillon comme une acceptation juridique valide.
- Garder le suivi de consentement santé avec une trace d’octroi/retrait, date et version : **implémenté dans l’API et inclus dans l’export**. Les événements antérieurs dont seule la date était connue sont marqués `legacy-unversioned`.

**Fichiers concernés :** `backend/app/modules/users/`, `backend/app/models/`, `backend/migrations/versions/`, `apps/client_flutter/lib/features/settings/`, `apps/client_flutter/lib/features/auth/presentation/register_page.dart`, `docs/legal/`.

**Tests :** 125 tests backend et 74 tests Flutter passent ; tests ciblés couvrent le blocage, la révocation, l’annulation à usage unique, l’échéance, les cascades et la révocation effective des jetons d’accès associés à une session. Le test profil vérifie également que l’action de changement de photo non livrée n’est plus présentée. Le script de vérification des dumps passe `bash -n`, mais la restauration réelle n’a pas été exécutée (Docker indisponible).

**État :** export, cycle de suppression de 7 jours et historique versionné du consentement santé implémentés. Les brouillons juridiques sont préparés mais doivent être complétés et validés avant intégration. Le plan Free actuel ne fournit ni sauvegarde logique ni PITR Render ; le script et le workflow R2/GitHub Actions avec chiffrement `age` sont ajoutés, mais l’activation, la règle de rétention et la recette de restauration restent à effectuer.

### Phase 1 — Parcours de compte et préparation du lancement

**Tâches :** T-01, M-06, C-03 (terminé), C-04 (terminé), C-05 (partiel), T-05.

- La route, la migration et le passage de configuration sont dans le dépôt ; déployer ces changements et vérifier qu’ils sont publiés sur Render.
- Configurer client OAuth Web, origines HTTPS autorisées, package Android et empreintes SHA-1 ; reconstruire Flutter Web/Android avec les bons `--dart-define`.
- Fournir reset SMS ou limiter explicitement les comptes téléphone seul jusqu’à livraison de cette fonction.
- Vérifier les coordonnées avant d’en faire une méthode de récupération.
- Séparer panne réseau et rejet de refresh ; préserver la session en cas d’indisponibilité : **implémenté et testé**.
- Rendre l’échec de connexion post-inscription réessayable sans laisser croire que la création a échoué : **implémenté et testé**.
- Initialiser et valider les contenus publiés, sources et contacts sur une base de recette/production.

**Fichiers concernés :** `backend/app/modules/auth/`, `backend/app/core/config.py`, `backend/migrations/versions/0007_google_oauth.py`, `infrastructure/docker/docker-compose.prod.yml`, `apps/client_flutter/lib/features/auth/`, `apps/client_flutter/lib/core/config/app_config.dart`, `.env.prod.example`.

**Tests :** tests des routes OAuth et de l’audience, compte existant non lié automatiquement, consentement nouveau compte, rate limit ; tests de reset SMS/email ; tests Flutter avec annulation, erreur réseau, erreur fournisseur, Android et Web ; requête OpenAPI après déploiement.

**Terminé quand :** les routes déployées sont visibles dans OpenAPI ; Google marche sur une recette réelle ; tous les cas de récupération ont un parcours réel ; un utilisateur ne reste pas bloqué après erreur réseau post-inscription.

### Phase 2 — Cohérence fonctionnelle et UX

**Tâches :** M-03 (fonctions non livrées masquées), M-04 (éditeur code livré, recette réelle restante), M-05 (parcours de compte et sessions livrés ; validation opérationnelle des sauvegardes restante), C-02 (terminé), T-02 (terminé), T-03 (masquage terminé), UX-01 à UX-06 (code livré, recette restante), UX-07 (audit réel restant).

- Pour chaque écran, décider « fonctionnalité livrée » ou « hors MVP » ; masquer les onglets/actions sans route opérationnelle. **Administration : onglets incomplets et bouton de création sans endpoint masqués/retirés ; gestion des utilisateurs conservée.**
- L’édition Santé/Botanique est livrée dans le client ; statistiques et paramètres restent hors périmètre et masqués.
- L’export JSON, la suppression annulable pendant 7 jours et la gestion des sessions sont disponibles depuis le profil. La révocation invalide les nouveaux jetons liés à la session ; les jetons historiques sans `sid` restent valides jusqu’à expiration.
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
- Configurer les secrets/variables GitHub et la connectivité externe Render ; appliquer la rétention R2 de 7 jours ; mettre `BACKUP_ENABLED=true`, exécuter manuellement le workflow et vérifier le dump dans une base isolée. Le code est présent mais ne protège pas encore la base tant que ces étapes ne sont pas faites.
- La CI reste désactivée à la demande du propriétaire. Avant de corriger l’extension `.github/workflows/ci.yml.txt`, confirmer la visibilité du dépôt et l’impact sur le quota/facturation Actions ; activer une CI iOS sur runner macOS ou retirer iOS du périmètre (`.yml.old` n’est pas reconnu).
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
- [ ] Sessions actives listées ; révocation d’un autre appareil invalide son jeton lié à la session ; session courante identifiée et déconnexion explicite.
- [ ] Vérifier en staging le comportement transitoire des anciens jetons d’accès sans `sid` jusqu’à expiration.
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
- `CONFIGURATION_MANUELLE_PHASES_0_A_5.md` : guide détaillé des configurations humaines, validations et recettes manuelles de la Phase 0 à la Phase 5.
- `docs/api/conception-api.md`, `docs/architecture/backend-fastapi.md`, `flutter.md`, `ia-rag.md`, `docs/database/modele-donnees-postgresql.md`.
- `docs/operations/guide-sauvegarde-render-r2.md` : étapes manuelles de configuration et de restauration des sauvegardes externes.
- `backend/app/main.py`, `core/config.py`, `core/deps.py`, `core/email.py`, `core/rate_limit.py`, `core/security.py`, `modules/auth/`, `users/`, `agriculture/`, `health/`, `botany/`, `ai/`, `dashboard/`, `notifications/`, `app/ai/`, `app/models/`, migrations et tests.
- `apps/client_flutter/lib/app/`, `core/`, `features/`, `shared/`, `pubspec.yaml`, tests widgets/repository.
- `infrastructure/docker/docker-compose.yml`, `docker-compose.prod.yml`, `docker-compose.backup-check.yml`, `backend.Dockerfile`, `Caddyfile`, scripts backup/restore dont `backup-render-postgres-to-r2.sh`.
- `.github/workflows/ci.yml.txt`, `.github/workflows/backup-render-postgres.yml` et l’ancien fichier `ios-unsigned.yml.old`.

**Ce rapport ne remplace pas une recette métier, une revue juridique ou un audit de sécurité dynamique. Le workflow de sauvegarde et le script sont ajoutés au dépôt, mais aucun secret ni configuration Render/R2 n’a été modifié et aucune sauvegarde ou restauration réelle n’a été exécutée.**
