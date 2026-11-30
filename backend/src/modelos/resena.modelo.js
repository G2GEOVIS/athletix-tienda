// Modelo de reseñas: todas las consultas a la tabla RESENA de MySQL.
// Siempre con parámetros (?): los datos del usuario nunca se pegan dentro del SQL (evita inyección SQL).
import { conexion } from '../configuracion/mysql.js';

const COLUMNAS = `prd_codigo AS producto, res_autor AS autor, res_estrellas AS estrellas,
                  res_comentario AS comentario, res_fecha AS fecha`;

export async function obtenerCalificaciones() {
  const [filas] = await conexion.query(
    `SELECT prd_codigo AS producto, ROUND(AVG(res_estrellas), 1) AS promedio, COUNT(*) AS opiniones
       FROM resena GROUP BY prd_codigo`
  );
  return filas.map((f) => ({ producto: f.producto, promedio: Number(f.promedio), opiniones: Number(f.opiniones) }));
}

export async function obtenerPorProducto(codigoProducto, cedulaCliente = null) {
  const [filas] = await conexion.query(
    `SELECT ${COLUMNAS}, (cli_cedula = ?) AS es_mia
       FROM resena WHERE prd_codigo = ?
      ORDER BY res_fecha DESC LIMIT 50`,
    [cedulaCliente, codigoProducto]
  );
  return filas.map((f) => ({ ...f, es_mia: f.es_mia === 1 }));
}

export async function obtenerPorCliente(cedulaCliente) {
  const [filas] = await conexion.query(
    `SELECT ${COLUMNAS}, TRUE AS es_mia FROM resena WHERE cli_cedula = ? ORDER BY res_fecha DESC`,
    [cedulaCliente]
  );
  return filas.map((f) => ({ ...f, es_mia: true }));
}

// Una reseña por cliente y producto: si ya existe se actualiza
export async function guardar({ cedula, producto, autor, estrellas, comentario }) {
  await conexion.execute(
    `INSERT INTO resena (cli_cedula, prd_codigo, res_autor, res_estrellas, res_comentario, res_fecha)
     VALUES (?, ?, ?, ?, ?, UTC_TIMESTAMP())
     ON DUPLICATE KEY UPDATE res_autor = VALUES(res_autor), res_estrellas = VALUES(res_estrellas),
                             res_comentario = VALUES(res_comentario), res_fecha = UTC_TIMESTAMP()`,
    [cedula, producto, autor, estrellas, comentario]
  );
}

export async function borrar(cedulaCliente, codigoProducto) {
  const [resultado] = await conexion.execute('DELETE FROM resena WHERE cli_cedula = ? AND prd_codigo = ?', [cedulaCliente, codigoProducto]);
  return resultado.affectedRows > 0;
}
