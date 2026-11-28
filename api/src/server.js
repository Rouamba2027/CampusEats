import { createApp } from './app.js';
import { connectDb } from './config/db.js';
import { env } from './config/env.js';

async function bootstrap() {
  try {
    await connectDb();
    const app = createApp();
    app.listen(env.port, () => {
      console.log(`Serveur CampusEats démarré sur le port ${env.port}`);
    });
  } catch (error) {
    console.error('Échec du démarrage du serveur:', error.message);
    process.exit(1);
  }
}

bootstrap();
