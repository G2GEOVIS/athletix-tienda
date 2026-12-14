/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Control de la replicación y prueba de las dos instancias      */
/* 1. CONTROL_REPLICACION: cada ejecución de la réplica queda    */
/*    registrada (inicio, duración, filas y si hubo error). Los  */
/*    jobs llaman ahora a SP_*_CONTROLADA, que ejecuta la réplica */
/*    y la registra; si falla, el error queda en la tabla y el    */
/*    job sigue en el siguiente minuto.                          */
/* 2. QUITO.FN_VERIFICAR_REPLICACION(): compara Quito con        */
/*    Guayaquil tabla por tabla y dice si las réplicas están     */
/*    iguales.                                                   */
/* 3. QUITO.V_INSTANCIAS: muestra en una sola consulta que Quito */
/*    y Guayaquil son dos instancias de PostgreSQL en máquinas   */
/*    distintas (dirección, hora de arranque y versión).         */
/* Orden: PARTE A en Guayaquil, PARTE B en Quito.                */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

create table if not exists GUAYAQUIL.CONTROL_REPLICACION (
   CRE_CODIGO           BIGINT               generated always as identity,
   CRE_PROCESO          VARCHAR(40)          not null,
   CRE_INICIO           TIMESTAMPTZ          not null,
   CRE_DURACION_MS      INTEGER              not null,
   CRE_ESTADO           VARCHAR(5)           not null
      constraint CKC_CRE_ESTADO_CONTROL_ check (CRE_ESTADO in ('OK','ERROR')),
   CRE_DETALLE          VARCHAR(500)         null,
   constraint PK_CONTROL_REPLICACION primary key (CRE_CODIGO)
);
comment on table GUAYAQUIL.CONTROL_REPLICACION is
'Bitácora de la replicación Quito -> Guayaquil: una fila por ejecución, con su duración, lo que quedó replicado y el error si lo hubo. Guarda los últimos 7 días';
revoke all on GUAYAQUIL.CONTROL_REPLICACION from public, anon, authenticated;
grant select on GUAYAQUIL.CONTROL_REPLICACION to ROL_ADMINISTRADOR;

create or replace procedure GUAYAQUIL.SP_REPLICACION_CONTROLADA()
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
declare
  v_inicio timestamptz := clock_timestamp();
begin
  begin
    call GUAYAQUIL.SP_REPLICACION();
    insert into GUAYAQUIL.CONTROL_REPLICACION (CRE_PROCESO, CRE_INICIO, CRE_DURACION_MS, CRE_ESTADO, CRE_DETALLE)
    values ('SP_REPLICACION', v_inicio, (extract(epoch from clock_timestamp() - v_inicio) * 1000)::int, 'OK',
            (select count(*) from GUAYAQUIL.CATEGORIA) || ' categorías, ' || (select count(*) from GUAYAQUIL.PRODUCTO) || ' productos, '
            || (select count(*) from GUAYAQUIL.PRODUCTO_TALLA) || ' tallas, ' || (select count(*) from GUAYAQUIL.SUCURSAL) || ' sucursales, '
            || (select count(*) from GUAYAQUIL.CLIENTE) || ' clientes');
  exception when others then
    insert into GUAYAQUIL.CONTROL_REPLICACION (CRE_PROCESO, CRE_INICIO, CRE_DURACION_MS, CRE_ESTADO, CRE_DETALLE)
    values ('SP_REPLICACION', v_inicio, (extract(epoch from clock_timestamp() - v_inicio) * 1000)::int, 'ERROR', left(sqlerrm, 500));
  end;
  delete from GUAYAQUIL.CONTROL_REPLICACION where CRE_INICIO < now() - interval '7 days';
end $$;

/* El job ahora deja registro de cada ejecución */
select cron.alter_job((select jobid from cron.job where jobname = 'job_replicacion'),
                      command := 'call guayaquil.sp_replicacion_controlada()');

/* La función para SQL Developer (script 18) también queda registrada */
create or replace function GUAYAQUIL.FN_REPLICAR_AHORA() returns text
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
begin
  call GUAYAQUIL.SP_REPLICACION_CONTROLADA();
  return (select CRE_ESTADO || ': ' || coalesce(CRE_DETALLE, '') || ' (' || CRE_DURACION_MS || ' ms)'
            from GUAYAQUIL.CONTROL_REPLICACION order by CRE_CODIGO desc limit 1);
end $$;

