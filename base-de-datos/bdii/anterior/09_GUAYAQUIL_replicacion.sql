/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL - Replicación (como el taller 6.3)        */
/* Origen : PROD del servidor Quito (por el link LK_PROD)        */
/* Destino: tablas réplica de COMELE                             */
/* Tipo   : unidireccional, asíncrona, por un job cada minuto    */
/* sp_replicacion hace MERGE (inserta lo nuevo y actualiza lo    */
/* que cambió) y después DELETE de lo que ya no está en Quito.   */
/*==============================================================*/
set search_path = COMELE, public;

create or replace procedure COMELE.SP_REPLICACION()
language plpgsql security definer set search_path = COMELE, public as $$
begin
  --PUNTO 1: CATEGORIA
  merge into COMELE.CATEGORIA c
  using (select CAT_CODIGO, CAT_DESCRIPCION from LK_PROD.CATEGORIA) o
     on (c.CAT_CODIGO = o.CAT_CODIGO)
   when matched and c.CAT_DESCRIPCION is distinct from o.CAT_DESCRIPCION then
        update set CAT_DESCRIPCION = o.CAT_DESCRIPCION
   when not matched then
        insert values (o.CAT_CODIGO, o.CAT_DESCRIPCION);

  --PUNTO 2: PRODUCTO
  merge into COMELE.PRODUCTO p
  using (select * from LK_PROD.PRODUCTO) o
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

  --PUNTO 3: PRODUCTO_TALLA con la existencia total de las tres bodegas
  merge into COMELE.PRODUCTO_TALLA t
  using (select pt.PRD_CODIGO, pt.PTA_TALLA, coalesce(sum(b.PRB_EXISTENCIA), 0)::integer as TOTAL
           from LK_PROD.PRODUCTO_TALLA pt
           left join LK_PROD.PROD_BODGA b on b.PRD_CODIGO = pt.PRD_CODIGO and b.PTA_TALLA = pt.PTA_TALLA
          group by pt.PRD_CODIGO, pt.PTA_TALLA) o
     on (t.PRD_CODIGO = o.PRD_CODIGO and t.PTA_TALLA = o.PTA_TALLA)
   when matched and t.PTA_EXISTENCIA_TOTAL <> o.TOTAL then
        update set PTA_EXISTENCIA_TOTAL = o.TOTAL
   when not matched then
        insert values (o.PRD_CODIGO, o.PTA_TALLA, o.TOTAL);

  --PUNTO 4: SUCURSAL
  merge into COMELE.SUCURSAL s
  using (select SUC_CODIGO, CIU_CODIGO, SUC_DESCRIPCION, SUC_DIRECCION, SUC_HORARIO, SUC_HORA_APERTURA, SUC_HORA_CIERRE from LK_PROD.SUCURSAL) o
     on (s.SUC_CODIGO = o.SUC_CODIGO)
   when matched and (s.CIU_CODIGO, s.SUC_DESCRIPCION, s.SUC_DIRECCION, s.SUC_HORARIO, s.SUC_HORA_APERTURA, s.SUC_HORA_CIERRE)
          is distinct from (o.CIU_CODIGO, o.SUC_DESCRIPCION, o.SUC_DIRECCION, o.SUC_HORARIO, o.SUC_HORA_APERTURA, o.SUC_HORA_CIERRE) then
        update set CIU_CODIGO = o.CIU_CODIGO, SUC_DESCRIPCION = o.SUC_DESCRIPCION, SUC_DIRECCION = o.SUC_DIRECCION,
                   SUC_HORARIO = o.SUC_HORARIO, SUC_HORA_APERTURA = o.SUC_HORA_APERTURA, SUC_HORA_CIERRE = o.SUC_HORA_CIERRE
   when not matched then
        insert values (o.SUC_CODIGO, o.CIU_CODIGO, o.SUC_DESCRIPCION, o.SUC_DIRECCION, o.SUC_HORARIO, o.SUC_HORA_APERTURA, o.SUC_HORA_CIERRE);

  --PUNTO 5: CLIENTE (sin la dirección)
  merge into COMELE.CLIENTE c
  using (select CLI_CEDULA, CLI_USUARIO, CLI_TIPO_DOCUMENTO, CLI_NOMBRES, CLI_APELLIDOS, CLI_CELULAR, CLI_CORREO, CLI_PAIS, CLI_FECHA_REGISTRO
           from LK_PROD.CLIENTE) o
     on (c.CLI_CEDULA = o.CLI_CEDULA)
   when matched and (c.CLI_USUARIO, c.CLI_TIPO_DOCUMENTO, c.CLI_NOMBRES, c.CLI_APELLIDOS, c.CLI_CELULAR, c.CLI_CORREO, c.CLI_PAIS)
          is distinct from (o.CLI_USUARIO, o.CLI_TIPO_DOCUMENTO, o.CLI_NOMBRES, o.CLI_APELLIDOS, o.CLI_CELULAR, o.CLI_CORREO, o.CLI_PAIS) then
        update set CLI_USUARIO = o.CLI_USUARIO, CLI_TIPO_DOCUMENTO = o.CLI_TIPO_DOCUMENTO, CLI_NOMBRES = o.CLI_NOMBRES,
                   CLI_APELLIDOS = o.CLI_APELLIDOS, CLI_CELULAR = o.CLI_CELULAR, CLI_CORREO = o.CLI_CORREO, CLI_PAIS = o.CLI_PAIS
   when not matched then
        insert values (o.CLI_CEDULA, o.CLI_USUARIO, o.CLI_TIPO_DOCUMENTO, o.CLI_NOMBRES, o.CLI_APELLIDOS, o.CLI_CELULAR, o.CLI_CORREO, o.CLI_PAIS, o.CLI_FECHA_REGISTRO);

  --PUNTO 6: DELETE de lo que ya no existe en Quito (primero los hijos)
  delete from COMELE.PRODUCTO_TALLA t
   where not exists (select 1 from LK_PROD.PRODUCTO_TALLA o where o.PRD_CODIGO = t.PRD_CODIGO and o.PTA_TALLA = t.PTA_TALLA);
  delete from COMELE.PROD_CARRITO c
   where not exists (select 1 from LK_PROD.PRODUCTO o where o.PRD_CODIGO = c.PRD_CODIGO);
  delete from COMELE.FAVORITO f
   where not exists (select 1 from LK_PROD.PRODUCTO o where o.PRD_CODIGO = f.PRD_CODIGO);
  delete from COMELE.PRODUCTO p
   where not exists (select 1 from LK_PROD.PRODUCTO o where o.PRD_CODIGO = p.PRD_CODIGO);
  delete from COMELE.CATEGORIA c
   where not exists (select 1 from LK_PROD.CATEGORIA o where o.CAT_CODIGO = c.CAT_CODIGO);
  delete from COMELE.SUCURSAL s
   where not exists (select 1 from LK_PROD.SUCURSAL o where o.SUC_CODIGO = s.SUC_CODIGO);
  delete from COMELE.CLIENTE c
   where not exists (select 1 from LK_PROD.CLIENTE o where o.CLI_CEDULA = c.CLI_CEDULA);
