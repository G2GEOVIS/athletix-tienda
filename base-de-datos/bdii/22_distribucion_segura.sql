/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Distribución por seguridad                                    */
/* 1. Fragmentación vertical de CLIENTE: Guayaquil solo recibe   */
/*    lo que necesita para vender (cédula, tipo de documento,    */
/*    nombres, apellidos, país y fecha de registro). El correo,  */
/*    el celular, la dirección y la cuenta de la página se       */
/*    quedan solo en Quito. Si alguien entra al servidor de      */
/*    Guayaquil, no se lleva los datos de contacto de nadie.     */
/* 2. El link de Guayaquil hacia Quito (U_ENLACE_QUITO) solo     */
/*    puede leer las tablas que de verdad usa (réplica, DWH e    */
/*    integridad). Antes leía todo el esquema QUITO: carritos,   */
/*    favoritos, reseñas y todas las columnas de CLIENTE.        */
/* 3. Se quitan de los links los roles viejos de la primera      */
/*    versión (ROL_LECTURA_PROD y ROL_COMELE).                   */
/* Orden: PARTE A en Quito, PARTE B en Guayaquil, PARTE C en     */
/* Quito.                                                        */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO                                      */
/*==============================================================*/

/* Mínimo privilegio para el link que usa Guayaquil */
revoke all on all tables in schema QUITO from ROL_LECTURA_QUITO;
grant select on QUITO.BODEGA, QUITO.CATEGORIA, QUITO.CIUDAD, QUITO.DETALLE_PEDIDO, QUITO.EMPRESA, QUITO.KARDEX,
                QUITO.METODO_PAGO, QUITO.PAGO, QUITO.PEDIDO, QUITO.PROD_BODGA, QUITO.PRODUCTO, QUITO.PRODUCTO_TALLA,
                QUITO.PROVINCIA, QUITO.SUCURSAL, QUITO.TRANSACCION, QUITO.USUARIO_BD_CLIENTE
   to ROL_LECTURA_QUITO;
/* De CLIENTE, solo las columnas que se replican (privilegio por columna) */
grant select (CLI_CEDULA, CLI_TIPO_DOCUMENTO, CLI_NOMBRES, CLI_APELLIDOS, CLI_PAIS, CLI_FECHA_REGISTRO)
   on QUITO.CLIENTE to ROL_LECTURA_QUITO;

/* Rol viejo de la primera versión: ya no lo usa el link */
do $$ begin
  if exists (select 1 from pg_roles where rolname = 'rol_lectura_prod') then
    revoke ROL_LECTURA_PROD from U_ENLACE_QUITO;
    if not exists (select 1 from pg_class where relowner = 'rol_lectura_prod'::regrole)
       and not exists (select 1 from pg_namespace where nspowner = 'rol_lectura_prod'::regrole) then
      begin
        execute 'drop owned by rol_lectura_prod';
        execute 'drop role rol_lectura_prod';
      exception when others then raise notice 'ROL_LECTURA_PROD no se pudo borrar: %', sqlerrm;
      end;
    end if;
  end if;
end $$;

/* Comprobación: qué puede leer el link */
select table_name, string_agg(distinct privilege_type, ', ') as permiso
  from information_schema.role_table_grants
 where grantee = 'rol_lectura_quito' group by table_name order by table_name;
select column_name from information_schema.column_privileges
 where grantee = 'rol_lectura_quito' and table_name = 'cliente' order by column_name;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

/* El link a Quito solo trae las tablas que se usan; CLIENTE solo con sus columnas permitidas */
do $$
declare r record;
begin
  for r in select foreign_table_name from information_schema.foreign_tables
            where foreign_table_schema = 'lk_quito'
              and foreign_table_name not in ('bodega','categoria','ciudad','detalle_pedido','empresa','kardex','metodo_pago',
                                             'pago','pedido','prod_bodga','producto','producto_talla','provincia','sucursal',
                                             'transaccion','usuario_bd_cliente')
  loop
    execute format('drop foreign table LK_QUITO.%I', r.foreign_table_name);
  end loop;
end $$;