/* Datos de esta instancia, para compararla con la de Quito */
create or replace view GUAYAQUIL.V_INSTANCIA as
select 'GUAYAQUIL'::varchar(10) as SERVIDOR,
       'umujfngetzifneqerirl'::varchar(30) as PROYECTO,
       host(inet_server_addr())::varchar(60) as DIRECCION_IP,
       pg_postmaster_start_time() as ENCENDIDA_DESDE,
       current_setting('server_version')::varchar(40) as VERSION,
       (select count(*) from pg_stat_activity)::integer as CONEXIONES;
revoke all on GUAYAQUIL.V_INSTANCIA from public, anon, authenticated;
grant select on GUAYAQUIL.V_INSTANCIA to ROL_FRAGMENTO_GUAYAQUIL, ROL_ADMINISTRADOR;

call GUAYAQUIL.SP_REPLICACION_CONTROLADA();
select * from GUAYAQUIL.CONTROL_REPLICACION order by CRE_CODIGO desc limit 3;


/*==============================================================*/
/* PARTE B - SERVIDOR QUITO                                      */
/*==============================================================*/

create table if not exists QUITO.CONTROL_REPLICACION (
   CRE_CODIGO           BIGINT               generated always as identity,
   CRE_PROCESO          VARCHAR(40)          not null,
   CRE_INICIO           TIMESTAMPTZ          not null,
   CRE_DURACION_MS      INTEGER              not null,
   CRE_ESTADO           VARCHAR(5)           not null
      constraint CKC_CRE_ESTADO_CONTROL_ check (CRE_ESTADO in ('OK','ERROR')),
   CRE_DETALLE          VARCHAR(500)         null,
   constraint PK_CONTROL_REPLICACION primary key (CRE_CODIGO)
);
comment on table QUITO.CONTROL_REPLICACION is
'Bitácora de la replicación Guayaquil -> Quito (existencias de B003): una fila por ejecución. Guarda los últimos 7 días';
revoke all on QUITO.CONTROL_REPLICACION from public, anon, authenticated;
grant select on QUITO.CONTROL_REPLICACION to ROL_ADMINISTRADOR;

create or replace procedure QUITO.SP_REPLICAR_EXISTENCIAS_CONTROLADA()
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_inicio timestamptz := clock_timestamp();
begin
  begin
    call QUITO.SP_REPLICAR_EXISTENCIAS();
    insert into QUITO.CONTROL_REPLICACION (CRE_PROCESO, CRE_INICIO, CRE_DURACION_MS, CRE_ESTADO, CRE_DETALLE)
    values ('SP_REPLICAR_EXISTENCIAS', v_inicio, (extract(epoch from clock_timestamp() - v_inicio) * 1000)::int, 'OK',
            (select count(*) from QUITO.EXISTENCIA_GUAYAQUIL) || ' tallas de B003 con '
            || coalesce((select sum(PRB_EXISTENCIA) from QUITO.EXISTENCIA_GUAYAQUIL), 0) || ' unidades');
  exception when others then
    insert into QUITO.CONTROL_REPLICACION (CRE_PROCESO, CRE_INICIO, CRE_DURACION_MS, CRE_ESTADO, CRE_DETALLE)
    values ('SP_REPLICAR_EXISTENCIAS', v_inicio, (extract(epoch from clock_timestamp() - v_inicio) * 1000)::int, 'ERROR', left(sqlerrm, 500));
  end;
  delete from QUITO.CONTROL_REPLICACION where CRE_INICIO < now() - interval '7 days';
end $$;

select cron.alter_job((select jobid from cron.job where jobname = 'job_existencias'),
                      command := 'call quito.sp_replicar_existencias_controlada()');

create or replace function QUITO.FN_REPLICAR_EXISTENCIAS_AHORA() returns text
language plpgsql security definer set search_path = QUITO, public as $$
begin
  call QUITO.SP_REPLICAR_EXISTENCIAS_CONTROLADA();
  return (select CRE_ESTADO || ': ' || coalesce(CRE_DETALLE, '') || ' (' || CRE_DURACION_MS || ' ms)'
            from QUITO.CONTROL_REPLICACION order by CRE_CODIGO desc limit 1);
end $$;

