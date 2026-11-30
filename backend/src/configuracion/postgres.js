// Conexión a la base de reseñas (PostgreSQL en Neon) con un grupo de conexiones reutilizables.
// DATABASE_URL la crea Vercel al conectar la base Neon al proyecto.
import pg from 'pg';
import { entorno } from './entorno.js';

export const conexion = new pg.Pool({
  connectionString: entorno.db.url,
  ssl: entorno.db.ssl ? { rejectUnauthorized: true } : false,
  max: 5
});

export async function probarConexion() {
  const { rows } = await conexion.query('SELECT 1 AS ok');
  return rows[0].ok === 1;
}
