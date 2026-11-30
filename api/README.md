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
4. Dans les variables d'environnement Render, ajoute `CLOUDINARY_CLOUD_NAME`,
   `CLOUDINARY_API_KEY` et `CLOUDINARY_API_SECRET` depuis la console Cloudinary.
   Ne mets jamais le secret dans Flutter ni dans GitHub.
5. Dans Atlas, ouvre **Network Access** et autorise les plages IP sortantes du
   service Render : dans le service, **Connect → Outbound** affiche les plages
   associées à sa région. Ajoute-les à l'accès réseau Atlas. Évite `0.0.0.0/0`
   en production.
6. Après le déploiement, vérifie `https://<service>.onrender.com/health` ; la
   réponse doit indiquer que l'API est opérationnelle.
7. Configure l'application Flutter avec l'URL Render complète terminée par
   `/api`, puis reconstruis-la. Exemple Android :

   ```bash
   flutter build apk --dart-define=API_BASE_URL=https://<service>.onrender.com/api
   ```

Render ne lit pas `api/.env` : les variables de production se configurent dans
le tableau de bord Render. Le secret JWT est généré par le Blueprint. Les
notifications push nécessitent aussi `FIREBASE_SERVICE_ACCOUNT_JSON` si elles
doivent fonctionner en production.

### Réinitialisation du mot de passe

La récupération envoie un code à 8 chiffres valable 15 minutes par e-mail via
EmailJS. Dans EmailJS, configure le destinataire avec `{{to_email}}`, le nom
d'expéditeur avec `{{app_name}}` (ou `{{name}}`), et utilise `{{verification_link}}`
pour afficher le code. Le paramètre `{{message}}` contient également le code
pour rester compatible avec d'autres modèles. `{{time}}` donne sa durée de
validité et `{{user_email}}` l'adresse de réponse. Configure
`EMAILJS_SERVICE_ID`, `EMAILJS_TEMPLATE_ID`, `EMAILJS_PUBLIC_KEY` et
`EMAILJS_PRIVATE_KEY` dans l'environnement Render. Le champ `EMAILJS_REPLY_TO`
est facultatif ; s'il est utilisé, indique une adresse de support. Ces variables
sont déclarées dans le Blueprint. Garde la clé privée dans Render et ne
l'intègre jamais à Flutter ou à GitHub. Sans la configuration complète, l'API
indique clairement que l'envoi n'est pas configuré.

Avec les identifiants Cloudinary configurés, les nouvelles images sont
téléversées dans le dossier `campuseats/dishes` du compte Cloudinary; seule leur
URL HTTPS est enregistrée dans MongoDB. Sans identifiants Cloudinary, le backend
conserve le mode local pour le développement. Les anciens fichiers locaux ne
sont pas déplacés automatiquement.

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
