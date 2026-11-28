# CampusEats — Application mobile de précommande à la cantine universitaire

> **Bien manger, mieux étudier !**

CampusEats permet aux étudiants de commander leur repas à l'avance et de choisir un créneau de retrait, afin de réduire les files d'attente à la cantine. Le personnel reçoit les commandes et met à jour leur statut ; l'administrateur gère les menus, les plats, les créneaux et le personnel.

**Version cible :** `1.0.0`

---

## Sommaire

1. [Équipe et rôles](#1-équipe-et-rôles)
2. [Liens](#2-liens)
3. [Fonctionnalités](#3-fonctionnalités)
4. [Technologies](#4-technologies)
5. [Organisation du dépôt](#5-organisation-du-dépôt)
6. [Prérequis](#6-prérequis)
7. [Lancer le projet en local](#7-lancer-le-projet-en-local)
8. [Variables d'environnement](#8-variables-denvironnement)
9. [API — tableau des endpoints](#9-api--tableau-des-endpoints)
10. [Comptes de démonstration](#10-comptes-de-démonstration)
11. [Tests et intégration continue](#11-tests-et-intégration-continue)
12. [Sécurité](#12-sécurité)
13. [Fonctionnalité avancée](#13-fonctionnalité-avancée)
14. [Limites connues](#14-limites-connues)

---

## 1. Équipe et rôles

| Membre | Responsabilités principales |
|---|---|
| **Mélikatou** (chef d'équipe) | Coordination générale, suivi du dépôt GitHub et intégration du projet |
| **Firmin** | Backend, base de données MongoDB et sécurité de l'API |
| **Ulrich** | Application mobile Flutter, écrans et navigation |
| **Ornella** | Tests, assurance qualité, intégration continue et génération de l'APK |
| **Alima** | Maquettes UI/UX et documentation design |

Les fiches de responsabilités détaillées de chaque membre sont dans `docs/responsabilites/`.

## 2. Liens

| Ressource | Adresse |
|---|---|
| Dépôt GitHub | https://github.com/Rouamba2027/CampusEats |
| API déployée (HTTPS) | ⚠️ _URL à ajouter_ |
| Documentation de l'API | Section 9 de ce fichier + collection Postman : `docs/postman/` |
| Application Android (APK) — release `v1.0.0` | ⚠️ _lien de la release GitHub à ajouter_ |
| Vidéo de démonstration (3 min max) | ⚠️ _lien à ajouter_ |
| Document de conception | `docs/design.pdf` |
| Rapport final | `docs/report.pdf` |
| Diapositives de soutenance | `docs/slides.pdf` |

## 3. Fonctionnalités

### Espace étudiant
- Création de compte et connexion.
- Consultation du menu et des détails des plats ; plats favoris ; recherche d'un plat par son nom.
- Ajout de plusieurs plats au panier et modification des quantités.
- Calcul du montant total en FCFA (recalculé côté serveur).
- Choix d'un créneau de retrait disponible.
- Confirmation et suivi d'une commande.
- Historique des commandes.
- Annulation d'une commande jusqu'à **1 heure avant le début du créneau**.
- Notification push lorsque la commande est prête (voir section 13).

### Espace personnel de la cantine
- Connexion à l'espace personnel (par identifiant ou e-mail).
- Consultation des commandes, filtrables par statut et **par créneau**.
- Consultation des détails d'une commande (étudiant, plats, créneau).
- Mise à jour du statut : **Reçue → En préparation → Prête → Récupérée**.

### Espace administrateur
- Gestion des menus (création, publication) et des plats (création, modification).
- Gestion des créneaux et de leur capacité (création, fermeture).
- Gestion du personnel (liste, ajout) et statistiques du jour.

### Règles métier appliquées côté serveur
- **Capacité d'un créneau :** la place est réservée par une opération atomique (`findOneAndUpdate` avec condition `reserved < capacity`), donc deux commandes simultanées ne peuvent pas dépasser la capacité. Si l'enregistrement de la commande échoue, la place est libérée.
- Le **total** de la commande est calculé par le serveur à partir des prix des plats.
- Un étudiant ne peut lister et annuler que **ses propres** commandes.
- Seuls le personnel et l'administrateur changent les statuts, selon des transitions autorisées :

| Statut actuel | Statuts suivants autorisés |
|---|---|
| `received` | `preparing`, `cancelled` |
| `preparing` | `ready`, `cancelled` |
| `ready` | `collected` |
| `collected`, `cancelled` | aucun |

- Une annulation (par l'étudiant ou le personnel) libère la place du créneau.
- Quand une commande passe à « Prête », une notification push est envoyée à l'étudiant (voir section 13).
- Les menus non publiés ne sont jamais visibles par un visiteur ni par un étudiant.
- La route d'inscription crée toujours un compte `student` : il n'existe pas de route publique pour devenir administrateur ou personnel.

## 4. Technologies

| Partie | Technologies |
|---|---|
| Application mobile | Flutter, Dart |
| Gestion des états | BLoC / Cubit (`flutter_bloc`) |
| Architecture mobile | Clean Architecture, organisation par fonctionnalité (`data` / `domain` / `presentation`) |
| Réseau et navigation | `dio`, `go_router`, `flutter_secure_storage` |
| Backend | Node.js 24, Express 5 |
| API | REST (JSON) |
| Base de données | MongoDB, Mongoose |
| Authentification | JWT à durée courte + jeton de rafraîchissement avec rotation, mots de passe hachés avec bcrypt |
| Sécurité HTTP | `helmet`, `cors`, `express-rate-limit` |
| Notifications | Firebase Cloud Messaging (FCM) côté app, `firebase-admin` côté API |
| Tests | `node:test` (API : tests unitaires et tests d'intégration sur une vraie base), `flutter_test`, `bloc_test`, `mocktail` (app) |
| Intégration continue | GitHub Actions |
| Vérification des API | Postman |

## 5. Organisation du dépôt

```text
CampusEats/
├── api/                      # Backend Node.js / Express
│   ├── src/
│   │   ├── app.js, server.js
│   │   ├── config/           # connexion MongoDB, chargement de l'environnement
│   │   ├── routes/           # une route par ressource
│   │   ├── controllers/
│   │   ├── modules/          # services métier (auth, dishes, menus, orders, timeSlots)
│   │   ├── models/           # User, Dish, Menu, TimeSlot, Order, RefreshToken
│   │   ├── middlewares/      # authentification, rôles, limitation de débit, erreurs
│   │   ├── test-support/     # outils partagés par les tests
│   │   └── seed.js           # données de démonstration
│   ├── test/integration/     # tests d'intégration (vraie base MongoDB)
│   ├── compose.yaml          # MongoDB de développement (Docker)
│   ├── compose.production.yaml
│   └── .env.example
├── app/                      # Application mobile Flutter
│   ├── lib/core/             # configuration, réseau, routage, thème, stockage sécurisé
│   ├── lib/features/         # auth, menu, cart_and_slots, orders, staff, notifications
│   └── test/
├── docs/
│   ├── postman/              # collection et environnement Postman (sans secret)
│   ├── responsabilites/      # fiches de responsabilités
│   └── screenshots/          # captures d'écran
├── .github/workflows/ci.yml  # pipeline d'intégration continue
└── README.md
```

## 6. Prérequis

- Node.js 24
- Flutter SDK (version stable) et Dart SDK
- MongoDB : instance locale via Docker (`api/compose.yaml`) **ou** cluster MongoDB Atlas
- Git
- Visual Studio Code (ou éditeur équivalent)
- Android Studio ou un émulateur Android (ou un téléphone Android réel)
- Postman pour tester l'API

## 7. Lancer le projet en local

### 7.1 Récupérer le dépôt

```bash
git clone https://github.com/Rouamba2027/CampusEats.git
cd CampusEats
```

### 7.2 Backend

```bash
cd api
npm install
cp .env.example .env        # puis adapter les valeurs (voir section 8)
docker compose up -d        # MongoDB de développement sur 127.0.0.1:27019
npm run seed                # une seule fois : crée les comptes et données de démonstration
npm run dev                 # API sur http://localhost:3000
```

Vérifier que l'API répond : `GET http://localhost:3000/health` → `200`.

> ⚠️ `npm run seed` **efface** les utilisateurs, plats, menus et créneaux existants avant de les recréer. Ne jamais le lancer sur une base contenant des données à conserver.

Scripts disponibles dans `api/package.json` : `npm run dev`, `npm start` (serveur), `npm run seed`, `npm test` et `npm run test:integration`.

Si vous utilisez MongoDB Atlas plutôt que Docker, mettez votre URI Atlas dans `MONGO_URI` (voir section 8).

### 7.3 Application Flutter

```bash
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

Sans Firebase configuré (section 13), l'application fonctionne normalement : seules les notifications push sont désactivées.

- `API_BASE_URL` doit se terminer par `/api`. Sans cette option, l'application utilise `http://10.0.2.2:3000/api` sur l'émulateur Android et `http://localhost:3000/api` ailleurs.
- Sur un **téléphone réel**, utilisez l'adresse IP de votre ordinateur sur le réseau local (ex. `http://192.168.1.20:3000/api`) ou l'URL de l'API déployée.

### 7.4 Générer l'APK de release

```bash
cd app
flutter build apk --release --dart-define=API_BASE_URL=<URL_API_DEPLOYEE>/api
```

Le fichier est généré dans `app/build/app/outputs/flutter-apk/app-release.apk`.

## 8. Variables d'environnement

Créer `api/.env` à partir de `api/.env.example`. **Ne jamais committer `.env`** (il est ignoré par `.gitignore`).

| Variable | Rôle | Exemple (développement) |
|---|---|---|
| `PORT` | Port d'écoute de l'API | `3000` |
| `MONGO_URI` | Chaîne de connexion MongoDB (Docker local ou Atlas) | `mongodb://127.0.0.1:27019/campuseats_dev` |
| `jwt_SECRET` | Clé secrète de signature des jetons JWT | _valeur longue et aléatoire_ |
| `jwt_EXPIRE_IN` | Durée de validité du jeton d'accès (court ; l'application le renouvelle seule) | `15m` |
| `REFRESH_TOKEN_DAYS` | Durée de vie du jeton de rafraîchissement, en jours | `30` |
| `CLIENT_URL` | Origine autorisée par CORS (jamais `*` en production) | `http://localhost:5173` |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | _(optionnel)_ JSON du compte de service Firebase sur une ligne, pour envoyer les notifications | — |
| `MONGO_URI_TEST` | _(tests d'intégration uniquement)_ base **jetable**, vidée à chaque test | `mongodb://127.0.0.1:27019/campuseats_test` |

> Les noms `jwt_SECRET` et `jwt_EXPIRE_IN` s'écrivent avec `jwt_` en minuscules, tels que lus par le code.

Générer une clé secrète JWT :

```bash
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
```

Pour la production, `api/production.env.example` et `api/compose.production.yaml` fournissent un modèle (compte MongoDB dédié avec le seul rôle `readWrite`). Le détail est dans `api/README.md`.

## 9. API — tableau des endpoints

Toutes les routes sont préfixées par `/api`, sauf `/health`. Les requêtes protégées demandent l'en-tête `Authorization: Bearer <token>`.

**Format des réponses**
- Succès : `{ "success": true, "data": ... }`
- Liste : `{ "success": true, "data": [...], "meta": { "page", "limit", "total", "totalPages" } }`
- Erreur : `{ "success": false, "message": "..." }`

**Pagination :** toutes les listes acceptent `?page=` (défaut 1) et `?limit=` (défaut 50, **maximum 100**).

**Codes d'erreur courants :** `400` données invalides · `401` non authentifié · `403` rôle insuffisant · `404` ressource introuvable · `409` conflit (doublon, créneau complet, transition interdite) · `429` trop de tentatives.

| Fonction | Méthode | Chemin | Rôle requis | Succès | Erreurs principales |
|---|---|---|---|---|---|
| Santé | GET | `/health` | Public | 200 | — |
| Inscription | POST | `/api/auth/register` | Public | 201 | 400, 409, 429 |
| Connexion | POST | `/api/auth/login` | Public | 200 (`user`, `token`, `refreshToken`) | 400, 401, 429 |
| Renouveler la session (rotation du jeton) | POST | `/api/auth/refresh` | Public (jeton de rafraîchissement) | 200 | 400, 401, 429 |
| Déconnexion (révoque la session) | POST | `/api/auth/logout` | Public (jeton de rafraîchissement) | 200 | 400 |
| Profil connecté | GET | `/api/auth/me` | Connecté | 200 | 401, 404 |
| Enregistrer le jeton de notification de l'appareil | POST | `/api/auth/fcm-token` | Connecté | 200 | 400, 401 |
| Retirer le jeton de notification | DELETE | `/api/auth/fcm-token` | Connecté | 200 | 400, 401 |
| Lister les plats disponibles (`?q=`, `?category=`) | GET | `/api/dishes` | Public | 200 | — |
| Créer un plat | POST | `/api/dishes` | Admin | 201 | 401, 403 |
| Modifier un plat | PATCH | `/api/dishes/:id` | Admin | 200 | 401, 403, 404 |
| Mes plats favoris | GET | `/api/dishes/favorites` | Étudiant | 200 | 401, 403 |
| Ajouter un favori | PUT | `/api/dishes/:id/favorite` | Étudiant | 200 | 400, 401, 403, 404 |
| Retirer un favori | DELETE | `/api/dishes/:id/favorite` | Étudiant | 200 | 400, 401, 403 |
| Lister les menus publiés | GET | `/api/menus` (`?from=&to=`) | Public | 200 | — |
| Créer un menu | POST | `/api/menus` | Admin | 201 | 401, 403 |
| Publier / dépublier un menu | PATCH | `/api/menus/:id/publish` | Admin | 200 | 401, 403, 404 |
| Lister les créneaux ouverts et non complets | GET | `/api/timeSlots` (`?date=AAAA-MM-JJ`) | Public | 200 | — |
| Créer un créneau | POST | `/api/timeSlots` | Admin | 201 | 401, 403 |
| Fermer un créneau | PATCH | `/api/timeSlots/:id/close` | Admin | 200 | 401, 403, 404 |
| Passer une commande | POST | `/api/orders` | Étudiant | 201 | 400, 401, 403, 409 (créneau complet ou fermé) |
| Mes commandes | GET | `/api/orders/mine` | Étudiant | 200 | 401, 403 |
| Annuler ma commande | PATCH | `/api/orders/:id/cancel` | Étudiant (propriétaire) | 200 | 400 (non annulable, délai dépassé), 404, 409 |
| Lister les commandes (filtres `?status=` et `?timeSlotId=`) | GET | `/api/orders/staffList` | Personnel, Admin | 200 | 400, 401, 403 |
| Changer le statut d'une commande | PATCH | `/api/orders/:id/status` | Personnel, Admin | 200 | 400, 403, 404, 409 (transition interdite) |
| Statistiques du jour | GET | `/api/admin/stats` | Admin | 200 | 401, 403 |
| Lister le personnel | GET | `/api/admin/staff` | Admin | 200 | 401, 403 |
| Ajouter un membre du personnel | POST | `/api/admin/staff` | Admin | 201 | 400, 403, 409 |

**Corps des requêtes principales**

```jsonc
// POST /api/auth/register
{ "firstName": "Aminata", "lastName": "Ouédraogo", "email": "aminata@example.com",
  "phone": "70000000", "password": "MotDePasse123" }        // mot de passe : 6 caractères minimum

// POST /api/auth/login   (le champ "email" accepte aussi l'identifiant du personnel)
{ "email": "aminata@example.com", "password": "MotDePasse123" }

// POST /api/orders       (le total est calculé par le serveur ; quantité entre 1 et 20)
{ "items": [ { "dishId": "<id>", "quantity": 2 } ], "timeSlotId": "<id>", "note": "Sans piment" }

// POST /api/auth/refresh   et   POST /api/auth/logout
{ "refreshToken": "<jeton reçu à la connexion>" }          // logout accepte aussi "fcmToken"

// PATCH /api/orders/:id/status
{ "status": "preparing" }                                    // preparing | ready | collected | cancelled

// POST /api/timeSlots    (l'heure de début s'écrit HHhMM, ex. 11h30 : utilisée pour le délai d'annulation)
{ "date": "2026-12-01T00:00:00.000Z", "startTime": "11h30", "endTime": "12h00", "capacity": 30 }
```

**Collection Postman :** importer `docs/postman/CampusEats.postman_collection.json` et l'environnement `docs/postman/CampusEats-Local.postman_environment.json` (aucun secret : uniquement les comptes de démonstration), puis lancer la collection dans l'ordre (*Run collection*). Les requêtes enregistrent elles-mêmes les jetons et les identifiants.

## 10. Comptes de démonstration

Créés par `npm run seed` (base de **développement** uniquement) :

| Rôle | Identifiant | Mot de passe |
|---|---|---|
| Étudiant | `amina@campus.edu` | `password123` |
| Personnel | `kone@campus.edu` ou `STAFF001` | `staff123` |
| Administrateur | `admin@campus.edu` ou `ADMIN001` | `admin123` |

Le script crée aussi 10 plats, des menus publiés pour la semaine et des créneaux de retrait de 30 places.

Ces comptes sont **uniquement des comptes de démonstration**. Ne jamais les utiliser en production ni publier de véritables mots de passe, secrets JWT ou fichiers `.env`.

## 11. Tests et intégration continue

**API** (Node.js, lanceur `node:test`) :

```bash
cd api
npm test                    # tests sans base de données
npm run test:integration    # tests sur une vraie base : définir MONGO_URI_TEST (base jetable !)
```

Ce que couvrent les tests :
- **Autorisations** : chaque route protégée répond `401` sans jeton ou avec un jeton falsifié, et `403` pour chaque rôle non autorisé (étudiant, personnel, administrateur).
- **Authentification** : inscription (rôle toujours étudiant), connexion (message identique pour un compte inconnu et un mauvais mot de passe), rotation du jeton de rafraîchissement, détection de rejeu, révocation à la déconnexion.
- **Règles métier** : total calculé par le serveur, réservation atomique d'une place, libération de la place en cas d'échec ou d'annulation, transitions de statut autorisées, délai d'annulation d'une heure, un étudiant ne peut pas toucher la commande d'un autre.
- **Validation et sécurité** : champs inconnus ignorés, format d'heure `HHhMM`, pagination plafonnée, recherche échappée, menus non publiés invisibles pour les visiteurs.
- **Notifications** : envoi « commande prête », suppression des jetons invalides, aucune erreur si Firebase est indisponible ou non configuré.
- **Intégration (vraie base)** : 10 commandes simultanées sur un créneau de 3 places → exactement 3 acceptées ; parcours complet d'une commande ; isolation entre étudiants ; parcours d'authentification complet.

**Application Flutter** :

```bash
cd app
dart format .
flutter analyze
flutter test
```

Tests : modèles (utilisateur, plat, commande), formateur de monnaie, `CartCubit`, page de confirmation de commande, et **renouvellement automatique du jeton** (un seul renouvellement pour plusieurs requêtes simultanées, session effacée si le renouvellement est refusé).

**Tests manuels de l'API :** collection Postman `docs/postman/` (parcours complet et cas d'erreur 400/401/403/404/409).

**Intégration continue** (`.github/workflows/ci.yml`), exécutée à chaque pull request et à chaque push sur `main` :
1. *API* : installation, `npm test`, puis tests d'intégration contre un conteneur MongoDB.
2. *App Flutter* : `dart format` (vérification), `flutter analyze`, `flutter test`.

Statut : [![Tests d'Intégration API](https://github.com/Rouamba2027/CampusEats/actions/workflows/ci.yml/badge.svg)](https://github.com/Rouamba2027/CampusEats/actions/workflows/ci.yml)

## 12. Sécurité

- **Mots de passe :** hachés avec bcrypt (coût 12), jamais renvoyés par l'API ni stockés en clair.
- **Authentification :** jeton d'accès JWT de courte durée (`jwt_EXPIRE_IN`, 15 minutes par défaut) transmis en `Bearer`, et **jeton de rafraîchissement aléatoire** à rotation : à chaque renouvellement l'ancien jeton est révoqué ; seule son empreinte SHA-256 est stockée en base. Un jeton rejoué révoque toutes les sessions de l'utilisateur. La **déconnexion révoque la session** côté serveur. À chaque requête protégée, le serveur vérifie que le compte existe et est actif.
- **Application mobile :** jetons conservés dans un stockage sécurisé (`flutter_secure_storage`) ; renouvellement automatique, sans doublon en cas de requêtes simultanées.
- **Autorisation :** contrôle par rôle (`student`, `staff`, `admin`) sur chaque route sensible, et contrôle au niveau de l'objet : un étudiant n'accède qu'à ses propres commandes. Les menus non publiés ne sont visibles que du personnel et de l'administrateur.
- **Validation :** les champs inconnus sont ignorés (protection contre l'écriture de champs non prévus, ex. `role`, `reserved`) ; format des heures, prix, capacité et quantités vérifiés ; identifiants et textes contrôlés (pas d'injection NoSQL) ; recherche échappée.
- **Limitation de débit :** 60 requêtes par IP et par 15 minutes sur la connexion, l'inscription et le renouvellement (réponse `429`).
- **En-têtes et corps :** `helmet`, CORS limité par `CLIENT_URL`, taille des corps JSON limitée à 100 ko, pagination plafonnée à 100 éléments.
- **Messages d'erreur :** format unique ; un compte inconnu et un mauvais mot de passe renvoient le même message (`Identifiants invalides.`).
- **Rôles :** l'inscription publique crée toujours un compte étudiant ; les comptes personnel et administrateur sont créés par un administrateur ou par le script de démonstration.
- **Secrets :** configuration par variables d'environnement ; `.env` et les comptes de service Firebase sont ignorés par Git ; seuls des modèles `.env.example` sont versionnés.

### Correspondance avec les risques OWASP API Security

| Risque OWASP API | Défense dans CampusEats |
|---|---|
| API1 — Autorisation défaillante au niveau de l'objet | Recherche des commandes toujours filtrée par l'identifiant de l'étudiant connecté (test dédié) |
| API2 — Authentification défaillante | bcrypt, jeton court, rotation et révocation des jetons de rafraîchissement, limitation de débit, message d'erreur générique |
| API3 — Exposition excessive de propriétés / écriture non prévue | Liste blanche des champs acceptés ; le mot de passe n'est jamais renvoyé ; rôle forcé à `student` à l'inscription |
| API4 — Consommation de ressources non limitée | Limitation de débit, corps limité à 100 ko, pagination plafonnée |
| API5 — Autorisation défaillante au niveau de la fonction | Middleware de rôles sur chaque route sensible (matrice de tests 401/403) |
| API6 — Accès non restreint à des flux métier sensibles | Réservation de place atomique, transitions de statut contrôlées, délai d'annulation |
| API8 — Mauvaise configuration de sécurité | `helmet`, CORS restreint, secrets hors dépôt, messages d'erreur sobres en production |

## 13. Fonctionnalité avancée

**Notifications push (Firebase Cloud Messaging)** — de bout en bout :
1. L'application demande l'autorisation, récupère le jeton de l'appareil et l'envoie à l'API (`POST /api/auth/fcm-token`) dès qu'un étudiant est connecté ; le jeton est retiré à la déconnexion.
2. Quand le personnel passe une commande à **« Prête »**, l'API envoie la notification « Votre repas est prêt ! » aux appareils de l'étudiant (`firebase-admin`), sans bloquer la requête ; les jetons invalides sont supprimés.
3. Application ouverte : la liste des commandes se recharge. Appui sur la notification : l'application ouvre l'écran de suivi de la commande.

Firebase n'est utilisé que pour les notifications, pas pour remplacer le backend.

### Configurer Firebase (une seule fois)
1. Créer un projet sur <https://console.firebase.google.com> et y ajouter une application Android (identifiant `com.campuseats.app`).
2. Télécharger `google-services.json` dans `app/android/app/` et activer le plugin Google Services dans les fichiers Gradle (voir la documentation FlutterFire).
3. Serveur : *Paramètres du projet → Comptes de service → Générer une clé privée*, puis placer le JSON **sur une seule ligne** dans `FIREBASE_SERVICE_ACCOUNT_JSON` (ou indiquer le chemin du fichier dans `GOOGLE_APPLICATION_CREDENTIALS`). Ne jamais committer ce fichier.

Sans cette configuration, l'API et l'application fonctionnent normalement, sans notifications.

## 14. Limites connues

- Les entrées de l'API sont validées par du code dédié à chaque service, pas par une bibliothèque de schémas (Zod) ; l'API est écrite en JavaScript (pas de TypeScript).
- Pas d'intégration de paiement : le montant est calculé en FCFA mais le règlement se fait à la cantine.
- L'affichage hors ligne (cache des menus) n'est pas implémenté : l'application nécessite une connexion.
- Les notifications push demandent la configuration Firebase décrite en section 13.
- Les écrans ne sont pas couverts par des tests de widgets (une seule page testée) ; la couverture de l'application repose surtout sur les tests de modèles et de logique.
- Application testée sur Android uniquement.
- ⚠️ _L'API doit être déployée en HTTPS (URL à renseigner en section 2)._

---

**CampusEats — Bien manger, mieux étudier !**
