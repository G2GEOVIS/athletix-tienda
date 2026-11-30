/*==============================================================*/
/* ATHLETIX - Base de reseñas en MySQL (XAMPP)                   */
/* Ejecutar en phpMyAdmin (pestaña SQL) o con:                   */
/*   mysql -u root -p < resenas.sql                              */
/* Cambia la contraseña 'CambiaEstaClave' antes de ejecutarlo y  */
/* escribe la misma en DB_PASSWORD del archivo backend/.env      */
/*==============================================================*/

CREATE DATABASE IF NOT EXISTS athletix_resenas
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE athletix_resenas;

/*==============================================================*/
/* Table: RESENA                                                 */
/* Misma forma que la tabla RESENA de Supabase. CLI_CEDULA y     */
/* PRD_CODIGO apuntan a CLIENTE y PRODUCTO de Supabase (otra     */
/* base), por eso el backend revisa que existan antes de guardar.*/
/*==============================================================*/
CREATE TABLE IF NOT EXISTS resena (
   cli_cedula           CHAR(10)        NOT NULL,
   prd_codigo           VARCHAR(10)     NOT NULL,
   res_autor            VARCHAR(60)     NOT NULL,
   res_estrellas        TINYINT         NOT NULL,
   res_comentario       VARCHAR(500)    NOT NULL,
   res_fecha            DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
   CONSTRAINT pk_resena PRIMARY KEY (cli_cedula, prd_codigo),
   CONSTRAINT ckc_res_estrellas CHECK (res_estrellas BETWEEN 1 AND 5),
   CONSTRAINT ckc_res_comentario CHECK (CHAR_LENGTH(TRIM(res_comentario)) >= 10),
   KEY idx_resena_producto (prd_codigo)
) ENGINE = InnoDB;

/*==============================================================*/
/* Usuario de la aplicación: solo puede leer y escribir reseñas  */
/* (no usa root, que en XAMPP no tiene contraseña)               */
/*==============================================================*/
CREATE USER IF NOT EXISTS 'athletix_app'@'localhost' IDENTIFIED BY 'CambiaEstaClave';
GRANT SELECT, INSERT, UPDATE, DELETE ON athletix_resenas.resena TO 'athletix_app'@'localhost';
FLUSH PRIVILEGES;
