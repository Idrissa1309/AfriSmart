# Recette multiplateforme AfriSmart

## Outils de CI

- Backend : tests, couverture et smoke `/health`.
- Flutter : `flutter analyze`, `flutter test --coverage`, Web, Android APK et build iOS sans signature.
- Artefacts : Web, APK, Runner iOS et couverture Flutter.
- iOS nécessite ensuite une archive/signature Apple sur les comptes de distribution.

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

## Sécurité opérationnelle

- `X-Request-Id` présent sur les réponses.
- Les logs ne contiennent ni contenu santé, ni titre de fiche, ni texte libre.
- Les publications, rôles, exports et suppressions produisent une entrée `AuditLog`.

## Rapport de recette

Pour chaque plateforme : version, appareil/navigateur, date, parcours réussi/échoué,
captures, défaut, gravité et ticket éventuel. Une recette est conforme si les parcours
essentiels passent ou si les écarts sont acceptés explicitement.