create foreign table LK_QUITO.CLIENTE (
   CLI_CEDULA           VARCHAR(20),
   CLI_TIPO_DOCUMENTO   CHAR(1),
   CLI_NOMBRES          VARCHAR(60),
   CLI_APELLIDOS        VARCHAR(60),
   CLI_PAIS             VARCHAR(40),
   CLI_FECHA_REGISTRO   TIMESTAMPTZ
) server SRV_QUITO options (schema_name 'quito', table_name 'cliente');

drop foreign table if exists LK_QUITO.USUARIO_BD_CLIENTE;
import foreign schema QUITO limit to (USUARIO_BD_CLIENTE) from server SRV_QUITO into LK_QUITO;

/* Fragmentación vertical: la réplica deja de guardar correo, celular y cuenta */
alter table GUAYAQUIL.CLIENTE drop column if exists CLI_CORREO;
alter table GUAYAQUIL.CLIENTE drop column if exists CLI_CELULAR;
alter table GUAYAQUIL.CLIENTE drop column if exists CLI_USUARIO;
comment on table GUAYAQUIL.CLIENTE is
'Réplica (fragmento vertical) de QUITO.CLIENTE: solo cédula, tipo de documento, nombres, apellidos, país y fecha de registro. Los datos de contacto se quedan en Quito';

grant select on GUAYAQUIL.USUARIO_BD_CLIENTE to ROL_FRAGMENTO_GUAYAQUIL;

