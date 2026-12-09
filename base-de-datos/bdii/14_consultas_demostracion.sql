/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Consultas para la presentación (en orden)                     */
/* Cada bloque dice en qué servidor se ejecuta: [QUITO] o        */
/* [GUAYAQUIL]. Los bloques DO terminan con un error a propósito */
/* (PRUEBA_OK) para que la prueba se deshaga y no quede basura.  */
/*==============================================================*/


/*==============================================================*/
/* 1. MODELO DE DATOS (diccionario de datos)                     */
/*==============================================================*/
--[QUITO] tablas del esquema QUITO (equivale a SELECT * FROM TAB)
select table_name from information_schema.tables where table_schema = 'quito' and table_type = 'BASE TABLE' order by 1;

--[QUITO] columnas de una tabla (equivale a DESC PEDIDO)
select column_name, data_type, character_maximum_length, is_nullable
  from information_schema.columns where table_schema = 'quito' and table_name = 'pedido' order by ordinal_position;

--[QUITO] restricciones (equivale a USER_CONSTRAINTS). Los CKC_..._PEDIDO y _BODEGA son los que definen el fragmento
select conrelid::regclass as tabla, conname as restriccion, pg_get_constraintdef(oid) as definicion
  from pg_constraint where connamespace = 'quito'::regnamespace order by 1, 2;

--[QUITO] comentarios de las tablas
select c.relname as tabla, obj_description(c.oid) as comentario
  from pg_class c where c.relnamespace = 'quito'::regnamespace and c.relkind = 'r' order by 1;

--[GUAYAQUIL] tablas del fragmento, réplicas y DWH
select table_schema, table_name from information_schema.tables where table_schema in ('guayaquil', 'dwh') order by 1, 2;


/*==============================================================*/
/* 2. DOS SERVIDORES Y DATABASE LINKS                            */
/*==============================================================*/
--[CADA SERVIDOR] identidad del servidor (es distinta en cada proyecto)
select inet_server_addr() as ip_servidor, current_database() as base, version();

--[CADA SERVIDOR] links creados (equivale a DBA_DB_LINKS)
select srvname as servidor, srvoptions as opciones from pg_foreign_server;
select foreign_table_schema, foreign_table_name from information_schema.foreign_tables order by 1, 2;

--[QUITO] consultar Guayaquil desde Quito (equivale a select * from pedido@lk_guayaquil)
select ped_numero, cli_cedula, suc_codigo, ped_estado, ped_total from lk_guayaquil.pedido order by ped_numero;

--[GUAYAQUIL] consultar Quito desde Guayaquil
select ped_numero, cli_cedula, suc_codigo, ped_estado, ped_total from lk_quito.pedido order by ped_numero;


/*==============================================================*/
/* 3. FRAGMENTACIÓN HORIZONTAL POR CIUDAD                        */
/*==============================================================*/
--[QUITO] cada fragmento solo tiene los pedidos y bodegas de su ciudad
select 'QUITO' fragmento, suc_codigo, count(*) pedidos from quito.pedido group by suc_codigo
union all
select 'GUAYAQUIL', suc_codigo, count(*) from lk_guayaquil.pedido group by suc_codigo
order by 1, 2;

select 'QUITO' fragmento, bod_codigo, sum(prb_existencia) unidades from quito.prod_bodga group by bod_codigo
union all
select 'GUAYAQUIL', bod_codigo, sum(prb_existencia) from lk_guayaquil.prod_bodga group by bod_codigo
order by 1, 2;

--[QUITO] reconstrucción de la tabla global con la VISTA (unión de los fragmentos)
select pg_get_viewdef('quito.v_pedido'::regclass, true);
select ped_numero, suc_codigo, cli_cedula, ped_estado, ped_total from quito.v_pedido order by ped_fecha desc;

--[QUITO] el CHECK del fragmento no deja guardar un pedido de Guayaquil en Quito -> error
insert into quito.pedido (suc_codigo, cli_cedula, ped_subtotal, ped_iva, ped_total, ped_codigo_retiro, ped_hora_retiro)
select 'SUC003', cli_cedula, 1, 0.15, 1.15, 'ABC123', now() + interval '1 hour' from quito.cliente limit 1;


/*==============================================================*/
/* 4. INTEGRIDAD REFERENCIAL DISTRIBUIDA (error forzado)         */
/*==============================================================*/
--[GUAYAQUIL] pedido de un cliente que NO existe en Quito -> error del disparador TIB_PEDIDO
insert into guayaquil.pedido (suc_codigo, cli_cedula, ped_subtotal, ped_iva, ped_total, ped_codigo_retiro, ped_hora_retiro)
values ('SUC003', '9999999999', 1, 0.15, 1.15, 'ABC123', now() + interval '1 hour');

