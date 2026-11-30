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

## Déployer l'API sur Render

Le fichier `render.yaml` à la racine du dépôt configure le service web Render
(répertoire `api`, installation avec `npm ci`, démarrage avec `npm start` et
contrôle de santé sur `/health`).

1. Pousse le dépôt vers GitHub ou GitLab, puis dans Render choisis **New →
   Blueprint** et connecte ce dépôt. Render lira `render.yaml` à la racine.
2. Renseigne `MONGO_URI` avec l'URI MongoDB Atlas complète. Garde le nom de base
   prévu dans l'URI et ne colle jamais cette valeur dans le dépôt.
3. Renseigne `CLIENT_URL` avec l'origine exacte du site web Flutter si tu
   déploies Flutter Web (par exemple `https://mon-site.example`). Pour
   l'application Android/iOS native, les appels n'envoient pas d'en-tête
   `Origin`, donc cette variable ne bloque pas les appels natifs.
4. Dans Atlas, ouvre **Network Access** et autorise les plages IP sortantes du
   service Render : dans le service, **Connect → Outbound** affiche les plages
   associées à sa région. Ajoute-les à l'accès réseau Atlas. Évite `0.0.0.0/0`
   en production.
5. Après le déploiement, vérifie `https://<service>.onrender.com/health` ; la
   réponse doit indiquer que l'API est opérationnelle.
6. Configure l'application Flutter avec l'URL Render complète terminée par
   `/api`, puis reconstruis-la. Exemple Android :

   ```bash
   flutter build apk --dart-define=API_BASE_URL=https://<service>.onrender.com/api
   ```

Render ne lit pas `api/.env` : les variables de production se configurent dans
le tableau de bord Render. Le secret JWT est généré par le Blueprint. Les
notifications push nécessitent aussi `FIREBASE_SERVICE_ACCOUNT_JSON` si elles
doivent fonctionner en production.

Les images téléversées sont actuellement stockées sur le disque local de
l'API. Le système de fichiers Render est éphémère : sans stockage persistant,
les images peuvent disparaître lors d'un redémarrage ou d'un nouveau
déploiement. Pour les conserver, ajoute un disque persistant Render et règle
`UPLOADS_DIR` sur son chemin de montage (par exemple `/var/data/uploads`).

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
