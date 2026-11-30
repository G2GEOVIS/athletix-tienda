// Punto de entrada: revisa la conexión con MySQL y enciende el servidor
import app from './src/app.js';
import { entorno } from './src/configuracion/entorno.js';
import { probarConexion } from './src/configuracion/mysql.js';

try {
  await probarConexion();
  console.log(`MySQL conectado (${entorno.db.host}:${entorno.db.port}/${entorno.db.database})`);
} catch (error) {
  console.error(`No se pudo conectar con MySQL: ${error.message}`);
  console.error('Revisa que MySQL esté encendido en XAMPP y que los datos del archivo .env sean correctos.');
  process.exit(1);
}

app.listen(entorno.puerto, () => console.log(`API de reseñas en http://localhost:${entorno.puerto}/api`));