/* Replicación con el nuevo fragmento de CLIENTE y la tabla de usuarios de base */
create or replace procedure GUAYAQUIL.SP_REPLICACION()
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
begin
  --PUNTO 1: CATEGORIA
  merge into GUAYAQUIL.CATEGORIA c
  using (select CAT_CODIGO, CAT_DESCRIPCION from LK_QUITO.CATEGORIA) o
     on (c.CAT_CODIGO = o.CAT_CODIGO)
   when matched and c.CAT_DESCRIPCION is distinct from o.CAT_DESCRIPCION then
        update set CAT_DESCRIPCION = o.CAT_DESCRIPCION
   when not matched then
        insert values (o.CAT_CODIGO, o.CAT_DESCRIPCION);

  --PUNTO 2: PRODUCTO
  merge into GUAYAQUIL.PRODUCTO p
  using (select * from LK_QUITO.PRODUCTO) o
     on (p.PRD_CODIGO = o.PRD_CODIGO)
   when matched and (p.CAT_CODIGO, p.PRD_NOMBRE, p.PRD_DESCRIPCION, p.PRD_GENERO, p.PRD_PRECIO_VENTA, p.PRD_PAGA_IVA,
                     p.PRD_TIENE_TALLA, p.PRD_VISIBLE, p.PRD_ETIQUETA, p.PRD_CARACTERISTICAS, p.PRD_FICHA, p.PRD_STOCK_MIN)
          is distinct from (o.CAT_CODIGO, o.PRD_NOMBRE, o.PRD_DESCRIPCION, o.PRD_GENERO, o.PRD_PRECIO_VENTA, o.PRD_PAGA_IVA,
                     o.PRD_TIENE_TALLA, o.PRD_VISIBLE, o.PRD_ETIQUETA, o.PRD_CARACTERISTICAS, o.PRD_FICHA, o.PRD_STOCK_MIN) then
        update set CAT_CODIGO = o.CAT_CODIGO, PRD_NOMBRE = o.PRD_NOMBRE, PRD_DESCRIPCION = o.PRD_DESCRIPCION,
                   PRD_GENERO = o.PRD_GENERO, PRD_PRECIO_VENTA = o.PRD_PRECIO_VENTA, PRD_PAGA_IVA = o.PRD_PAGA_IVA,
                   PRD_TIENE_TALLA = o.PRD_TIENE_TALLA, PRD_VISIBLE = o.PRD_VISIBLE, PRD_ETIQUETA = o.PRD_ETIQUETA,
                   PRD_CARACTERISTICAS = o.PRD_CARACTERISTICAS, PRD_FICHA = o.PRD_FICHA, PRD_STOCK_MIN = o.PRD_STOCK_MIN
   when not matched then
        insert values (o.PRD_CODIGO, o.CAT_CODIGO, o.PRD_NOMBRE, o.PRD_DESCRIPCION, o.PRD_GENERO, o.PRD_PRECIO_VENTA,
                       o.PRD_PAGA_IVA, o.PRD_TIENE_TALLA, o.PRD_VISIBLE, o.PRD_ETIQUETA, o.PRD_CARACTERISTICAS, o.PRD_FICHA, o.PRD_STOCK_MIN);

  --PUNTO 3: PRODUCTO_TALLA
  merge into GUAYAQUIL.PRODUCTO_TALLA t
  using (select PRD_CODIGO, PTA_TALLA from LK_QUITO.PRODUCTO_TALLA) o
     on (t.PRD_CODIGO = o.PRD_CODIGO and t.PTA_TALLA = o.PTA_TALLA)
   when not matched then
        insert values (o.PRD_CODIGO, o.PTA_TALLA);

  --PUNTO 4: SUCURSAL
  merge into GUAYAQUIL.SUCURSAL s
  using (select SUC_CODIGO, CIU_CODIGO, SUC_DESCRIPCION, SUC_DIRECCION, SUC_HORARIO, SUC_HORA_APERTURA, SUC_HORA_CIERRE from LK_QUITO.SUCURSAL) o
     on (s.SUC_CODIGO = o.SUC_CODIGO)
   when matched and (s.CIU_CODIGO, s.SUC_DESCRIPCION, s.SUC_DIRECCION, s.SUC_HORARIO, s.SUC_HORA_APERTURA, s.SUC_HORA_CIERRE)
          is distinct from (o.CIU_CODIGO, o.SUC_DESCRIPCION, o.SUC_DIRECCION, o.SUC_HORARIO, o.SUC_HORA_APERTURA, o.SUC_HORA_CIERRE) then
        update set CIU_CODIGO = o.CIU_CODIGO, SUC_DESCRIPCION = o.SUC_DESCRIPCION, SUC_DIRECCION = o.SUC_DIRECCION,
                   SUC_HORARIO = o.SUC_HORARIO, SUC_HORA_APERTURA = o.SUC_HORA_APERTURA, SUC_HORA_CIERRE = o.SUC_HORA_CIERRE
   when not matched then
        insert values (o.SUC_CODIGO, o.CIU_CODIGO, o.SUC_DESCRIPCION, o.SUC_DIRECCION, o.SUC_HORARIO, o.SUC_HORA_APERTURA, o.SUC_HORA_CIERRE);

  --PUNTO 5: TRANSACCION
  merge into GUAYAQUIL.TRANSACCION t
  using (select TRN_CODIGO, TRN_DESCRIPCION, TRN_TIPO from LK_QUITO.TRANSACCION) o
     on (t.TRN_CODIGO = o.TRN_CODIGO)
   when matched and (t.TRN_DESCRIPCION, t.TRN_TIPO) is distinct from (o.TRN_DESCRIPCION, o.TRN_TIPO) then
        update set TRN_DESCRIPCION = o.TRN_DESCRIPCION, TRN_TIPO = o.TRN_TIPO
   when not matched then
        insert values (o.TRN_CODIGO, o.TRN_DESCRIPCION, o.TRN_TIPO);

  --PUNTO 6: CLIENTE (fragmentación vertical: solo lo que Guayaquil necesita para vender;
  --          el correo, el celular, la dirección y la cuenta se quedan en Quito)
  merge into GUAYAQUIL.CLIENTE c
  using (select CLI_CEDULA, CLI_TIPO_DOCUMENTO, CLI_NOMBRES, CLI_APELLIDOS, CLI_PAIS, CLI_FECHA_REGISTRO
           from LK_QUITO.CLIENTE) o
     on (c.CLI_CEDULA = o.CLI_CEDULA)
   when matched and (c.CLI_TIPO_DOCUMENTO, c.CLI_NOMBRES, c.CLI_APELLIDOS, c.CLI_PAIS)
          is distinct from (o.CLI_TIPO_DOCUMENTO, o.CLI_NOMBRES, o.CLI_APELLIDOS, o.CLI_PAIS) then
        update set CLI_TIPO_DOCUMENTO = o.CLI_TIPO_DOCUMENTO, CLI_NOMBRES = o.CLI_NOMBRES,
                   CLI_APELLIDOS = o.CLI_APELLIDOS, CLI_PAIS = o.CLI_PAIS
   when not matched then
        insert (CLI_CEDULA, CLI_TIPO_DOCUMENTO, CLI_NOMBRES, CLI_APELLIDOS, CLI_PAIS, CLI_FECHA_REGISTRO)
        values (o.CLI_CEDULA, o.CLI_TIPO_DOCUMENTO, o.CLI_NOMBRES, o.CLI_APELLIDOS, o.CLI_PAIS, o.CLI_FECHA_REGISTRO);

  --PUNTO 6.1: USUARIO_BD_CLIENTE (qué usuario de base es qué cliente, para las políticas RLS)
  merge into GUAYAQUIL.USUARIO_BD_CLIENTE u
  using (select UBC_USUARIO, CLI_CEDULA, UBC_FECHA from LK_QUITO.USUARIO_BD_CLIENTE) o
     on (u.UBC_USUARIO = o.UBC_USUARIO)
   when matched and u.CLI_CEDULA is distinct from o.CLI_CEDULA then
        update set CLI_CEDULA = o.CLI_CEDULA, UBC_FECHA = o.UBC_FECHA
   when not matched then
        insert values (o.UBC_USUARIO, o.CLI_CEDULA, o.UBC_FECHA);

  --PUNTO 7: DELETE de lo que ya no existe en Quito (primero los hijos)
  delete from GUAYAQUIL.PRODUCTO_TALLA t
   where not exists (select 1 from LK_QUITO.PRODUCTO_TALLA o where o.PRD_CODIGO = t.PRD_CODIGO and o.PTA_TALLA = t.PTA_TALLA);
  delete from GUAYAQUIL.PRODUCTO p
   where not exists (select 1 from LK_QUITO.PRODUCTO o where o.PRD_CODIGO = p.PRD_CODIGO);
  delete from GUAYAQUIL.CATEGORIA c
   where not exists (select 1 from LK_QUITO.CATEGORIA o where o.CAT_CODIGO = c.CAT_CODIGO);
  delete from GUAYAQUIL.USUARIO_BD_CLIENTE u
   where not exists (select 1 from LK_QUITO.USUARIO_BD_CLIENTE o where o.UBC_USUARIO = u.UBC_USUARIO);
  delete from GUAYAQUIL.CLIENTE c
   where not exists (select 1 from LK_QUITO.CLIENTE o where o.CLI_CEDULA = c.CLI_CEDULA);
