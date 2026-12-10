/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL - Carga del data warehouse (taller 7.1)   */
/*  SP_CARGA_DW         : vuelve a llenar las dimensiones y      */
/*                        HEC_VENTAS con las ventas de las TRES  */
/*                        sucursales: fragmento Quito por el link*/
/*                        LK_QUITO + fragmento Guayaquil local.  */
/*  SP_CARGA_INVENTARIO : foto diaria de la existencia de cada   */
/*                        talla en cada bodega (HEC_INVENTARIO), */
/*                        se acumula un registro por día.        */
/*==============================================================*/
set search_path = DWH, public;

create or replace procedure DWH.SP_CARGA_DW()
language plpgsql security definer set search_path = DWH, public as $$
declare
  v_iva numeric;
begin
--LIMPIEZA: PRIMERO HECHOS, DESPUES DIMENSIONES
    delete from DWH.HEC_VENTAS;
    delete from DWH.DIM_CLIENTE;
    delete from DWH.DIM_CATEGORIA;
    delete from DWH.DIM_PRODUCTO;
    delete from DWH.DIM_SUCURSAL;
    delete from DWH.DIM_FORMA_PAGO;
    delete from DWH.DIM_TIEMPO;
    delete from DWH.DIM_HORA;

    select EMP_IVA into v_iva from LK_QUITO.EMPRESA limit 1;

--VENTAS DE LOS DOS FRAGMENTOS (Quito por el link + Guayaquil local)
    drop table if exists TMP_VENTAS;
    create temporary table TMP_VENTAS on commit drop as
    select 'QUITO'::varchar as SERVIDOR, p.PED_NUMERO, p.PED_FECHA, p.CLI_CEDULA, p.SUC_CODIGO, p.PED_ESTADO,
           d.PRD_CODIGO, d.DPE_TALLA, d.DPE_CANTIDAD, d.DPE_PRECIO_UNI,
           (select g.PAG_FORMA from LK_QUITO.PAGO g where g.PED_NUMERO = p.PED_NUMERO order by g.PAG_CODIGO limit 1) as PAG_FORMA
      from LK_QUITO.PEDIDO p join LK_QUITO.DETALLE_PEDIDO d on d.PED_NUMERO = p.PED_NUMERO
    union all
    select 'GUAYAQUIL', p.PED_NUMERO, p.PED_FECHA, p.CLI_CEDULA, p.SUC_CODIGO, p.PED_ESTADO,
           d.PRD_CODIGO, d.DPE_TALLA, d.DPE_CANTIDAD, d.DPE_PRECIO_UNI,
           (select g.PAG_FORMA from GUAYAQUIL.PAGO g where g.PED_NUMERO = p.PED_NUMERO order by g.PAG_CODIGO limit 1)
      from GUAYAQUIL.PEDIDO p join GUAYAQUIL.DETALLE_PEDIDO d on d.PED_NUMERO = p.PED_NUMERO;

--DIMENSION CLIENTE (con cuántos pedidos hizo y si es cliente frecuente)
    insert into DWH.DIM_CLIENTE
    select c.CLI_CEDULA, c.CLI_NOMBRES || ' ' || c.CLI_APELLIDOS,
           case c.CLI_TIPO_DOCUMENTO when 'C' then 'CEDULA' else 'PASAPORTE' end,
           c.CLI_PAIS, (c.CLI_FECHA_REGISTRO at time zone 'America/Guayaquil')::date,
           coalesce(n.PEDIDOS, 0),
           case when coalesce(n.PEDIDOS, 0) >= 2 then 'S' else 'N' end
      from LK_QUITO.CLIENTE c
      left join (select CLI_CEDULA, count(distinct PED_NUMERO) as PEDIDOS from TMP_VENTAS
                  where PED_ESTADO <> 'CANCELADO' group by CLI_CEDULA) n on n.CLI_CEDULA = c.CLI_CEDULA;

--DIMENSION CATEGORIA
    insert into DWH.DIM_CATEGORIA select CAT_CODIGO, CAT_DESCRIPCION from LK_QUITO.CATEGORIA;

