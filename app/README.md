# CampusEats

## Lancer l’application sur Linux

Depuis le dossier `app/` :

```bash
flutter pub get
flutter run -d linux
```

Pour générer une version compilée :

```bash
flutter build linux
```

Le binaire et les fichiers nécessaires sont générés dans
`build/linux/x64/release/bundle/`. Vérifie les prérequis natifs avec
`flutter doctor -v` si la compilation échoue.
