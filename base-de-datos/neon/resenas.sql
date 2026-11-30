/*==============================================================*/
/* ATHLETIX - Base de reseñas (PostgreSQL en Neon)               */
/* Segunda base de datos del sistema distribuido: aquí solo van  */
/* las reseñas; clientes, productos y pedidos están en Supabase. */
/* El backend crea esta tabla solo la primera vez que se usa;    */
/* este script sirve para crearla a mano (SQL Editor de Neon).   */
/*==============================================================*/

/*==============================================================*/
/* Table: RESENA                                                 */
/* CLI_CEDULA y PRD_CODIGO apuntan a CLIENTE y PRODUCTO de       */
/* Supabase (otra base), por eso el backend revisa que existan   */
/* y que haya una compra antes de guardar.                       */
/*==============================================================*/
CREATE TABLE IF NOT EXISTS resena (
   cli_cedula           CHAR(10)        NOT NULL,
   prd_codigo           VARCHAR(10)     NOT NULL,
   res_autor            VARCHAR(60)     NOT NULL,
   res_estrellas        SMALLINT        NOT NULL,
   res_comentario       VARCHAR(500)    NOT NULL,
   res_fecha            TIMESTAMPTZ     NOT NULL DEFAULT now(),
   CONSTRAINT pk_resena PRIMARY KEY (cli_cedula, prd_codigo),
   CONSTRAINT ckc_res_estrellas CHECK (res_estrellas BETWEEN 1 AND 5),
   CONSTRAINT ckc_res_comentario CHECK (length(trim(res_comentario)) >= 10)
);

CREATE INDEX IF NOT EXISTS idx_resena_producto ON resena (prd_codigo);