--DIMENSION PRODUCTO
    insert into DWH.DIM_PRODUCTO
    select PRD_CODIGO, CAT_CODIGO, PRD_NOMBRE,
           case PRD_GENERO when 'H' then 'HOMBRE' when 'M' then 'MUJER' else 'UNISEX' end,
           PRD_PRECIO_VENTA, PRD_STOCK_MIN
      from LK_QUITO.PRODUCTO;

--DIMENSION SUCURSAL (con su ciudad, provincia y el servidor de sus datos)
    insert into DWH.DIM_SUCURSAL
    select s.SUC_CODIGO, s.SUC_DESCRIPCION, c.CIU_NOMBRE, p.PRO_DESCRIPCION,
           case c.CIU_CODIGO when 'UIO' then 'QUITO' else 'GUAYAQUIL' end
      from LK_QUITO.SUCURSAL s
      join LK_QUITO.CIUDAD c on c.CIU_CODIGO = s.CIU_CODIGO
      join LK_QUITO.PROVINCIA p on p.PRO_CODIGO = c.PRO_CODIGO;

--DIMENSION FORMA DE PAGO
    insert into DWH.DIM_FORMA_PAGO values ('TARJETA', 'TARJETA DE DEBITO O CREDITO (PAGO EN LINEA)');
    insert into DWH.DIM_FORMA_PAGO values ('EN TIENDA', 'EFECTIVO AL RETIRAR EN LA SUCURSAL');

--DIMENSION HORA (0 a 23, franja del día y si la tienda está abierta: 10:00 a 21:00)
    insert into DWH.DIM_HORA
    select h,
           case when h < 6 then 'MADRUGADA' when h < 12 then 'MAÑANA' when h < 19 then 'TARDE' else 'NOCHE' end,
           case when h between 10 and 20 then 'S' else 'N' end
      from generate_series(0, 23) h;

--DIMENSION TIEMPO (un registro por cada día con pedidos o con foto de inventario)
    insert into DWH.DIM_TIEMPO
    select f.FECHA,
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
      from (select (PED_FECHA at time zone 'America/Guayaquil')::date as FECHA from TMP_VENTAS
            union
            select FECHA from DWH.HEC_INVENTARIO) f;

--HECHOS: TODAS LAS VENTAS (las canceladas quedan marcadas con CANCELADO = 'S')
    insert into DWH.HEC_VENTAS
    select v.PED_NUMERO,
           (v.PED_FECHA at time zone 'America/Guayaquil')::date,
           extract(hour from (v.PED_FECHA at time zone 'America/Guayaquil')),
           v.CLI_CEDULA, v.SUC_CODIGO, v.PRD_CODIGO, r.CAT_CODIGO, v.PAG_FORMA, v.PED_ESTADO,
           case when v.PED_ESTADO = 'CANCELADO' then 'S' else 'N' end,
           v.DPE_TALLA, v.DPE_CANTIDAD, v.DPE_PRECIO_UNI,
           (v.DPE_CANTIDAD * v.DPE_PRECIO_UNI) as VTOTPRD,
           round(v.DPE_CANTIDAD * v.DPE_PRECIO_UNI * v_iva, 2) as VIVA,
           round(v.DPE_CANTIDAD * v.DPE_PRECIO_UNI * (1 + v_iva), 2) as VTOTAL
      from TMP_VENTAS v
      join DWH.DIM_PRODUCTO r on r.PRD_CODIGO = v.PRD_CODIGO;

--BITÁCORA DE LA CARGA
    insert into DWH.CONTROL_CARGA values ('SP_CARGA_DW', now(), (select count(*) from DWH.HEC_VENTAS));
end $$;

/*==============================================================*/
/* SP_CARGA_INVENTARIO: foto del día de las 3 bodegas           */
/* VENDIDAS_30_DIAS = ventas menos cancelaciones del último mes */
/* (B001 y B002 por el link, B003 local). Si se corre dos veces */
/* el mismo día, se reemplaza la foto de ese día.               */
/*==============================================================*/
create or replace procedure DWH.SP_CARGA_INVENTARIO()
language plpgsql security definer set search_path = DWH, public as $$
declare
  v_hoy date := (now() at time zone 'America/Guayaquil')::date;
