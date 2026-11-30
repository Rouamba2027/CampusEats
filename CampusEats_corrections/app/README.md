# CampusEats — application mobile (Flutter)

## Lancer l'application

Depuis le dossier `app/` :

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

- `API_BASE_URL` doit se terminer par `/api`. Sans cette option : `http://10.0.2.2:3000/api` sur l'émulateur Android, `http://localhost:3000/api` ailleurs.
- Sur un téléphone réel, utiliser l'adresse IP de l'ordinateur sur le réseau local ou l'URL de l'API déployée.
- Il faut que l'API tourne (voir `api/README.md` et le README du dépôt).

## Qualité et tests

```bash
dart format .
flutter analyze
flutter test
```

## APK de release

```bash
flutter build apk --release --dart-define=API_BASE_URL=<URL_API>/api
```

Le fichier est généré dans `build/app/outputs/flutter-apk/app-release.apk`.

## Linux (développement)

```bash
flutter run -d linux --dart-define=API_BASE_URL=http://localhost:3000/api
```

## Notifications push

Elles demandent la configuration Firebase décrite dans le README du dépôt (section 13). Sans elle, l'application fonctionne normalement.
