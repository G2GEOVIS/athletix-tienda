// Conexión a MySQL (XAMPP) con un grupo de conexiones reutilizables
import mysql from 'mysql2/promise';
import { entorno } from './entorno.js';

export const conexion = mysql.createPool({
  ...entorno.db,
  waitForConnections: true,
  connectionLimit: 10,
  dateStrings: false,
  timezone: 'Z'
});

export async function probarConexion() {
  const [filas] = await conexion.query('SELECT 1 AS ok');
  return filas[0].ok === 1;
}
