/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Rol CLIENTE de la base                                        */
/* En la tienda, cliente es toda cuenta sin rol. En la base se   */
/* agrega ROL_CLIENTE con su usuario U_CLIENTE para mostrar en   */
/* SQL Developer lo que ve un cliente: solo el catálogo y las    */
/* sucursales. No puede leer pedidos, pagos, clientes ni stock.  */
/* La clave no va en el script: se pone con                      */
/*   alter role U_CLIENTE with password '...';                   */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO                                      */
/*==============================================================*/

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_CLIENTE')) then create role ROL_CLIENTE; end if; end $$;
grant usage on schema QUITO to ROL_CLIENTE;
grant select on QUITO.CATEGORIA, QUITO.PRODUCTO, QUITO.PRODUCTO_TALLA, QUITO.PRODUCTO_IMAGEN, QUITO.SUCURSAL to ROL_CLIENTE;

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_CLIENTE')) then create role U_CLIENTE login; end if; end $$;
alter role U_CLIENTE with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_CLIENTE to U_CLIENTE;

/* Comprobación: qué tablas puede leer el rol */
select table_schema, table_name, privilege_type
  from information_schema.role_table_grants
 where grantee = 'rol_cliente'
 order by table_name;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_CLIENTE')) then create role ROL_CLIENTE; end if; end $$;
grant usage on schema GUAYAQUIL to ROL_CLIENTE;
grant select on GUAYAQUIL.CATEGORIA, GUAYAQUIL.PRODUCTO, GUAYAQUIL.PRODUCTO_TALLA, GUAYAQUIL.SUCURSAL to ROL_CLIENTE;

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_CLIENTE')) then create role U_CLIENTE login; end if; end $$;
alter role U_CLIENTE with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_CLIENTE to U_CLIENTE;

select table_schema, table_name, privilege_type
  from information_schema.role_table_grants
 where grantee = 'rol_cliente'
 order by table_name;
