/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Usuarios y roles de cada servidor                             */
/* - Un usuario de enlace por servidor: es el usuario con el que */
/*   el OTRO servidor se conecta por el database link (como      */
/*   gmguayaquil en el taller 6.2).                              */
/* - Roles con permisos por tabla (como rol_ventas en los        */
/*   talleres de concurrencia).                                  */
/* IMPORTANTE: la clave de cada usuario la escribe el estudiante */
/* en lugar de ESCRIBE_AQUI_LA_CLAVE. No se guarda en GitHub.     */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO (proyecto Athletix)                  */
/*==============================================================*/

--PUNTO 1: usuario con el que Guayaquil entra a Quito por el link LK_PROD
create role U_ENLACE_QUITO login;
--la clave la escribe el estudiante (no se guarda en ningún archivo ni en GitHub):
alter role U_ENLACE_QUITO with password 'ESCRIBE_AQUI_LA_CLAVE';

--PUNTO 2: rol de solo lectura de PROD (lo usan la replicación, el DWH y los disparadores)
create role ROL_LECTURA_PROD;
grant usage on schema PROD to ROL_LECTURA_PROD;
grant select on PROD.EMPRESA, PROD.PROVINCIA, PROD.CIUDAD, PROD.SUCURSAL, PROD.BODEGA,
                PROD.CATEGORIA, PROD.PRODUCTO, PROD.PRODUCTO_TALLA, PROD.PRODUCTO_IMAGEN,
                PROD.PROD_BODGA, PROD.TRANSACCION, PROD.CLIENTE, PROD.PEDIDO,
                PROD.DETALLE_PEDIDO, PROD.PAGO, PROD.DATO_FACTURA, PROD.KARDEX
   to ROL_LECTURA_PROD;
grant ROL_LECTURA_PROD to U_ENLACE_QUITO;

--PUNTO 3: rol del administrador de la tienda (ventas e inventario)
create role ROL_ADMIN_TIENDA;
grant usage on schema PROD to ROL_ADMIN_TIENDA;
grant select, insert, update, delete on PROD.PRODUCTO, PROD.PRODUCTO_TALLA, PROD.PRODUCTO_IMAGEN, PROD.PROD_BODGA to ROL_ADMIN_TIENDA;
grant select, update on PROD.PEDIDO, PROD.PAGO to ROL_ADMIN_TIENDA;
grant select on PROD.CLIENTE, PROD.DETALLE_PEDIDO, PROD.KARDEX, PROD.SUCURSAL, PROD.BODEGA to ROL_ADMIN_TIENDA;

/* Comprobación */
select rolname, rolcanlogin from pg_roles where rolname in ('u_enlace_quito','rol_lectura_prod','rol_admin_tienda');


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL (proyecto Athletix v2)           */
/*==============================================================*/

--PUNTO 1: usuario con el que Quito entra a Guayaquil por el link LK_COMELE
create role U_ENLACE_GUAYAQUIL login;
--la clave la escribe el estudiante (no se guarda en ningún archivo ni en GitHub):
alter role U_ENLACE_GUAYAQUIL with password 'ESCRIBE_AQUI_LA_CLAVE';

--PUNTO 2: rol del comercio electrónico (la página escribe carrito, favoritos, tarjetas y reseñas)
create role ROL_COMELE;
grant usage on schema COMELE to ROL_COMELE;
grant usage on all sequences in schema COMELE to ROL_COMELE;
grant select, insert, update, delete on COMELE.USUARIO_A, COMELE.METODO_PAGO, COMELE.CARRITO,
                                        COMELE.PROD_CARRITO, COMELE.FAVORITO, COMELE.RESENA
   to ROL_COMELE;
grant select on COMELE.ADMINISTRADOR, COMELE.CATEGORIA, COMELE.PRODUCTO, COMELE.PRODUCTO_TALLA,
                COMELE.SUCURSAL, COMELE.CLIENTE
   to ROL_COMELE;
grant ROL_COMELE to U_ENLACE_GUAYAQUIL;

--PUNTO 3: rol de consulta del data warehouse (analista)
create role ROL_ANALISTA_DWH;
grant usage on schema DWH to ROL_ANALISTA_DWH;
grant select on all tables in schema DWH to ROL_ANALISTA_DWH;

/* Comprobación */
select rolname, rolcanlogin from pg_roles where rolname in ('u_enlace_guayaquil','rol_comele','rol_analista_dwh');