begin
    delete from DWH.HEC_INVENTARIO where FECHA = v_hoy;

    insert into DWH.HEC_INVENTARIO
    select v_hoy, b.SUC_CODIGO, e.BOD_CODIGO, e.PRD_CODIGO, p.CAT_CODIGO, e.PTA_TALLA, e.PRB_EXISTENCIA, p.PRD_STOCK_MIN,
           case when e.PRB_EXISTENCIA <= p.PRD_STOCK_MIN then 'S' else 'N' end,
           coalesce(v.UNIDADES, 0)
      from (select PRD_CODIGO, PTA_TALLA, BOD_CODIGO, PRB_EXISTENCIA from LK_QUITO.PROD_BODGA
            union all
            select PRD_CODIGO, PTA_TALLA, BOD_CODIGO, PRB_EXISTENCIA from GUAYAQUIL.PROD_BODGA) e
      join (select BOD_CODIGO, SUC_CODIGO from LK_QUITO.BODEGA
            union all
            select BOD_CODIGO, SUC_CODIGO from GUAYAQUIL.BODEGA) b on b.BOD_CODIGO = e.BOD_CODIGO
      join GUAYAQUIL.PRODUCTO p on p.PRD_CODIGO = e.PRD_CODIGO
      left join (select BOD_CODIGO, PRD_CODIGO, PTA_TALLA,
                        sum(case when TRN_CODIGO = 'VENTA' then KRD_CANTIDAD else -KRD_CANTIDAD end) as UNIDADES
                   from (select BOD_CODIGO, PRD_CODIGO, PTA_TALLA, KRD_CANTIDAD, KRD_FECHA, TRN_CODIGO from LK_QUITO.KARDEX
                         union all
                         select BOD_CODIGO, PRD_CODIGO, PTA_TALLA, KRD_CANTIDAD, KRD_FECHA, TRN_CODIGO from GUAYAQUIL.KARDEX) k
                  where k.TRN_CODIGO in ('VENTA', 'CANCELACION') and k.KRD_FECHA >= now() - interval '30 days'
                  group by 1, 2, 3) v
             on v.BOD_CODIGO = e.BOD_CODIGO and v.PRD_CODIGO = e.PRD_CODIGO and v.PTA_TALLA = e.PTA_TALLA;

    insert into DWH.CONTROL_CARGA values ('SP_CARGA_INVENTARIO', now(), (select count(*) from DWH.HEC_INVENTARIO where FECHA = v_hoy));
end $$;

/* Primera carga: primero la foto del inventario (para que su fecha entre en DIM_TIEMPO) */
call DWH.SP_CARGA_INVENTARIO();
call DWH.SP_CARGA_DW();

select 'DIM_CLIENTE' tabla, count(*) from DWH.DIM_CLIENTE union all
select 'DIM_CATEGORIA', count(*) from DWH.DIM_CATEGORIA union all
select 'DIM_PRODUCTO', count(*) from DWH.DIM_PRODUCTO union all
select 'DIM_SUCURSAL', count(*) from DWH.DIM_SUCURSAL union all
select 'DIM_FORMA_PAGO', count(*) from DWH.DIM_FORMA_PAGO union all
select 'DIM_TIEMPO', count(*) from DWH.DIM_TIEMPO union all
select 'DIM_HORA', count(*) from DWH.DIM_HORA union all
select 'HEC_VENTAS', count(*) from DWH.HEC_VENTAS union all
select 'HEC_INVENTARIO', count(*) from DWH.HEC_INVENTARIO;

/*==============================================================*/
/* JOBS del DWH: cada hora, para que el dashboard del            */
/* administrador muestre datos del día.                          */
/*  job_carga_inventario: minuto 3 de cada hora (foto del día)   */
/*  job_carga_dw        : minuto 5 de cada hora                  */
/* Para cargar al momento: call dwh.sp_carga_inventario();       */
/*                         call dwh.sp_carga_dw();               */
/*==============================================================*/
select cron.schedule('job_carga_inventario', '3 * * * *', 'call dwh.sp_carga_inventario()');
select cron.schedule('job_carga_dw', '5 * * * *', 'call dwh.sp_carga_dw()');

select jobid, jobname, schedule, command, active from cron.job;
