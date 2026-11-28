# Backend CampusEats

## Développement local

Le MongoDB de développement est isolé des autres projets et n'écoute que sur
`127.0.0.1:27019`. Les données restent dans le volume Docker
`campuseats-dev-mongo-data`.

```bash
docker compose up -d
npm run dev
```

Le backend charge `api/.env` même s'il est lancé depuis la racine du dépôt.
Le fichier `.env` doit contenir l'URI de développement de `.env.example` dans
`MONGO_URI` (l'ancien nom `MONGODB_URI` reste accepté).
Pour initialiser une base de démonstration, lancer `npm run seed` une seule
fois sur cette base vide. **Cette commande efface les collections existantes
avant de les recréer.**

## Préparer MongoDB pour la production

Cette configuration est prévue pour un backend Node lancé sur le même serveur
que Docker. MongoDB n'est publié que sur l'interface locale `127.0.0.1:27020`;
le compte utilisé par l'API a seulement le rôle `readWrite` sur la base
CampusEats. Le compte root sert uniquement à l'initialisation.

1. Copier `production.env.example` vers `.env.production`.
2. Remplacer les valeurs d'exemple par des secrets forts. Pour les mots de
   passe Mongo, des valeurs hexadécimales générées avec `openssl rand -hex 32`
   évitent les caractères à encoder dans l'URI.
3. Créer la base et ses comptes :

   ```bash
   docker compose --env-file .env.production -f compose.production.yaml up -d
   ```

4. Lancer l'API avec cet environnement :

   ```bash
   DOTENV_CONFIG_PATH=.env.production npm start
   ```

L'initialisation des comptes ne s'exécute que si le volume de production est
vide. Changer les valeurs dans `.env.production` ne modifie pas les comptes
déjà créés. Le volume persistant n'est pas une sauvegarde : prévoir des
sauvegardes hors serveur et tester leur restauration avant toute mise en
production. Ne jamais lancer `npm run seed` sur la base de production.
