/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Replicación en los dos sentidos (como el taller 6.3)          */
/*  A. QUITO -> GUAYAQUIL: catálogo, sucursales, transacciones y */
/*     clientes, para que Mall del Sol atienda aunque Quito no   */
/*     responda (sp_replicacion, job cada minuto en Guayaquil).  */
/*  B. GUAYAQUIL -> QUITO: existencias de la bodega de Mall del  */
/*     Sol, para que la tienda muestre el stock sin consultar el */
/*     otro servidor en cada visita (sp_replicar_existencias,    */
/*     job cada minuto en Quito).                                */
/* Tipo: unidireccional en cada sentido, asíncrona, con MERGE    */
/* (inserta lo nuevo y actualiza lo que cambió) y DELETE de lo   */
/* que ya no existe en el origen.                                */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/
set search_path = GUAYAQUIL, public;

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

  --PUNTO 6: CLIENTE (sin la dirección)
  merge into GUAYAQUIL.CLIENTE c
  using (select CLI_CEDULA, CLI_USUARIO, CLI_TIPO_DOCUMENTO, CLI_NOMBRES, CLI_APELLIDOS, CLI_CELULAR, CLI_CORREO, CLI_PAIS, CLI_FECHA_REGISTRO
           from LK_QUITO.CLIENTE) o
     on (c.CLI_CEDULA = o.CLI_CEDULA)
   when matched and (c.CLI_USUARIO, c.CLI_TIPO_DOCUMENTO, c.CLI_NOMBRES, c.CLI_APELLIDOS, c.CLI_CELULAR, c.CLI_CORREO, c.CLI_PAIS)
          is distinct from (o.CLI_USUARIO, o.CLI_TIPO_DOCUMENTO, o.CLI_NOMBRES, o.CLI_APELLIDOS, o.CLI_CELULAR, o.CLI_CORREO, o.CLI_PAIS) then
        update set CLI_USUARIO = o.CLI_USUARIO, CLI_TIPO_DOCUMENTO = o.CLI_TIPO_DOCUMENTO, CLI_NOMBRES = o.CLI_NOMBRES,
                   CLI_APELLIDOS = o.CLI_APELLIDOS, CLI_CELULAR = o.CLI_CELULAR, CLI_CORREO = o.CLI_CORREO, CLI_PAIS = o.CLI_PAIS
   when not matched then
        insert values (o.CLI_CEDULA, o.CLI_USUARIO, o.CLI_TIPO_DOCUMENTO, o.CLI_NOMBRES, o.CLI_APELLIDOS, o.CLI_CELULAR, o.CLI_CORREO, o.CLI_PAIS, o.CLI_FECHA_REGISTRO);

  --PUNTO 7: DELETE de lo que ya no existe en Quito (primero los hijos)
  delete from GUAYAQUIL.PRODUCTO_TALLA t
   where not exists (select 1 from LK_QUITO.PRODUCTO_TALLA o where o.PRD_CODIGO = t.PRD_CODIGO and o.PTA_TALLA = t.PTA_TALLA);
  delete from GUAYAQUIL.PRODUCTO p
   where not exists (select 1 from LK_QUITO.PRODUCTO o where o.PRD_CODIGO = p.PRD_CODIGO);
  delete from GUAYAQUIL.CATEGORIA c
   where not exists (select 1 from LK_QUITO.CATEGORIA o where o.CAT_CODIGO = c.CAT_CODIGO);
  delete from GUAYAQUIL.CLIENTE c
   where not exists (select 1 from LK_QUITO.CLIENTE o where o.CLI_CEDULA = c.CLI_CEDULA);
end $$;

/* Primera carga de las réplicas */
call GUAYAQUIL.SP_REPLICACION();

select 'CATEGORIA' tabla, count(*) from GUAYAQUIL.CATEGORIA union all
select 'PRODUCTO', count(*) from GUAYAQUIL.PRODUCTO union all
select 'PRODUCTO_TALLA', count(*) from GUAYAQUIL.PRODUCTO_TALLA union all
select 'SUCURSAL', count(*) from GUAYAQUIL.SUCURSAL union all
select 'TRANSACCION', count(*) from GUAYAQUIL.TRANSACCION union all
select 'CLIENTE', count(*) from GUAYAQUIL.CLIENTE;

/* JOB de replicación (pg_cron = DBMS_SCHEDULER de Oracle), cada minuto */
create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;
select cron.schedule('job_replicacion', '* * * * *', 'call guayaquil.sp_replicacion()');


/*==============================================================*/
/* PARTE B - SERVIDOR QUITO                                      */
/*==============================================================*/
set search_path = QUITO, public;

create or replace procedure QUITO.SP_REPLICAR_EXISTENCIAS()
language plpgsql security definer set search_path = QUITO, public as $$
begin
  --PUNTO 1: existencias de la bodega de Guayaquil (MERGE)
  merge into QUITO.EXISTENCIA_GUAYAQUIL e
  using (select b.PRD_CODIGO, b.PTA_TALLA, b.BOD_CODIGO, b.PRB_EXISTENCIA from LK_GUAYAQUIL.PROD_BODGA b
          where exists (select 1 from QUITO.PRODUCTO_TALLA t where t.PRD_CODIGO = b.PRD_CODIGO and t.PTA_TALLA = b.PTA_TALLA)) o
     on (e.PRD_CODIGO = o.PRD_CODIGO and e.PTA_TALLA = o.PTA_TALLA and e.BOD_CODIGO = o.BOD_CODIGO)
   when matched and e.PRB_EXISTENCIA <> o.PRB_EXISTENCIA then
        update set PRB_EXISTENCIA = o.PRB_EXISTENCIA, EXG_FECHA_REPLICA = now()
   when not matched then
        insert values (o.PRD_CODIGO, o.PTA_TALLA, o.BOD_CODIGO, o.PRB_EXISTENCIA, now());

  --PUNTO 2: DELETE de lo que ya no existe en Guayaquil
  delete from QUITO.EXISTENCIA_GUAYAQUIL e
   where not exists (select 1 from LK_GUAYAQUIL.PROD_BODGA o
                      where o.PRD_CODIGO = e.PRD_CODIGO and o.PTA_TALLA = e.PTA_TALLA and o.BOD_CODIGO = e.BOD_CODIGO);
end $$;

/* Primera carga */
call QUITO.SP_REPLICAR_EXISTENCIAS();
select count(*) as filas, sum(prb_existencia) as unidades from QUITO.EXISTENCIA_GUAYAQUIL;

/* JOB de replicación de existencias, cada minuto */
create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;
select cron.schedule('job_existencias', '* * * * *', 'call quito.sp_replicar_existencias()');


/*==============================================================*/
/* Ver los jobs y sus ejecuciones (en cada servidor)             */
/*==============================================================*/
-- select jobid, jobname, schedule, command, active from cron.job;
-- select jobid, status, return_message, start_time, end_time from cron.job_run_details order by start_time desc limit 10;
-- Para detener un job: select cron.unschedule('job_replicacion');
