# AfriSmart — Architecture Flutter (frontend)

Document 2/7. Décrit l'organisation du code client `apps/client_flutter/` (monorepo, voir §7), la stack, les conventions par couche et la stratégie multiplateforme. Conforme au Cahier des charges v2.0 §10 et à la structure du projet Flutter existant.

---

## 1. Stack et packages

| Couche | Technologie | Rôle |
|---|---|---|
| UI multiplateforme | Flutter + Dart (stable) | Web, Android, iOS depuis une base commune. |
| Gestion d'état | **Riverpod** (`flutter_riverpod`, `riverpod_annotation` + `riverpod_generator`) | État partagé, dépendances injectées, testabilité. |
| Navigation | **GoRouter** (`go_router`) | Routes déclaratives, redirections auth/rôle, deep links. |
| HTTP | **Dio** (`dio`) | Appels API, intercepteurs (auth, refresh, erreurs, logs). |
| Auth Google | `google_sign_in` | Récupération du jeton d'identité côté client ; validation et création de session côté API. |
| Modèles | **Freezed + json_serializable** (`freezed_annotation`, `json_annotation`) | Modèles immuables, unions d'états, sérialisation. |
| Graphiques | **fl_chart** | Rendement, résultat brut, coût/ha, dépenses par catégorie. |
| Stockage local | `flutter_secure_storage` (tokens et données sensibles) ; `shared_preferences` (préférences non sensibles) ; cache HTTP limité pour le web. | Sécurité par plateforme. |
| i18n | `flutter_localizations` + ARB (`intl`) | fr au lancement, wo/ff en extension. |
| Validation | validateurs dédiés (email/téléphone, mots de passe, unités) | Doublon léger du backend, jamais source de vérité. |
| Tests | `flutter_test`, `mocktail`, `integration_test` | Unitaires, widgets, intégration. |

Règle d'adoption : chaque plugin est vérifié pour sa compatibilité **Web + Android + iOS** avant d'être retenu ; à défaut, implémenter un adaptateur par plateforme avec comportement de repli.

---

## 2. Arborescence (feature-first)

```
apps/client_flutter/
  lib/
    main.dart                    # bootstrap : ProviderScope, runApp
    app/
      app.dart                   # MaterialApp.router, ThemeMode, locale
      router/
        app_router.dart          # GoRouter : routes, guards, redirections
        routes.dart              # constantes de noms de routes
      theme/
        tokens.dart              # design tokens (palette, espacements, rayons)
        app_theme.dart           # ThemeData light (+ dark ultérieur)
      l10n/
        app_fr.arb               # base française
        app_wo.arb / app_ff.arb  # extension (désactivées tant que non validées)
    core/
      network/
        dio_client.dart          # instance Dio, base URL, timeouts
        auth_interceptor.dart    # injection Bearer + refresh silencieux
        error_interceptor.dart   # mapping erreurs API -> AppException
        retry_interceptor.dart   # reprises réseau bornées (idempotents)
      storage/
        secure_storage.dart      # tokens, données sensibles
        local_cache.dart         # cache lecture seule, TTL courts
      errors/
        app_exception.dart       # hiérarchie : réseau, auth, validation, serveur
      config/
        app_config.dart          # env : baseUrl, flags (OAuth, identification photo)
      utils/
        formatters.dart          # FCFA, dates, unités par locale
        validators.dart          # validations UI uniquement
      permissions/
        platform_capabilities.dart  # caméra, géoloc, notifs par plateforme
    shared/
      widgets/                   # AfButton, AfTextField, AfCard, AfKpiCard,
                                 # AfTabs, AfChip, AfDataTable, AfTimeline,
                                 # AfSearchBar, AfChart, AfBadgeStatus,
                                 # AfEmptyState, AfErrorState, AfLoading,
                                 # AfConfirmDialog
      models/                    # modèles transverses : User, Role, Notification,
                                 # Page<T> (pagination), Unit, Money
    features/
      auth/
        data/                    # AuthApi (dio), AuthRepository, DTO
        domain/                  # entités User, Session ; cas d'usage
        presentation/            # login_page, register_page, forgot_password,
                                 # onboarding_langue
      dashboard/
        presentation/            # dashboard_page, kpi_grid, recent_activity,
                                 # tip_of_day
      agriculture/
        farms/        { data, domain, presentation }
        plots/        { data, domain, presentation }
        campaigns/    { data, domain, presentation }
        crops/        { data, domain, presentation }
        activities/   { data, domain, presentation }
        finances/     { data, domain, presentation }
        inventory/    { data, domain, presentation }
        irrigation/   { data, domain, presentation }
        analytics/    { data, domain, presentation }   # charts fl_chart
      health/
        diseases/     { data, domain, presentation }
        prevention/   { data, domain, presentation }
        nutrition/    { data, domain, presentation }
        personal/     { data, domain, presentation }   # suivi facultatif+consentement
      botanique/
        plants/       { data, domain, presentation }
        identification/{ data, domain, presentation }  # photo indicative
        preparations/ { data, domain, presentation }
        warnings/     { data, domain, presentation }
      ai_assistant/
        data/                    # chat API (streaming), conversations
        domain/                  # Message, Domain enum, Citation
        presentation/            # chat_page, domain_selector, citation_chip
      notifications/
        { data, domain, presentation }
      profile/
        { data, domain, presentation }                 # infos, préférences, sécurité
      admin/
        users/        { data, domain, presentation }
        content/      { data, domain, presentation }   # workflow éditorial, sources
        stats/        { data, domain, presentation }
        settings/     { data, domain, presentation }
  test/                            # miroir de lib/
  integration_test/                # parcours essentiels web + mobile
```

