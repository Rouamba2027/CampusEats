# CampusEats --- Application mobile de précommande à la cantine universitaire

> **Bien manger, mieux étudier !**

## 1. Présentation du projet

CampusEats est une application mobile de précommande de repas destinée
aux étudiants et au personnel d'une cantine universitaire.

Elle permet aux étudiants de consulter le menu, de sélectionner des
plats, de choisir un créneau de retrait et de suivre l'état de leurs
commandes. Le projet vise à simplifier la gestion des commandes et à
réduire les files d'attente à la cantine.

**Statut :** Projet en cours de développement\
**Version cible :** 1.0.0

## 2. Fonctionnalités prévues

### Espace étudiant

-   Création de compte et connexion.
-   Consultation du menu et des détails des plats.
-   Ajout de plusieurs plats au panier et modification des quantités.
-   Calcul du montant total en FCFA.
-   Choix d'un créneau de retrait disponible.
-   Confirmation et suivi d'une commande.
-   Consultation de l'historique des commandes.
-   Annulation d'une commande avant la date limite autorisée.
-   Notification lorsque la commande est prête.

### Espace personnel de la cantine

-   Connexion à l'espace personnel.
-   Consultation des commandes, notamment par créneau.
-   Consultation des détails d'une commande.
-   Mise à jour du statut d'une commande : **Reçue**, **En
    préparation**, **Prête** ou **Récupérée**.

### Espace administrateur

-   Gestion des menus et des plats.
-   Gestion des créneaux et de leur capacité.
-   Gestion du personnel.

## 3. Technologies prévues

  -----------------------------------------------------------------------
  Partie                              Technologies
  ----------------------------------- -----------------------------------
  Application mobile                  Flutter, Dart

  Gestion des états                   BLoC / Cubit

  Architecture mobile                 Clean Architecture

  Backend                             Node.js 24, Express 5

  API                                 REST

  Base de données                     MongoDB, Mongoose

  Authentification                    JWT

  Notifications                       Firebase Cloud Messaging (FCM)

  Tests et qualité                    Tests backend, tests Flutter et
                                      tests d'intégration

  Intégration continue                GitHub Actions

  Gestion du code                     Git et GitHub

  Vérification des API                Postman
  -----------------------------------------------------------------------

## 4. Organisation du dépôt

``` text
CampusEats/
├── api/                  # Backend Node.js / Express
├── app/                  # Application mobile Flutter
├── tests/                # Tests communs et tests d'intégration
├── docs/                 # Documentation du projet
├── screenshots/          # Captures d'écran de l'application
├── .github/
│   └── workflows/        # Workflows GitHub Actions
└── README.md             # Présentation du projet
```

Les tests propres au backend et à Flutter peuvent également être
conservés près du code qu'ils vérifient, dans `api/` et `app/`.

## 5. Équipe et responsabilités

  -----------------------------------------------------------------------
  Membre                              Responsabilités principales
  ----------------------------------- -----------------------------------
  Mélikatou                           Coordination générale, suivi du
                                      dépôt GitHub et intégration du
                                      projet

  Firmin                              Backend, base de données MongoDB et
                                      sécurité de l'API

  Ulrich                              Application mobile Flutter, écrans
                                      et navigation

  Ornella                             Tests, assurance qualité et
                                      intégration continue

  Alima                              Maquette ui/ux et documentation design
  -----------------------------------------------------------------------

## 6. Prérequis

Les outils prévus pour le développement sont : - Node.js 24. - Flutter
SDK et Dart SDK. - MongoDB. - Git. - Visual Studio Code ou un éditeur
équivalent. - Android Studio ou un émulateur Android. - Postman pour
tester l'API.

## 7. Installation et exécution

Les commandes ci-dessous sont indicatives et seront confirmées avec les
scripts et la configuration réellement fournis par l'équipe.

### Récupérer le dépôt

``` bash
git clone <URL_DU_DEPOT_GITHUB>
cd CampusEats
```

### Backend

``` bash
cd api
npm install
```

Créer un fichier `.env` à partir du modèle `.env.example` lorsqu'il sera
disponible, puis renseigner les variables nécessaires (connexion
MongoDB, secret JWT et autres paramètres).

Pour démarrer le serveur, utiliser le script défini dans le
`package.json` du backend. Par exemple, si le script `dev` est configuré
:

``` bash
npm run dev
```

### Application Flutter

Depuis la racine du dépôt :

``` bash
cd app
flutter pub get
flutter run
```

La configuration de l'adresse de l'API sera ajoutée lorsque l'URL et les
paramètres du backend seront disponibles.

## 8. API

Les endpoints définitifs seront ajoutés lorsque le backend sera
implémenté et validé.

  ------------------------------------------------------------------------
  Fonctionnalité    Méthode           Endpoint          Description
  ----------------- ----------------- ----------------- ------------------
  Inscription       À documenter      À documenter      Création d'un
                                                        compte

  Connexion         À documenter      À documenter      Authentification

  Menus et plats    À documenter      À documenter      Consultation des
                                                        menus et des plats

  Commandes         À documenter      À documenter      Création et
                                                        consultation des
                                                        commandes

  Créneaux          À documenter      À documenter      Consultation des
                                                        créneaux
                                                        disponibles

  Statuts           À documenter      À documenter      Mise à jour du
                                                        statut d'une
                                                        commande
  ------------------------------------------------------------------------

## 9. Comptes de démonstration

Les comptes de démonstration seront renseignés lorsque la base de
données et les données de test seront configurées.

  Rôle             Identifiant   Mot de passe
  ---------------- ------------- --------------
  Étudiant         À venir       À venir
  Personnel        À venir       À venir
  Administrateur   À venir       À venir

**Sécurité :** ne jamais publier de mots de passe personnels, de secrets
JWT ou de véritables valeurs de fichier `.env` dans ce dépôt.

## 10. Tests et intégration continue

Le projet prévoit : - Des tests automatisés du backend. - Des tests
Flutter, notamment des tests des BLoC/Cubit. - Des tests d'intégration
entre l'application et l'API. - Des vérifications des règles métier, des
rôles et des autorisations. - Une automatisation des vérifications avec
GitHub Actions lors des Pull Requests.

Les commandes de test et le statut du workflow seront ajoutés après leur
configuration.

## 11. Déploiement et ressources

  Ressource                                Adresse / état
  ---------------------------------------- ------------------------
  Dépôt GitHub                             URL du dépôt à ajouter
  API déployée                             À venir
  Documentation de l'API                   À venir
  Application Android (APK / App Bundle)   À venir
  Release `v1.0.0`                         À venir
  Vidéo de démonstration                   À venir

## 12. État actuel et éléments à compléter

CampusEats est actuellement en cours de développement. Les éléments
suivants seront renseignés au fur et à mesure de leur disponibilité : -
URL de l'API déployée. - Documentation et liste définitive des
endpoints. - Commandes exactes d'installation et d'exécution. - Comptes
de démonstration. - Résultats des tests et état de l'intégration
continue. - Fichier APK ou App Bundle et Release `v1.0.0`. - Vidéo de
démonstration.

------------------------------------------------------------------------

**CampusEats --- Bien manger, mieux étudier !**
