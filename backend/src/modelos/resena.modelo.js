// Modelo de reseñas: todas las consultas a la tabla RESENA de la base de reseñas (PostgreSQL en Neon).
// Siempre con parámetros ($1, $2…): los datos del usuario nunca se pegan dentro del SQL (evita inyección SQL).
import { conexion } from '../configuracion/postgres.js';

// Crea la tabla la primera vez que el servidor la usa (en la nube no hay que ejecutar scripts a mano).
// Es la misma definición de base-de-datos/neon/resenas.sql.
let tablaLista = null;
function asegurarTabla() {
  tablaLista ??= conexion.query(`
    CREATE TABLE IF NOT EXISTS resena (
       cli_cedula      CHAR(10)      NOT NULL,
       prd_codigo      VARCHAR(10)   NOT NULL,
       res_autor       VARCHAR(60)   NOT NULL,
       res_estrellas   SMALLINT      NOT NULL,
       res_comentario  VARCHAR(500)  NOT NULL,
       res_fecha       TIMESTAMPTZ   NOT NULL DEFAULT now(),
       CONSTRAINT pk_resena PRIMARY KEY (cli_cedula, prd_codigo),
       CONSTRAINT ckc_res_estrellas CHECK (res_estrellas BETWEEN 1 AND 5),
       CONSTRAINT ckc_res_comentario CHECK (length(trim(res_comentario)) >= 10)
    );
    CREATE INDEX IF NOT EXISTS idx_resena_producto ON resena (prd_codigo);
  `).catch((error) => { tablaLista = null; throw error; });
  return tablaLista;
}

const COLUMNAS = `prd_codigo AS producto, res_autor AS autor, res_estrellas AS estrellas,
                  res_comentario AS comentario, res_fecha AS fecha`;

export async function obtenerCalificaciones() {
  await asegurarTabla();
  const { rows } = await conexion.query(
    `SELECT prd_codigo AS producto, ROUND(AVG(res_estrellas), 1) AS promedio, COUNT(*) AS opiniones
       FROM resena GROUP BY prd_codigo`
  );
  return rows.map((f) => ({ producto: f.producto, promedio: Number(f.promedio), opiniones: Number(f.opiniones) }));
}

export async function obtenerPorProducto(codigoProducto, cedulaCliente = null) {
  await asegurarTabla();
  const { rows } = await conexion.query(
    `SELECT ${COLUMNAS}, (cli_cedula = $1) AS es_mia
       FROM resena WHERE prd_codigo = $2
      ORDER BY res_fecha DESC LIMIT 50`,
    [cedulaCliente, codigoProducto]
  );
  return rows.map((f) => ({ ...f, es_mia: f.es_mia === true }));
}

export async function obtenerPorCliente(cedulaCliente) {
  await asegurarTabla();
  const { rows } = await conexion.query(
    `SELECT ${COLUMNAS}, TRUE AS es_mia FROM resena WHERE cli_cedula = $1 ORDER BY res_fecha DESC`,
    [cedulaCliente]
  );
  return rows;
}

// Una reseña por cliente y producto: si ya existe se actualiza
export async function guardar({ cedula, producto, autor, estrellas, comentario }) {
  await asegurarTabla();
  await conexion.query(
    `INSERT INTO resena (cli_cedula, prd_codigo, res_autor, res_estrellas, res_comentario, res_fecha)
     VALUES ($1, $2, $3, $4, $5, now())
     ON CONFLICT (cli_cedula, prd_codigo) DO UPDATE
        SET res_autor = EXCLUDED.res_autor, res_estrellas = EXCLUDED.res_estrellas,
            res_comentario = EXCLUDED.res_comentario, res_fecha = now()`,
    [cedula, producto, autor, estrellas, comentario]
  );
}

export async function borrar(cedulaCliente, codigoProducto) {
  await asegurarTabla();
  const { rowCount } = await conexion.query('DELETE FROM resena WHERE cli_cedula = $1 AND prd_codigo = $2', [cedulaCliente, codigoProducto]);
  return rowCount > 0;
}