Conventions : chaque feature est autonome (data/domain/presentation) ; interdiction d'importer la `presentation` d'une autre feature (passer par `domain` ou `shared`) ; pas d'abstraction prématurée (pas de repository générique réflexif).

---

## 3. Couches et règles par feature

### 3.1 `domain/`
- Entités **immuables Freezed** (ex. `Farm`, `Plot`, `Campaign`, `Activity`, `Expense`) : identités métier, pas de code HTTP ni de widgets.
- Les **indicateurs ne sont jamais calculés ici** : ils arrivent du backend (`AnalyticsSummary`). Le client ne fait que les afficher et formater (unités/devise).
- Cas d'usage simples (ex. `CreateActivity`) si la logique d'orchestration dépasse un simple appel.

### 3.2 `data/`
- `*_api.dart` : endpoints Dio typés (retourne des DTO json_serializable).
- `*_repository.dart` : DTO → entités domain, gestion de pagination (`Page<T>` : `items`, `page`, `pageSize`, `total`), mappage des erreurs vers `AppException`.
- Aucune logique métier sensible ; les règles (statuts autorisés, cohérences de superficies, calculs) appartiennent au backend.

### 3.3 `application/` (état — Riverpod)
- Un `Notifier`/`AsyncNotifier` par écran ou flux (ex. `FarmsListController`, `ActivityFormController`).
- Modèles d'état Freezed : `loading / data / empty / error(retry)` conformes aux états UI standard.
- Familles de providers pour les filtres (onglet, catégorie, période) ; `refresh()` pour le pull-to-refresh.
- Brouillons de formulaires : persistance locale (secure storage ou préférences) + restauration à la reprise.

### 3.4 `presentation/`
- Widgets sans logique : consomment les providers, émettent des intentions.
- Séparation **composant métier / disposition** : `FarmCard` est indépendante de la taille d'écran ; la page choisit la grille (LayoutBuilder + breakpoints compact/moyen/étendu).
- Chaque liste implémente les 4 états (chargement, vide, erreur, succès) ; chaque suppression passe par `AfConfirmDialog`.

---

## 4. Navigation (GoRouter)

```
/                          -> Landing publique (visiteur)
/login  /register  /forgot-password
/onboarding                # langue + préférences (1re connexion)
/app/...                   # shell authentifié
   /app/dashboard
   /app/agriculture            (tabs: farms | campaigns | activities | finances)
      /app/agriculture/farms/:id      (tabs: plots | campaigns | finances | history)
      /app/agriculture/inventory
      /app/agriculture/irrigation
      /app/agriculture/analytics/campaigns/:id
   /app/health                 (tabs: diseases | prevention | nutrition)
      /app/health/diseases/:slug
   /app/botanique              (tabs: plants | usages | preparations | precautions)
      /app/botanique/plants/:id
      /app/botanique/identify
   /app/assistant              (chat, domain selector)
   /app/notifications
   /app/profile                (tabs: informations | preferences | security)
   /app/admin                  (guard rôle admin ; tabs: users | contents | stats | settings)
```

- **Redirections** : utilisateur non connecté vers `/login` (sauf routes publiques) ; onboarding non complété vers `/onboarding` ; `/app/admin` réservé au rôle Administrateur.
- Shell responsive : un seul `ShellRoute` qui rend soit la sidebar desktop, soit la bottom navigation mobile — les routes enfants restent identiques.
- Deep links : ouverture directe d'une fiche (plante, maladie) ; sur mobile, traitement des liens de notification.

---

## 5. Réseau (Dio)

