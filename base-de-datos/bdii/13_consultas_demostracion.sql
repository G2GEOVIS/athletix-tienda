/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Consultas para la presentación (en orden)                     */
/* Cada bloque dice en qué servidor se ejecuta.                  */
/*==============================================================*/


/*==============================================================*/
/* 1. MODELO DE DATOS (diccionario de datos)                     */
/*==============================================================*/
--[QUITO] tablas del esquema PROD (equivale a SELECT * FROM TAB)
select table_name from information_schema.tables where table_schema = 'prod' order by 1;

--[QUITO] columnas de una tabla (equivale a DESC PEDIDO)
select column_name, data_type, character_maximum_length, is_nullable
  from information_schema.columns where table_schema = 'prod' and table_name = 'pedido' order by ordinal_position;

--[QUITO] restricciones (equivale a USER_CONSTRAINTS)
select conrelid::regclass as tabla, conname as restriccion, pg_get_constraintdef(oid) as definicion
  from pg_constraint where connamespace = 'prod'::regnamespace order by 1, 2;

--[QUITO] comentarios de las tablas
select c.relname as tabla, obj_description(c.oid) as comentario
  from pg_class c where c.relnamespace = 'prod'::regnamespace and c.relkind = 'r' order by 1;

--[GUAYAQUIL] tablas de COMELE y del DWH
select table_schema, table_name from information_schema.tables where table_schema in ('comele', 'dwh') order by 1, 2;


/*==============================================================*/
/* 2. DOS SERVIDORES Y DATABASE LINKS                            */
/*==============================================================*/
--[CADA SERVIDOR] identidad del servidor (es distinta en cada proyecto)
select inet_server_addr() as ip_servidor, current_database() as base, version();

--[QUITO] links creados (equivale a DBA_DB_LINKS)
select srvname as servidor, srvoptions as opciones from pg_foreign_server;
select foreign_table_schema, foreign_table_name from information_schema.foreign_tables order by 1, 2;

--[QUITO] consultar Guayaquil desde Quito
select * from lk_comele.carrito;
select * from lk_comele.prod_carrito;

--[GUAYAQUIL] consultar Quito desde Guayaquil
select ped_numero, cli_cedula, suc_codigo, ped_estado, ped_total from lk_prod.pedido order by ped_numero;

--[QUITO] consulta distribuida: carrito (Guayaquil) + cliente y producto (Quito)
select c.cli_cedula, c.cli_nombres || ' ' || c.cli_apellidos as cliente,
       p.prd_nombre, k.pca_talla, k.pca_cantidad, p.prd_precio_venta * k.pca_cantidad as valor
  from lk_comele.prod_carrito k
  join prod.cliente c on c.cli_cedula = k.cli_cedula
  join prod.producto p on p.prd_codigo = k.prd_codigo;


/*==============================================================*/
/* 3. INTEGRIDAD REFERENCIAL DISTRIBUIDA (error forzado)         */
/*==============================================================*/
--[GUAYAQUIL] carrito de un cliente que NO existe en Quito -> error del disparador TIB_CARRITO
insert into comele.carrito (cli_cedula) values ('9999999999');

--[GUAYAQUIL] producto que NO existe en Quito -> error de TIB_PROD_CARRITO
insert into comele.prod_carrito (cli_cedula, prd_codigo, pca_talla, pca_cantidad)
select cli_cedula, 'NOEXISTE', 'U', 1 from comele.carrito limit 1;

--[QUITO] pago con una tarjeta que NO existe en Guayaquil -> error de TIB_PAGO
insert into prod.pago (ped_numero, mtp_codigo, pag_forma, pag_marca, pag_ultimos4, pag_monto, pag_estado)
select max(ped_numero), 999, 'TARJETA', 'Visa', '1111', 1, 'A' from prod.pedido;


