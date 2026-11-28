# CampusEats API

API REST Node.js/Express/Mongoose pour CampusEats.

## Démarrage

```bash
cp .env.example .env
npm install
npm run dev
```

Le serveur démarre sur `http://localhost:3000` par défaut. `npm run dev` utilise `node --watch src/server.js`.

## Variables d'environnement

Voir `.env.example`.

| Variable | Description | Défaut |
|---|---|---|
| `PORT` | Port HTTP | `3000` |
| `NODE_ENV` | Environnement | `development` |
| `MONGODB_URI` | URI MongoDB | `mongodb://localhost:27017/campuseats` |
| `JWT_SECRET` | Secret JWT | `change-me-in-production` |
| `JWT_EXPIRES_IN` | Durée du token | `7d` |
| `CORS_ORIGIN` | Origine CORS | `*` |

## Format des réponses

Succès :

```json
{
  "success": true,
  "message": "Description",
  "data": {}
}
```

Erreur :

```json
{
  "success": false,
  "message": "Description de l'erreur",
  "details": "Optionnel"
}
```

## Statuts HTTP

| Statut | Usage |
|---|---|
| `200` | Requête réussie |
| `201` | Ressource créée |
| `400` | Données invalides / identifiant invalide |
| `401` | Token manquant, invalide ou expiré |
| `403` | Rôle insuffisant |
| `404` | Ressource ou route introuvable |
| `409` | Conflit (email existant, créneau complet, annulation impossible) |
| `500` | Erreur interne |

## Authentification

Les routes protégées attendent :

```http
Authorization: Bearer <token>
```

## Endpoints

### Santé
- `GET /api/health` — état de l'API.

### Auth
- `POST /api/auth/register` — inscription étudiant.
  - Body: `{ "fullName", "email", "password", "confirmPassword" }`
- `POST /api/auth/login` — connexion étudiant.
  - Body: `{ "email", "password" }`
- `POST /api/auth/staff/login` — connexion staff/admin.
  - Body: `{ "identifier", "password" }`
- `GET /api/auth/me` — utilisateur courant (protégé).

### Menu
- `GET /api/menu/week` — menu de la semaine (Lun-Ven).
- `GET /api/menu/day/:day` — menu du jour (`Lundi`...`Vendredi`).
- `GET /api/menu/:id` — détail d'un plat.
- `POST /api/menu` — créer un plat (admin).
- `PATCH /api/menu/:id` — modifier un plat (admin).
- `DELETE /api/menu/:id` — supprimer un plat (admin).

Body plat: `{ "name", "description", "priceFcfa", "imageUrl", "day", "isAvailable" }`

### Créneaux
- `GET /api/slots` — liste des créneaux actifs. Query optionnelle: `?date=YYYY-MM-DD`.
- `POST /api/slots` — créer un créneau (admin).
- `PATCH /api/slots/:id` — modifier un créneau (admin/staff).

Body créneau: `{ "label", "capacity", "date", "isActive" }`

### Commandes
- `POST /api/orders` — créer une commande (étudiant/admin).
  - Body: `{ "slotId", "items": [{ "dishId", "quantity" }] }`
- `GET /api/orders/me` — mes commandes (protégé).
- `GET /api/orders` — toutes les commandes (staff/admin). Query: `?status=&slot=`.
- `GET /api/orders/:id` — détail commande (propriétaire ou staff/admin).
- `PATCH /api/orders/:id/cancel` — annuler une commande (propriétaire ou staff/admin). Refusée à moins d'1 h du créneau ou si statut déjà `ready/picked_up/cancelled`.
- `PATCH /api/orders/:id/status` — changer le statut (staff/admin).
  - Body: `{ "status": "received|preparing|ready|picked_up|cancelled" }`

## Rôles

- `student` : menu, créneaux, création/consultation/annulation de ses commandes.
- `staff` : consultation commandes, mise à jour statut/créneaux.
- `admin` : droits staff + gestion menu/créneaux.