--[GUAYAQUIL] stock de un producto que NO existe en Quito -> error de TIB_PROD_BODGA
insert into guayaquil.prod_bodga values ('NOEXISTE', 'U', 'B003', 5);


/*==============================================================*/
/* 5. TRANSACCIÓN DISTRIBUIDA: compra con retiro en Mall del Sol */
/*==============================================================*/
--[QUITO] stock de una talla en las tres bodegas ANTES de la compra
select e.bod_codigo, e.prb_existencia from quito.v_existencia e where e.prd_codigo = 'LR' and e.pta_talla = '40' order by 1;

--[QUITO] compra: el pedido se crea en GUAYAQUIL y el stock baja en B003, todo desde Quito
DO $$
declare
  v_cedula varchar;
  v_numero integer;
  v_antes  integer;
  v_despues integer;
begin
  select cli_cedula into v_cedula from quito.cliente order by cli_fecha_registro limit 1;
  select prb_existencia into v_antes from lk_guayaquil.prod_bodga where prd_codigo = 'LR' and pta_talla = '40';
  call quito.sp_registrar_pedido(v_cedula, 'SUC003', '[{"producto":"LR","talla":"40","cantidad":1}]', gen_random_uuid(), null, v_numero);
  select prb_existencia into v_despues from lk_guayaquil.prod_bodga where prd_codigo = 'LR' and pta_talla = '40';
  raise notice 'PEDIDO % CREADO EN GUAYAQUIL. STOCK B003: % -> %', v_numero, v_antes, v_despues;
  raise exception 'PRUEBA_OK: se deshace todo en los dos servidores';
end $$;

--[QUITO] si un producto no tiene stock suficiente, NADA se guarda en ningún servidor
DO $$
declare
  v_cedula varchar;
  v_numero integer;
begin
  select cli_cedula into v_cedula from quito.cliente order by cli_fecha_registro limit 1;
  call quito.sp_registrar_pedido(v_cedula, 'SUC003', '[{"producto":"LR","talla":"40","cantidad":9999}]', gen_random_uuid(), null, v_numero);
end $$;

--[QUITO] cancelar un pedido de Guayaquil devuelve el stock a B003 (CANCELACION en el kardex de Guayaquil)
-- call quito.sp_cambiar_estado(<numero_pedido_guayaquil>, 'CANCELADO');


/*==============================================================*/
/* 6. CONTROL DE CONCURRENCIA                                    */
/*==============================================================*/
--[QUITO] sesión 1: bloquea una fila del stock (como hace sp_movimiento_stock con FOR UPDATE)
-- begin;
-- select * from quito.prod_bodga where prd_codigo = 'LR' and pta_talla = '40' and bod_codigo = 'B001' for update;
--[QUITO] sesión 2: intenta cambiar la misma fila y se queda esperando
-- update quito.prod_bodga set prb_existencia = prb_existencia - 1 where prd_codigo = 'LR' and pta_talla = '40' and bod_codigo = 'B001';
--[QUITO] sesión 3: quién bloquea a quién (equivale a V$SESSION / V$LOCK)
select pid, usename, state, wait_event_type, pg_blocking_pids(pid) as bloqueado_por, left(query, 60) as consulta
  from pg_stat_activity where datname = current_database() and state <> 'idle';
-- sesión 1: commit;   (la sesión 2 continúa)


/*==============================================================*/
/* 7. REPLICACIÓN EN LOS DOS SENTIDOS                            */
/*==============================================================*/
--[GUAYAQUIL] réplicas QUITO -> GUAYAQUIL: comparación con el origen
select 'PRODUCTO' tabla, (select count(*) from lk_quito.producto) origen, (select count(*) from guayaquil.producto) replica union all
select 'PRODUCTO_TALLA', (select count(*) from lk_quito.producto_talla), (select count(*) from guayaquil.producto_talla) union all
select 'CLIENTE', (select count(*) from lk_quito.cliente), (select count(*) from guayaquil.cliente) union all
select 'SUCURSAL', (select count(*) from lk_quito.sucursal), (select count(*) from guayaquil.sucursal);

--[QUITO] cambiar un precio en el origen...
-- update quito.producto set prd_precio_venta = prd_precio_venta + 1 where prd_codigo = 'LR';
--[GUAYAQUIL] ...y al minuto aparece en la réplica
select prd_codigo, prd_precio_venta from guayaquil.producto where prd_codigo = 'LR';

--[QUITO] réplica GUAYAQUIL -> QUITO: existencias de Mall del Sol
select count(*) filas, sum(prb_existencia) unidades, max(exg_fecha_replica) ultima_replica from quito.existencia_guayaquil;