/*==============================================================*/
/* 4. PROCEDIMIENTOS Y TRANSACCIÓN DISTRIBUIDA                   */
/*==============================================================*/
--[QUITO] stock de una talla en las tres bodegas ANTES de la compra
select b.bod_codigo, s.suc_descripcion, b.prb_existencia
  from prod.prod_bodga b join prod.bodega o on o.bod_codigo = b.bod_codigo join prod.sucursal s on s.suc_codigo = o.suc_codigo
 where b.prd_codigo = 'TN' and b.pta_talla = '42' order by 1;

--[QUITO] compra de un cliente con retiro en Mall del Sol (SUC003) y pago en la tienda
DO $$
declare
  v_ped_numero prod.pedido.ped_numero%TYPE;
begin
  call prod.sp_registrar_pedido(
       (select cli_cedula from prod.cliente order by cli_fecha_registro limit 1),
       'SUC003',
       '[{"producto":"TN","talla":"42","cantidad":1}]'::jsonb,
       gen_random_uuid(), null, v_ped_numero);
  raise notice 'PEDIDO REGISTRADO: %', v_ped_numero;
end $$;

--[QUITO] DESPUÉS: el stock bajó solo en la bodega B003 y el kardex registró la VENTA
select b.bod_codigo, b.prb_existencia from prod.prod_bodga b where b.prd_codigo = 'TN' and b.pta_talla = '42' order by 1;
select krd_numero, bod_codigo, prd_codigo, pta_talla, trn_codigo, ped_numero, krd_cantidad, krd_saldo_anterior, krd_saldo
  from prod.kardex order by krd_numero desc limit 5;

--[QUITO] error forzado: más unidades de las que hay -> ROLLBACK de todo (no queda pedido ni movimiento)
DO $$
declare
  v_ped_numero prod.pedido.ped_numero%TYPE;
begin
  call prod.sp_registrar_pedido(
       (select cli_cedula from prod.cliente order by cli_fecha_registro limit 1),
       'SUC002', '[{"producto":"TN","talla":"42","cantidad":9999}]'::jsonb, gen_random_uuid(), null, v_ped_numero);
end $$;

--[QUITO] flujo del pedido en la sucursal y cancelación (devuelve el stock con CANCELACION en el kardex)
call prod.sp_cambiar_estado((select max(ped_numero) from prod.pedido), 'PREPARANDO');
call prod.sp_cambiar_estado((select max(ped_numero) from prod.pedido), 'CANCELADO');
select ped_numero, ped_estado from prod.pedido order by ped_numero desc limit 1;
select pag_codigo, ped_numero, pag_forma, pag_estado from prod.pago order by pag_codigo desc limit 1;
select krd_numero, bod_codigo, trn_codigo, krd_cantidad, krd_saldo_anterior, krd_saldo from prod.kardex order by krd_numero desc limit 2;


/*==============================================================*/
/* 5. CONCURRENCIA (2PL) - dos pestañas de pgAdmin en Quito      */
/*==============================================================*/
--[QUITO - PESTAÑA 1]
BEGIN;
select prb_existencia from prod.prod_bodga where prd_codigo = 'TN' and pta_talla = '42' and bod_codigo = 'B001' for update;
--[QUITO - PESTAÑA 2] se queda esperando hasta que la pestaña 1 termine
BEGIN;
update prod.prod_bodga set prb_existencia = prb_existencia - 1 where prd_codigo = 'TN' and pta_talla = '42' and bod_codigo = 'B001';
--[QUITO - PESTAÑA 3] quién bloquea a quién (equivale a V$SESSION)
select pid, usename, state, wait_event_type, pg_blocking_pids(pid) as bloqueado_por, left(query, 60) as consulta
  from pg_stat_activity where datname = current_database() and state <> 'idle';
--[QUITO - PESTAÑA 1] libera el bloqueo
ROLLBACK;
--[QUITO - PESTAÑA 2]
ROLLBACK;


/*==============================================================*/
/* 6. REPLICACIÓN Y JOB                                          */
/*==============================================================*/
--[GUAYAQUIL] antes: el producto todavía no está en la réplica
select count(*) from comele.producto;

