# AfriSmart — client Flutter

## Prérequis

- Flutter SDK compatible avec `environment.sdk` déclaré dans `pubspec.yaml`.
- Une API FastAPI atteignable depuis l'environnement testé.
- Pour Android : SDK Android configuré.

## Configuration API

Le build utilise `AFRISMART_API_URL` avec une valeur locale de développement par défaut.

```powershell
flutter run -d chrome --dart-define=AFRISMART_API_URL=http://localhost:8000/api/v1
flutter run -d windows --dart-define=AFRISMART_API_URL=http://localhost:8000/api/v1
```

Pour un build public, renseigner explicitement une URL HTTPS de l'API :

```powershell
flutter build web --release --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1
flutter build apk --release --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1
```

Ne jamais utiliser `https://api.example.invalid` pour un déploiement réel.

## Analyse et tests

```powershell
flutter pub get
flutter analyze
flutter test
flutter test --dart-define=AFRISMART_API_URL=https://api.example.invalid/api/v1
```

## Plateformes

- Web : `flutter build web`.
- Android : `flutter build apk` ou `flutter build appbundle`.
- iOS : validation possible uniquement depuis un environnement macOS/Xcode.
- Linux, macOS et Windows : présents comme dossiers de développement, mais hors cibles MVP livrées tant qu'ils n'ont pas été testés sur les environnements concernés.

## Comptes et données

- Utiliser uniquement des comptes de recette.
- Ne placer aucune donnée personnelle, clé OAuth, secret Render ou texte santé réel dans les variables de build ou les artefacts.
- Google OAuth nécessite la configuration décrite dans `CONFIGURATION_MANUELLE.md` à la racine du dépôt.