--[CADA SERVIDOR] jobs y sus ejecuciones (equivale a USER_SCHEDULER_JOBS)
select jobid, jobname, schedule, command, active from cron.job;
select j.jobname, d.status, d.return_message, d.start_time
  from cron.job_run_details d join cron.job j on j.jobid = d.jobid order by d.start_time desc limit 10;


/*==============================================================*/
/* 8. DATA WAREHOUSE (preguntas del negocio)                     */
/*==============================================================*/
--[GUAYAQUIL] cargar al momento (los jobs lo hacen cada madrugada)
call dwh.sp_carga_inventario();
call dwh.sp_carga_dw();

--[GUAYAQUIL] ¿cuánto vende cada sucursal y en qué servidor están sus datos?
select s.suc_descripcion, s.servidor, count(distinct h.ped_numero) pedidos, sum(h.dpe_cantidad) unidades, sum(h.vtotal) ventas
  from dwh.hec_ventas h join dwh.dim_sucursal s on s.suc_codigo = h.suc_codigo
 where h.cancelado = 'N'
 group by s.suc_descripcion, s.servidor order by ventas desc;

--[GUAYAQUIL] ventas por categoría y mes
select t.anio, t.nombre_mes, c.cat_descripcion, sum(h.vtotal) ventas
  from dwh.hec_ventas h join dwh.dim_tiempo t on t.fecha = h.fecha join dwh.dim_categoria c on c.cat_codigo = h.cat_codigo
 where h.cancelado = 'N'
 group by t.anio, t.mes, t.nombre_mes, c.cat_descripcion order by t.anio, t.mes, ventas desc;

--[GUAYAQUIL] los 10 productos más vendidos
select p.prd_nombre, p.prd_genero, sum(h.dpe_cantidad) unidades, sum(h.vtotal) ventas
  from dwh.hec_ventas h join dwh.dim_producto p on p.prd_codigo = h.prd_codigo
 where h.cancelado = 'N'
 group by p.prd_nombre, p.prd_genero order by unidades desc limit 10;

--[GUAYAQUIL] ¿a qué hora compran los clientes?
select d.franja, d.hora, d.en_horario, count(distinct h.ped_numero) pedidos
  from dwh.hec_ventas h join dwh.dim_hora d on d.hora = h.hora
 group by d.franja, d.hora, d.en_horario order by d.hora;

--[GUAYAQUIL] tarjeta o efectivo en la tienda
select f.pag_descripcion, count(distinct h.ped_numero) pedidos, sum(h.vtotal) ventas
  from dwh.hec_ventas h join dwh.dim_forma_pago f on f.pag_forma = h.pag_forma
 where h.cancelado = 'N'
 group by f.pag_descripcion;

--[GUAYAQUIL] tasa de cancelación por sucursal
select s.suc_descripcion, count(distinct h.ped_numero) pedidos,
       count(distinct case when h.cancelado = 'S' then h.ped_numero end) cancelados,
       round(100.0 * count(distinct case when h.cancelado = 'S' then h.ped_numero end) / nullif(count(distinct h.ped_numero), 0), 1) porcentaje
  from dwh.hec_ventas h join dwh.dim_sucursal s on s.suc_codigo = h.suc_codigo
 group by s.suc_descripcion;

--[GUAYAQUIL] clientes frecuentes
select cli_nombre, cli_num_pedidos, cli_frecuente from dwh.dim_cliente order by cli_num_pedidos desc;

--[GUAYAQUIL] tallas por reponer hoy en cada bodega (bajo el mínimo y con ventas en el último mes primero)
select i.suc_codigo, p.prd_nombre, i.pta_talla, i.prb_existencia, i.prd_stock_min, i.vendidas_30_dias
  from dwh.hec_inventario i join dwh.dim_producto p on p.prd_codigo = i.prd_codigo
 where i.fecha = (select max(fecha) from dwh.hec_inventario) and i.bajo_minimo = 'S'
 order by i.vendidas_30_dias desc, i.prb_existencia, i.suc_codigo;


/*==============================================================*/
/* 9. LA TIENDA EN VIVO: comprar en la página y ver el pedido    */
/*==============================================================*/
--[QUITO] último pedido (si se retira en Quicentro o El Recreo está aquí)
select * from quito.pedido order by ped_fecha desc limit 1;
--[GUAYAQUIL] último pedido (si se retira en Mall del Sol está aquí)
select * from guayaquil.pedido order by ped_fecha desc limit 1;
--[QUITO] movimientos del kardex de Quito
select * from quito.kardex order by krd_numero desc limit 5;
--[GUAYAQUIL] movimientos del kardex de Guayaquil
select * from guayaquil.kardex order by krd_numero desc limit 5;
