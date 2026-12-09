/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL - Carga del data warehouse (taller 7.1)   */
/* sp_carga_dw lee las ventas de PROD (Quito) por LK_PROD y      */
/* vuelve a llenar las dimensiones y la tabla de hechos.         */
/*==============================================================*/
set search_path = DWH, public;

create or replace procedure DWH.SP_CARGA_DW()
language plpgsql security definer set search_path = DWH, public as $$
begin
--LIMPIEZA: PRIMERO HECHOS, DESPUES DIMENSIONES
    delete from DWH.HEC_VENTAS;
    delete from DWH.DIM_CLIENTE;
    delete from DWH.DIM_CATEGORIA;
    delete from DWH.DIM_PRODUCTO;
    delete from DWH.DIM_SUCURSAL;
    delete from DWH.DIM_FORMA_PAGO;
    delete from DWH.DIM_TIEMPO;

--DIMENSION CLIENTE
    insert into DWH.DIM_CLIENTE
    select c.CLI_CEDULA, c.CLI_NOMBRES || ' ' || c.CLI_APELLIDOS,
           case c.CLI_TIPO_DOCUMENTO when 'C' then 'CEDULA' else 'PASAPORTE' end,
           c.CLI_PAIS, (c.CLI_FECHA_REGISTRO at time zone 'America/Guayaquil')::date
      from LK_PROD.CLIENTE c;

--DIMENSION CATEGORIA
    insert into DWH.DIM_CATEGORIA select CAT_CODIGO, CAT_DESCRIPCION from LK_PROD.CATEGORIA;

--DIMENSION PRODUCTO
    insert into DWH.DIM_PRODUCTO
    select PRD_CODIGO, CAT_CODIGO, PRD_NOMBRE,
           case PRD_GENERO when 'H' then 'HOMBRE' when 'M' then 'MUJER' else 'UNISEX' end,
           PRD_PRECIO_VENTA
      from LK_PROD.PRODUCTO;

--DIMENSION SUCURSAL (con su ciudad y provincia)
    insert into DWH.DIM_SUCURSAL
    select s.SUC_CODIGO, s.SUC_DESCRIPCION, c.CIU_NOMBRE, p.PRO_DESCRIPCION
      from LK_PROD.SUCURSAL s
      join LK_PROD.CIUDAD c on c.CIU_CODIGO = s.CIU_CODIGO
      join LK_PROD.PROVINCIA p on p.PRO_CODIGO = c.PRO_CODIGO;

--DIMENSION FORMA DE PAGO
    insert into DWH.DIM_FORMA_PAGO values ('TARJETA', 'TARJETA DE DEBITO O CREDITO (PAGO EN LINEA)');
    insert into DWH.DIM_FORMA_PAGO values ('EN TIENDA', 'EFECTIVO AL RETIRAR EN LA SUCURSAL');

--DIMENSION TIEMPO (un registro por cada día con pedidos)
    insert into DWH.DIM_TIEMPO
    select distinct f.FECHA,
           extract(day from f.FECHA),
           extract(month from f.FECHA),
           extract(year from f.FECHA),
           trim(case extract(isodow from f.FECHA) when 1 then 'LUNES' when 2 then 'MARTES' when 3 then 'MIERCOLES'
                when 4 then 'JUEVES' when 5 then 'VIERNES' when 6 then 'SABADO' else 'DOMINGO' end),
           (array['ENERO','FEBRERO','MARZO','ABRIL','MAYO','JUNIO','JULIO','AGOSTO','SEPTIEMBRE','OCTUBRE','NOVIEMBRE','DICIEMBRE'])[extract(month from f.FECHA)],
           extract(quarter from f.FECHA),
           ceil(extract(month from f.FECHA) / 6),
           extract(week from f.FECHA),
           extract(isoyear from f.FECHA),
           extract(year from f.FECHA),
           ceil(extract(day from f.FECHA) / 7),
           extract(doy from f.FECHA),
           case when mod(extract(year from f.FECHA)::int, 400) = 0 then 'S'
                when mod(extract(year from f.FECHA)::int, 100) = 0 then 'N'
                when mod(extract(year from f.FECHA)::int, 4) = 0 then 'S'
                else 'N' end,
           case when extract(isodow from f.FECHA) >= 6 then 'S' else 'N' end,
           extract(day from (date_trunc('month', f.FECHA) + interval '1 month - 1 day'))
      from (select (PED_FECHA at time zone 'America/Guayaquil')::date as FECHA from LK_PROD.PEDIDO) f;

--HECHOS: SOLO PEDIDOS NO CANCELADOS
    insert into DWH.HEC_VENTAS
    select p.PED_NUMERO, (p.PED_FECHA at time zone 'America/Guayaquil')::date, p.CLI_CEDULA, p.SUC_CODIGO,
           d.PRD_CODIGO, r.CAT_CODIGO, g.PAG_FORMA, d.DPE_TALLA, d.DPE_CANTIDAD, d.DPE_PRECIO_UNI,
           (d.DPE_CANTIDAD * d.DPE_PRECIO_UNI) as VTOTPRD,
           round(d.DPE_CANTIDAD * d.DPE_PRECIO_UNI * 0.15, 2) as VIVA,
           round(d.DPE_CANTIDAD * d.DPE_PRECIO_UNI * 1.15, 2) as VTOTAL
      from LK_PROD.PEDIDO p
      join LK_PROD.DETALLE_PEDIDO d on p.PED_NUMERO = d.PED_NUMERO
      join LK_PROD.PRODUCTO r on r.PRD_CODIGO = d.PRD_CODIGO
      join LK_PROD.PAGO g on p.PED_NUMERO = g.PED_NUMERO
     where p.PED_ESTADO <> 'CANCELADO';
end $$;

/* Primera carga */
call DWH.SP_CARGA_DW();

select 'DIM_CLIENTE' tabla, count(*) from DWH.DIM_CLIENTE union all
select 'DIM_CATEGORIA', count(*) from DWH.DIM_CATEGORIA union all
select 'DIM_PRODUCTO', count(*) from DWH.DIM_PRODUCTO union all
select 'DIM_SUCURSAL', count(*) from DWH.DIM_SUCURSAL union all
select 'DIM_FORMA_PAGO', count(*) from DWH.DIM_FORMA_PAGO union all
select 'DIM_TIEMPO', count(*) from DWH.DIM_TIEMPO union all
select 'HEC_VENTAS', count(*) from DWH.HEC_VENTAS;

/*==============================================================*/
/* JOB de carga del DWH: todos los días a las 03:00 de Ecuador   */
/* (08:00 UTC). Para cargar al momento: call dwh.sp_carga_dw();  */
/*==============================================================*/
select cron.schedule('job_carga_dw', '0 8 * * *', 'call dwh.sp_carga_dw()');

select jobid, jobname, schedule, command, active from cron.job;
