// Punto de entrada en tu computadora
import app from './src/app.js';
import { entorno } from './src/configuracion/entorno.js';
import { probarConexion } from './src/configuracion/postgres.js';

try {
  await probarConexion();
  console.log('Base de reseñas (PostgreSQL) conectada');
} catch (error) {
  console.error(`No se pudo conectar con la base de reseñas: ${error.message}`);
  console.error('Revisa que DATABASE_URL del archivo .env sea correcta.');
  process.exit(1);
}

app.listen(entorno.puerto, () => console.log(`API de reseñas en http://localhost:${entorno.puerto}/api`));
