// Conexión a MySQL (en la nube o XAMPP) con un grupo de conexiones reutilizables
import mysql from 'mysql2/promise';
import { entorno } from './entorno.js';

const { uri, ...datos } = entorno.db;
const opciones = {
  ...datos,
  waitForConnections: true,
  connectionLimit: 5,
  timezone: 'Z',
  ...(entorno.dbSsl ? { ssl: { minVersion: 'TLSv1.2', rejectUnauthorized: true } } : {})
};

export const conexion = uri ? mysql.createPool({ uri: uri.replace(/\?.*$/, ''), ...opciones }) : mysql.createPool(opciones);

export async function probarConexion() {
  const [filas] = await conexion.query('SELECT 1 AS ok');
  return filas[0].ok === 1;
}