--[QUITO] cambio en el origen: nuevo producto y cambio de precio
insert into prod.producto (prd_codigo, cat_codigo, prd_nombre, prd_descripcion, prd_genero, prd_precio_venta, prd_tiene_talla)
values ('DEMO1', 'C003', 'Producto de demostración', 'Producto creado para probar la replicación entre servidores', 'U', 9.99, 'N');
update prod.producto set prd_precio_venta = prd_precio_venta + 1 where prd_codigo = 'TN';

--[GUAYAQUIL] esperar al job (máximo un minuto) o ejecutarlo a mano
call comele.sp_replicacion();
select prd_codigo, prd_nombre, prd_precio_venta from comele.producto where prd_codigo in ('DEMO1', 'TN');

--[GUAYAQUIL] jobs y su historial (equivale a USER_SCHEDULER_JOBS / JOB_RUN_DETAILS)
select jobid, jobname, schedule, command, active from cron.job;
select jobid, status, return_message, start_time, end_time from cron.job_run_details order by start_time desc limit 10;

--[QUITO] deshacer la prueba (el siguiente job borra DEMO1 de la réplica)
delete from prod.producto where prd_codigo = 'DEMO1';
update prod.producto set prd_precio_venta = prd_precio_venta - 1 where prd_codigo = 'TN';


/*==============================================================*/
/* 7. DATA WAREHOUSE                                             */
/*==============================================================*/
--[GUAYAQUIL] carga
call dwh.sp_carga_dw();

--[GUAYAQUIL] ventas por ciudad y sucursal
select s.ciu_nombre, s.suc_descripcion, sum(h.dpe_cantidad) as unidades, sum(h.vtotal) as total
  from dwh.hec_ventas h join dwh.dim_sucursal s on s.suc_codigo = h.suc_codigo
 group by s.ciu_nombre, s.suc_descripcion order by total desc;

--[GUAYAQUIL] ventas por categoría y mes
select t.anio, t.nombre_mes, c.cat_descripcion, sum(h.vtotal) as total
  from dwh.hec_ventas h join dwh.dim_tiempo t on t.fecha = h.fecha join dwh.dim_categoria c on c.cat_codigo = h.cat_codigo
 group by t.anio, t.mes, t.nombre_mes, c.cat_descripcion order by t.anio, t.mes, total desc;

--[GUAYAQUIL] tallas de calzado más vendidas
select h.dpe_talla, sum(h.dpe_cantidad) as unidades
  from dwh.hec_ventas h where h.cat_codigo = 'C001' group by h.dpe_talla order by unidades desc;

--[GUAYAQUIL] ventas entre semana y fin de semana
select t.es_fin_semana, count(distinct h.ped_numero) as pedidos, sum(h.vtotal) as total
  from dwh.hec_ventas h join dwh.dim_tiempo t on t.fecha = h.fecha group by t.es_fin_semana;

--[GUAYAQUIL] forma de pago preferida
select f.pag_descripcion, count(distinct h.ped_numero) as pedidos, sum(h.vtotal) as total
  from dwh.hec_ventas h join dwh.dim_forma_pago f on f.pag_forma = h.pag_forma group by f.pag_descripcion;

--[GUAYAQUIL] productos más vendidos por género
select p.prd_genero, p.prd_nombre, sum(h.dpe_cantidad) as unidades
  from dwh.hec_ventas h join dwh.dim_producto p on p.prd_codigo = h.prd_codigo
 group by p.prd_genero, p.prd_nombre order by unidades desc limit 10;


/*==============================================================*/
/* 8. OPTIMIZACIÓN (si se pide): plan de ejecución               */
/*==============================================================*/
--[QUITO] equivale a EXPLAIN PLAN + DBMS_XPLAN.DISPLAY
explain analyze select * from prod.kardex where prd_codigo = 'TN' and pta_talla = '42';