/*--------------------------------------------------------------*/
/* Verificación: ¿las réplicas están iguales al original?       */
/* Cuenta las filas de cada lado y las diferencias exactas      */
/* (lo que está en un lado y no en el otro).                    */
/*--------------------------------------------------------------*/
drop foreign table if exists LK_GUAYAQUIL.V_INSTANCIA;
drop foreign table if exists LK_GUAYAQUIL.CONTROL_REPLICACION;
import foreign schema GUAYAQUIL limit to (V_INSTANCIA, CONTROL_REPLICACION) from server SRV_GUAYAQUIL into LK_GUAYAQUIL;

create or replace function QUITO.FN_VERIFICAR_REPLICACION()
returns table (TABLA varchar, SENTIDO varchar, FILAS_ORIGEN bigint, FILAS_REPLICA bigint, DIFERENCIAS bigint, ESTADO varchar)
language plpgsql security definer set search_path = QUITO, public as $$
begin
  return query
  select t.a, t.b, t.c, t.d, t.e,
         (case when t.e = 0 and t.c = t.d then 'IGUAL' else 'DIFERENTE (se corrige en la siguiente ejecución del job)' end)::varchar
    from (
  select 'CATEGORIA'::varchar, 'QUITO -> GUAYAQUIL'::varchar,
         (select count(*) from QUITO.CATEGORIA), (select count(*) from LK_GUAYAQUIL.CATEGORIA),
         (select count(*) from ((select CAT_CODIGO, CAT_DESCRIPCION from QUITO.CATEGORIA except select CAT_CODIGO, CAT_DESCRIPCION from LK_GUAYAQUIL.CATEGORIA)
                          union all (select CAT_CODIGO, CAT_DESCRIPCION from LK_GUAYAQUIL.CATEGORIA except select CAT_CODIGO, CAT_DESCRIPCION from QUITO.CATEGORIA)) x)
  union all
  select 'PRODUCTO', 'QUITO -> GUAYAQUIL',
         (select count(*) from QUITO.PRODUCTO), (select count(*) from LK_GUAYAQUIL.PRODUCTO),
         (select count(*) from ((select PRD_CODIGO, PRD_NOMBRE, PRD_PRECIO_VENTA, PRD_VISIBLE from QUITO.PRODUCTO except select PRD_CODIGO, PRD_NOMBRE, PRD_PRECIO_VENTA, PRD_VISIBLE from LK_GUAYAQUIL.PRODUCTO)
                          union all (select PRD_CODIGO, PRD_NOMBRE, PRD_PRECIO_VENTA, PRD_VISIBLE from LK_GUAYAQUIL.PRODUCTO except select PRD_CODIGO, PRD_NOMBRE, PRD_PRECIO_VENTA, PRD_VISIBLE from QUITO.PRODUCTO)) x)
  union all
  select 'PRODUCTO_TALLA', 'QUITO -> GUAYAQUIL',
         (select count(*) from QUITO.PRODUCTO_TALLA), (select count(*) from LK_GUAYAQUIL.PRODUCTO_TALLA),
         (select count(*) from ((select PRD_CODIGO, PTA_TALLA from QUITO.PRODUCTO_TALLA except select PRD_CODIGO, PTA_TALLA from LK_GUAYAQUIL.PRODUCTO_TALLA)
                          union all (select PRD_CODIGO, PTA_TALLA from LK_GUAYAQUIL.PRODUCTO_TALLA except select PRD_CODIGO, PTA_TALLA from QUITO.PRODUCTO_TALLA)) x)
  union all
  select 'SUCURSAL', 'QUITO -> GUAYAQUIL',
         (select count(*) from QUITO.SUCURSAL), (select count(*) from LK_GUAYAQUIL.SUCURSAL),
         (select count(*) from ((select SUC_CODIGO, SUC_DESCRIPCION from QUITO.SUCURSAL except select SUC_CODIGO, SUC_DESCRIPCION from LK_GUAYAQUIL.SUCURSAL)
                          union all (select SUC_CODIGO, SUC_DESCRIPCION from LK_GUAYAQUIL.SUCURSAL except select SUC_CODIGO, SUC_DESCRIPCION from QUITO.SUCURSAL)) x)
  union all
  select 'TRANSACCION', 'QUITO -> GUAYAQUIL',
         (select count(*) from QUITO.TRANSACCION), (select count(*) from LK_GUAYAQUIL.TRANSACCION),
         (select count(*) from ((select TRN_CODIGO from QUITO.TRANSACCION except select TRN_CODIGO from LK_GUAYAQUIL.TRANSACCION)
                          union all (select TRN_CODIGO from LK_GUAYAQUIL.TRANSACCION except select TRN_CODIGO from QUITO.TRANSACCION)) x)
  union all
  select 'CLIENTE (fragmento vertical)', 'QUITO -> GUAYAQUIL',
         (select count(*) from QUITO.CLIENTE), (select count(*) from LK_GUAYAQUIL.CLIENTE),
         (select count(*) from ((select CLI_CEDULA, CLI_NOMBRES, CLI_APELLIDOS from QUITO.CLIENTE except select CLI_CEDULA, CLI_NOMBRES, CLI_APELLIDOS from LK_GUAYAQUIL.CLIENTE)
                          union all (select CLI_CEDULA, CLI_NOMBRES, CLI_APELLIDOS from LK_GUAYAQUIL.CLIENTE except select CLI_CEDULA, CLI_NOMBRES, CLI_APELLIDOS from QUITO.CLIENTE)) x)
  union all
  select 'USUARIO_BD_CLIENTE', 'QUITO -> GUAYAQUIL',
         (select count(*) from QUITO.USUARIO_BD_CLIENTE), (select count(*) from LK_GUAYAQUIL.USUARIO_BD_CLIENTE),
         (select count(*) from ((select UBC_USUARIO, CLI_CEDULA from QUITO.USUARIO_BD_CLIENTE except select UBC_USUARIO, CLI_CEDULA from LK_GUAYAQUIL.USUARIO_BD_CLIENTE)
                          union all (select UBC_USUARIO, CLI_CEDULA from LK_GUAYAQUIL.USUARIO_BD_CLIENTE except select UBC_USUARIO, CLI_CEDULA from QUITO.USUARIO_BD_CLIENTE)) x)
  union all
  select 'EXISTENCIAS B003', 'GUAYAQUIL -> QUITO',
         (select count(*) from LK_GUAYAQUIL.PROD_BODGA where BOD_CODIGO = 'B003'), (select count(*) from QUITO.EXISTENCIA_GUAYAQUIL),
         (select count(*) from ((select PRD_CODIGO, PTA_TALLA, PRB_EXISTENCIA from LK_GUAYAQUIL.PROD_BODGA where BOD_CODIGO = 'B003' except select PRD_CODIGO, PTA_TALLA, PRB_EXISTENCIA from QUITO.EXISTENCIA_GUAYAQUIL)
                          union all (select PRD_CODIGO, PTA_TALLA, PRB_EXISTENCIA from QUITO.EXISTENCIA_GUAYAQUIL except select PRD_CODIGO, PTA_TALLA, PRB_EXISTENCIA from LK_GUAYAQUIL.PROD_BODGA where BOD_CODIGO = 'B003')) x)
    ) as t(a, b, c, d, e);