end $$;

/*==============================================================*/
/* Primera carga de las réplicas                                */
/*==============================================================*/
call COMELE.SP_REPLICACION();

select 'CATEGORIA' tabla, count(*) from COMELE.CATEGORIA union all
select 'PRODUCTO', count(*) from COMELE.PRODUCTO union all
select 'PRODUCTO_TALLA', count(*) from COMELE.PRODUCTO_TALLA union all
select 'SUCURSAL', count(*) from COMELE.SUCURSAL union all
select 'CLIENTE', count(*) from COMELE.CLIENTE;

/*==============================================================*/
/* JOB de replicación (pg_cron = DBMS_SCHEDULER de Oracle)       */
/* Se ejecuta cada minuto.                                       */
/*==============================================================*/
create extension if not exists pg_cron with schema pg_catalog;
grant usage on schema cron to postgres;

select cron.schedule('job_replicacion', '* * * * *', 'call comele.sp_replicacion()');

/* Ver el job y sus ejecuciones */
select jobid, jobname, schedule, command, active from cron.job;
select jobid, status, return_message, start_time, end_time
  from cron.job_run_details order by start_time desc limit 10;

/* Para detenerlo o volver a activarlo:
   select cron.unschedule('job_replicacion');
   select cron.schedule('job_replicacion', '* * * * *', 'call comele.sp_replicacion()');
*/