- `baseUrl` depuis `AppConfig` (aucune URL en dur).
- **AuthInterceptor** : ajoute `Authorization: Bearer <access>` ; sur 401, tente un refresh unique via un lock (une seule requête de refresh concurrente), déconnecte si échec.
- Google OAuth : définir `GOOGLE_OAUTH_CLIENT_ID` au build (ID client Web); le bouton reste masqué sans cette configuration. Le Web utilise le bouton Google Identity Services du plugin pour obtenir un ID token. Autoriser les origines exactes du frontend (et `http://localhost:7357` en développement) dans Google Cloud Console. Sur Android, déclarer aussi l'identifiant d'application et l'empreinte SHA-1 dans Google Cloud Console.
- **ErrorInterceptor** : mapping des réponses d'erreur structurées (voir docs/api) vers `AppException` typée avec code stable (`VALIDATION`, `AUTH`, `FORBIDDEN`, `RATE_LIMITED`, `SERVER`, `NETWORK`).
- **RetryInterceptor** : retries bornés et uniquement sur méthodes idempotentes (GET) et erreurs réseau.
- Timeouts : connect 10 s, receive 30 s ; streaming SSE/chunked pour le chat IA (voir docs/architecture/ia-rag.md).
- Logs réseau sans contenu de santé ni token (masquage des en-têtes `Authorization`).

---

## 6. Thème et design tokens

- `tokens.dart` porte les valeurs du design system (docs/specifications/produit-ux-ui.md §3) : couleurs (`brandPrimary #1E8A4C`, `brandDark #0E362A`, accents santé/botanique/IA/warning, surfaces, textes), espacements (4/8/16/24/32), rayons (12/16/20/pill), ombres.
- `app_theme.dart` construit le `ThemeData` (Inter, textTheme à 5 niveaux, `ElevatedButton` pill, `InputDecoration` avec icônes, `ChipTheme`, `DataTableTheme`).
- Mode sombre : non exigé au MVP ; tokens organisés pour l'ajouter sans refactor.

---

## 7. Organisation du dépôt (monorepo)

```
afri-smart/
  apps/
    client_flutter/        # ce document
  backend/                 # voir docs/architecture/backend-fastapi.md
  docs/                    # conception (ces documents)
  infrastructure/
    docker/                # compose dev/prod
  README.md
```

Le projet Flutter existant à la racine (`lib/`, `pubspec.yaml`, plateformes android/ios/web…) est replacé dans `apps/client_flutter/` lors du passage au monorepo ; jusqu'à cette migration, la racine sert de client Flutter (même arborescence `lib/`).

---

## 8. Stratégie multiplateforme

| Sujet | Web | Android/iOS |
|---|---|---|
| Rendu | CanvasKit par défaut ; mesure des performances, bascule HTML si besoin. | Impeller/Skia natif. |
| Stockage | Cache limité et sécurisé ; rien de sensible hors secure storage compatible. | flutter_secure_storage (Keystore/Keychain). |
| Caméra/galerie | `file_picker`/input navigateur, permissions navigateur. | `image_picker` natif, permissions manifest/Info.plist. |
| Géolocalisation | `geolocator` web, consentement explicite. | `geolocator` natif + justification UI. |
| Notifications | Web Push si navigateur compatible. | `flutter_local_notifications` (locales) ; push en extension. |
| Fichiers/export | Téléchargement navigateur (Blob). | Partage natif (`share_plus`), dossier app. |
| Deep links | Router web. | App Links / Universal Links. |

Chaque fonction sensible au contexte est encapsulée dans `core/permissions/platform_capabilities.dart` : l'UI demande la capacité, l'adaptateur renvoie disponible/indisponible/permission-refusée avec message et repli.

---

## 9. Qualité et tests

- **Unitaires** : repositories (mock Dio), mappers, formatters (FCFA, dates), validators ; Riverpod avec `ProviderContainer`.
- **Widgets** : chaque composant `Af*` ; écrans en 4 états ; layouts compact/étendu via `Tester` avec tailles forcées.
- **Intégration** : parcours essentiels (connexion → création exploitation → activité → dépense → indicateur affiché ; consultation fiche santé ; question IA avec source ; identification photo avec avertissement).
- **Règles d'analyse** : `analysis_options.yaml` strict ; CI exécute `flutter analyze`, `flutter test`, `flutter test integration_test` sur web + un émulateur/paramétrage mobile.
- **Critères de recette Flutter** (extraits du cahier des charges §15) : parcours fonctionnels sur Web/Android/iOS, mises en page adaptées, replis caméra/fichiers/notifications/géoloc testés.