end $$;

/* La misma verificación como vista, para consultarla como una tabla */
create or replace view QUITO.V_VERIFICAR_REPLICACION as
select * from QUITO.FN_VERIFICAR_REPLICACION();

revoke all on function QUITO.FN_VERIFICAR_REPLICACION() from public, anon, authenticated;
revoke all on QUITO.V_VERIFICAR_REPLICACION from public, anon, authenticated;
grant execute on function QUITO.FN_VERIFICAR_REPLICACION() to ROL_ADMINISTRADOR;
grant select on QUITO.V_VERIFICAR_REPLICACION to ROL_ADMINISTRADOR;

/* Las dos instancias, una al lado de la otra */
create or replace view QUITO.V_INSTANCIAS as
select 'QUITO'::varchar(10) as SERVIDOR,
       'baisrbbblgwaghqnhsow'::varchar(30) as PROYECTO,
       host(inet_server_addr())::varchar(60) as DIRECCION_IP,
       pg_postmaster_start_time() as ENCENDIDA_DESDE,
       current_setting('server_version')::varchar(40) as VERSION,
       (select count(*) from pg_stat_activity)::integer as CONEXIONES
union all
select SERVIDOR, PROYECTO, DIRECCION_IP, ENCENDIDA_DESDE, VERSION, CONEXIONES from LK_GUAYAQUIL.V_INSTANCIA;
revoke all on QUITO.V_INSTANCIAS from public, anon, authenticated;
grant select on QUITO.V_INSTANCIAS to ROL_ADMINISTRADOR;

call QUITO.SP_REPLICAR_EXISTENCIAS_CONTROLADA();

/* Comprobación */
select * from QUITO.V_INSTANCIAS;
select * from QUITO.V_VERIFICAR_REPLICACION;