end $$;

call GUAYAQUIL.SP_REPLICACION();

/* Rol viejo de la primera versión */
do $$ begin
  if exists (select 1 from pg_roles where rolname = 'rol_comele') then
    revoke ROL_COMELE from U_ENLACE_GUAYAQUIL;
    if not exists (select 1 from pg_class where relowner = 'rol_comele'::regrole)
       and not exists (select 1 from pg_namespace where nspowner = 'rol_comele'::regrole) then
      begin
        execute 'drop owned by rol_comele';
        execute 'drop role rol_comele';
      exception when others then raise notice 'ROL_COMELE no se pudo borrar: %', sqlerrm;
      end;
    end if;
  end if;
end $$;

/* Comprobación: columnas de la réplica de CLIENTE y tablas del link */
select column_name from information_schema.columns
 where table_schema = 'guayaquil' and table_name = 'cliente' order by ordinal_position;
select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_quito' order by 1;


/*==============================================================*/
/* PARTE C - SERVIDOR QUITO                                      */
/*==============================================================*/

/* La tabla remota cambió de columnas: se vuelve a importar */
drop foreign table if exists LK_GUAYAQUIL.CLIENTE;
drop foreign table if exists LK_GUAYAQUIL.USUARIO_BD_CLIENTE;
import foreign schema GUAYAQUIL limit to (CLIENTE, USUARIO_BD_CLIENTE) from server SRV_GUAYAQUIL into LK_GUAYAQUIL;

select * from LK_GUAYAQUIL.CLIENTE limit 3;
