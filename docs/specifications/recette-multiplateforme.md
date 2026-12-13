# Recette multiplateforme AfriSmart

## Outils de CI

- Backend : tests, couverture et smoke `/health`.
- Le workflow principal Flutter : `flutter analyze`, `flutter test --coverage`, Web et Android APK.
- Le workflow manuel `Build iOS non signé` compile l’app iOS sur macOS avec une URL d’API HTTPS fournie au lancement.
- Artefacts du workflow principal : Web, APK et couverture Flutter. Le workflow iOS publie `Runner.app`.
- `Runner.app` est non signé et ne peut pas être installé sur un iPhone. Un IPA installable nécessite une signature Apple et un compte Apple Developer.

## Parcours obligatoires

| Parcours | Web | Android | iOS |
|---|---|---|---|
| Inscription, connexion, restauration de session et déconnexion | À valider | À valider | À valider |
| Dashboard : KPI, activités récentes, notifications | À valider | À valider | À valider |
| Exploitations, parcelles, campagnes, plantations, activités | À valider | À valider | À valider |
| Santé : catalogue, fiche, consentement, notes et mesures | À valider | À valider | À valider |
| Botanique : catalogue, filtres, détail et précautions | À valider | À valider | À valider |
| Assistant IA : chat SSE, historique, continuité et garde-fous | À valider | À valider | À valider |
| Profil, préférences, export/suppression et administration | À valider | À valider | À valider |

## Responsive

- Sidebar desktop et bottom navigation mobile.
- Aucun débordement à 520×481.
- Modales et bottom sheets utilisables au clavier/tactile.
- Refresh silencieux après rotation des tokens.

## Checklist accessibilité minimale

À exécuter sur au moins un navigateur desktop, une fenêtre étroite et un appareil Android :

- Navigation au clavier : focus visible, ordre logique, boutons accessibles avec Entrée/Espace.
- Lecteur d'écran : libellés des champs, titres de page, actions et états chargement/erreur annoncés.
- Contraste : texte principal, boutons primaires, erreurs et états désactivés lisibles.
- Responsive : aucun chevauchement à 520×481 et aucune action critique hors écran.
- États : chargement, erreur, vide et reprise sont distingués sans masquer l'erreur serveur.

Cette checklist reste une recette manuelle jusqu'à l'exécution documentée sur un navigateur/appareil réel.

## Sécurité opérationnelle

- `X-Request-Id` présent sur les réponses.
- Les logs ne contiennent ni contenu santé, ni titre de fiche, ni texte libre.
- Les publications, rôles, exports et suppressions produisent une entrée `AuditLog`.

## Rapport de recette

Pour chaque plateforme : version, appareil/navigateur, date, parcours réussi/échoué,
captures, défaut, gravité et ticket éventuel. Une recette est conforme si les parcours
essentiels passent ou si les écarts sont acceptés explicitement.
