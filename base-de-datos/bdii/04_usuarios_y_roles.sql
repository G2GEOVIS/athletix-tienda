/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Usuarios y roles de cada servidor                             */
/* - Un usuario de enlace por servidor: es el usuario con el que */
/*   el OTRO servidor entra por el database link.                */
/* - Roles con permisos por tabla (como rol_ventas en los        */
/*   talleres de concurrencia).                                  */
/* La clave la escribe el estudiante en lugar de                  */
/* ESCRIBE_AQUI_LA_CLAVE (no se guarda en ningún archivo).        */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO (proyecto Athletix)                  */
/*==============================================================*/

--PUNTO 1: usuario con el que Guayaquil entra a Quito por el link LK_QUITO
create role U_ENLACE_QUITO login;
alter role U_ENLACE_QUITO with password 'ESCRIBE_AQUI_LA_CLAVE';

--PUNTO 2: rol de lectura de QUITO (lo usan la replicación, el DWH y los disparadores de Guayaquil)
create role ROL_LECTURA_QUITO;
grant usage on schema QUITO to ROL_LECTURA_QUITO;
grant select on all tables in schema QUITO to ROL_LECTURA_QUITO;
grant ROL_LECTURA_QUITO to U_ENLACE_QUITO;

--PUNTO 3: rol del administrador de la tienda (ventas e inventario de Quito)
create role ROL_ADMIN_TIENDA;
grant usage on schema QUITO to ROL_ADMIN_TIENDA;
grant select, insert, update, delete on QUITO.PRODUCTO, QUITO.PRODUCTO_TALLA, QUITO.PRODUCTO_IMAGEN, QUITO.PROD_BODGA to ROL_ADMIN_TIENDA;
grant select, update on QUITO.PEDIDO, QUITO.PAGO to ROL_ADMIN_TIENDA;
grant select on QUITO.CLIENTE, QUITO.DETALLE_PEDIDO, QUITO.KARDEX, QUITO.SUCURSAL, QUITO.BODEGA to ROL_ADMIN_TIENDA;

/* Comprobación */
select rolname, rolcanlogin from pg_roles where rolname in ('u_enlace_quito','rol_lectura_quito','rol_admin_tienda');


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL (proyecto Athletix v2)           */
/*==============================================================*/

--PUNTO 1: usuario con el que Quito entra a Guayaquil por el link LK_GUAYAQUIL
create role U_ENLACE_GUAYAQUIL login;
alter role U_ENLACE_GUAYAQUIL with password 'ESCRIBE_AQUI_LA_CLAVE';

--PUNTO 2: rol del fragmento Guayaquil (Quito registra, cambia y cancela los pedidos de Mall del Sol)
create role ROL_FRAGMENTO_GUAYAQUIL;
grant usage on schema GUAYAQUIL to ROL_FRAGMENTO_GUAYAQUIL;
grant usage on all sequences in schema GUAYAQUIL to ROL_FRAGMENTO_GUAYAQUIL;
grant select, insert, update, delete on GUAYAQUIL.BODEGA, GUAYAQUIL.PROD_BODGA, GUAYAQUIL.PEDIDO, GUAYAQUIL.DETALLE_PEDIDO,
                                        GUAYAQUIL.PAGO, GUAYAQUIL.DATO_FACTURA, GUAYAQUIL.KARDEX
   to ROL_FRAGMENTO_GUAYAQUIL;
grant select on GUAYAQUIL.CATEGORIA, GUAYAQUIL.PRODUCTO, GUAYAQUIL.PRODUCTO_TALLA, GUAYAQUIL.SUCURSAL,
                GUAYAQUIL.TRANSACCION, GUAYAQUIL.CLIENTE
   to ROL_FRAGMENTO_GUAYAQUIL;
grant ROL_FRAGMENTO_GUAYAQUIL to U_ENLACE_GUAYAQUIL;

--PUNTO 3: rol de consulta del data warehouse (analista)
create role ROL_ANALISTA_DWH;
grant usage on schema DWH to ROL_ANALISTA_DWH;
grant select on all tables in schema DWH to ROL_ANALISTA_DWH;

/* Comprobación */
select rolname, rolcanlogin from pg_roles where rolname in ('u_enlace_guayaquil','rol_fragmento_guayaquil','rol_analista_dwh');
