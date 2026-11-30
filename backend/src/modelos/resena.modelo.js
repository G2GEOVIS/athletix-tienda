// Modelo de reseñas: todas las consultas a la tabla RESENA de MySQL.
// Siempre con parámetros (?): los datos del usuario nunca se pegan dentro del SQL (evita inyección SQL).
import { conexion } from '../configuracion/mysql.js';

// Crea la tabla la primera vez que el servidor la usa (en la nube no hay que ejecutar scripts a mano).
// Es la misma definición de base-de-datos/mysql/resenas.sql.
let tablaLista = null;
function asegurarTabla() {
  tablaLista ??= conexion.query('SELECT 1 FROM resena LIMIT 0').catch((error) => {
    if (error.code !== 'ER_NO_SUCH_TABLE') throw error;
    return conexion.query(`
    CREATE TABLE IF NOT EXISTS resena (
       cli_cedula      CHAR(10)      NOT NULL,
       prd_codigo      VARCHAR(10)   NOT NULL,
       res_autor       VARCHAR(60)   NOT NULL,
       res_estrellas   TINYINT       NOT NULL,
       res_comentario  VARCHAR(500)  NOT NULL,
       res_fecha       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
       CONSTRAINT pk_resena PRIMARY KEY (cli_cedula, prd_codigo),
       CONSTRAINT ckc_res_estrellas CHECK (res_estrellas BETWEEN 1 AND 5),
       KEY idx_resena_producto (prd_codigo)
    )`);
  }).catch((error) => { tablaLista = null; throw error; });
  return tablaLista;
}

const COLUMNAS = `prd_codigo AS producto, res_autor AS autor, res_estrellas AS estrellas,
                  res_comentario AS comentario, res_fecha AS fecha`;

export async function obtenerCalificaciones() {
  await asegurarTabla();
  const [filas] = await conexion.query(
    `SELECT prd_codigo AS producto, ROUND(AVG(res_estrellas), 1) AS promedio, COUNT(*) AS opiniones
       FROM resena GROUP BY prd_codigo`
  );
  return filas.map((f) => ({ producto: f.producto, promedio: Number(f.promedio), opiniones: Number(f.opiniones) }));
}

export async function obtenerPorProducto(codigoProducto, cedulaCliente = null) {
  await asegurarTabla();
  const [filas] = await conexion.query(
    `SELECT ${COLUMNAS}, (cli_cedula = ?) AS es_mia
       FROM resena WHERE prd_codigo = ?
      ORDER BY res_fecha DESC LIMIT 50`,
    [cedulaCliente, codigoProducto]
  );
  return filas.map((f) => ({ ...f, es_mia: f.es_mia === 1 }));
}

export async function obtenerPorCliente(cedulaCliente) {
  await asegurarTabla();
  const [filas] = await conexion.query(
    `SELECT ${COLUMNAS}, TRUE AS es_mia FROM resena WHERE cli_cedula = ? ORDER BY res_fecha DESC`,
    [cedulaCliente]
  );
  return filas.map((f) => ({ ...f, es_mia: true }));
}

// Una reseña por cliente y producto: si ya existe se actualiza
export async function guardar({ cedula, producto, autor, estrellas, comentario }) {
  await asegurarTabla();
  await conexion.execute(
    `INSERT INTO resena (cli_cedula, prd_codigo, res_autor, res_estrellas, res_comentario, res_fecha)
     VALUES (?, ?, ?, ?, ?, UTC_TIMESTAMP())
     ON DUPLICATE KEY UPDATE res_autor = VALUES(res_autor), res_estrellas = VALUES(res_estrellas),
                             res_comentario = VALUES(res_comentario), res_fecha = UTC_TIMESTAMP()`,
    [cedula, producto, autor, estrellas, comentario]
  );
}

export async function borrar(cedulaCliente, codigoProducto) {
  await asegurarTabla();
  const [resultado] = await conexion.execute('DELETE FROM resena WHERE cli_cedula = ? AND prd_codigo = ?', [cedulaCliente, codigoProducto]);
  return resultado.affectedRows > 0;
}
