/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Migración de la primera versión (esquemas PROD y COMELE) al   */
/* diseño por ciudades (esquemas QUITO y GUAYAQUIL), SIN perder  */
/* los clientes, pedidos, carritos ni el stock que ya tenía la   */
/* tienda. Solo se usa una vez, en la base que ya estaba en uso. */
/* En una instalación nueva se usan los archivos 07 y 08.        */
/*                                                              */
/* Orden en vivo:                                               */
/*   PARTE A (Guayaquil): detener los jobs viejos y borrar el    */
/*            DWH viejo -> después correr 02, 03, 04, 05, 06     */
/*   PARTE B (Quito)    : copiar PROD y COMELE a QUITO           */
/*   10 PARTE A (Guayaquil): primera replicación                 */
/*   PARTE C (Guayaquil): copiar la bodega B003 a GUAYAQUIL      */
/*   10 PARTE B (Quito), 11 (Guayaquil), 12 (Quito)              */
/*   PARTE D (Quito) y PARTE E (Guayaquil): borrar lo viejo      */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR GUAYAQUIL: jobs y DWH de la versión 1      */
/*==============================================================*/
do $$
declare
  v_job text;
begin
  foreach v_job in array array['job_replicacion', 'job_carga_dw'] loop
    if exists (select 1 from cron.job where jobname = v_job) then
      perform cron.unschedule(v_job);
    end if;
  end loop;
end $$;
drop schema if exists DWH cascade;


/*==============================================================*/
/* PARTE B - SERVIDOR QUITO: PROD (local) y COMELE (por el link  */
/* LK_COMELE) pasan al esquema QUITO. Las columnas son las      */
/* mismas y en el mismo orden, por eso se usa select *.         */
/*==============================================================*/
begin;

--DATOS GLOBALES
insert into QUITO.EMPRESA         select * from PROD.EMPRESA;
insert into QUITO.PROVINCIA       select * from PROD.PROVINCIA;
insert into QUITO.CIUDAD          select * from PROD.CIUDAD;
insert into QUITO.SUCURSAL        select * from PROD.SUCURSAL;
insert into QUITO.TRANSACCION     select * from PROD.TRANSACCION;
insert into QUITO.CATEGORIA       select * from PROD.CATEGORIA;
insert into QUITO.PRODUCTO        select * from PROD.PRODUCTO;
insert into QUITO.PRODUCTO_TALLA  select * from PROD.PRODUCTO_TALLA;
insert into QUITO.PRODUCTO_IMAGEN select * from PROD.PRODUCTO_IMAGEN;
insert into QUITO.CLIENTE         select * from PROD.CLIENTE;

--DATOS DE LOS CLIENTES QUE ESTABAN EN COMELE (Guayaquil)
insert into QUITO.USUARIO_A     select * from LK_COMELE.USUARIO_A;
insert into QUITO.ADMINISTRADOR select * from LK_COMELE.ADMINISTRADOR;
insert into QUITO.METODO_PAGO   select * from LK_COMELE.METODO_PAGO;
insert into QUITO.CARRITO       select * from LK_COMELE.CARRITO;
insert into QUITO.PROD_CARRITO  select * from LK_COMELE.PROD_CARRITO;
insert into QUITO.FAVORITO      select * from LK_COMELE.FAVORITO;

--FRAGMENTO QUITO: bodegas, stock y kardex de Quicentro y El Recreo
insert into QUITO.BODEGA     select * from PROD.BODEGA     where BOD_CODIGO in ('B001', 'B002');
insert into QUITO.PROD_BODGA select * from PROD.PROD_BODGA where BOD_CODIGO in ('B001', 'B002');

--FRAGMENTO QUITO: pedidos de las sucursales de Quito (todos los que había).
--Los disparadores se apagan para que no cambien la hora de retiro ni la fecha de las reseñas ya guardadas
alter table QUITO.PEDIDO disable trigger TIB_PEDIDO;
alter table QUITO.RESENA disable trigger TIB_RESENA;
insert into QUITO.PEDIDO         select * from PROD.PEDIDO where SUC_CODIGO in ('SUC001', 'SUC002');
insert into QUITO.DETALLE_PEDIDO select d.* from PROD.DETALLE_PEDIDO d join QUITO.PEDIDO p on p.PED_NUMERO = d.PED_NUMERO;
insert into QUITO.PAGO           select g.* from PROD.PAGO g join QUITO.PEDIDO p on p.PED_NUMERO = g.PED_NUMERO;
insert into QUITO.DATO_FACTURA   select f.* from PROD.DATO_FACTURA f join QUITO.PEDIDO p on p.PED_NUMERO = f.PED_NUMERO;
insert into QUITO.KARDEX         select * from PROD.KARDEX where BOD_CODIGO in ('B001', 'B002');
insert into QUITO.RESENA         select * from LK_COMELE.RESENA;
alter table QUITO.PEDIDO enable trigger TIB_PEDIDO;
alter table QUITO.RESENA enable trigger TIB_RESENA;

--LAS SECUENCIAS SIGUEN DESDE EL ÚLTIMO NÚMERO USADO
select setval('QUITO.SEQ_PEDIDO',      greatest((select max(PED_NUMERO)  from PROD.PEDIDO), 1));
select setval('QUITO.SEQ_FACTURA',     greatest((select max(PED_FACTURA) from PROD.PEDIDO), 1));
select setval('QUITO.SEQ_PAGO',        greatest((select max(PAG_CODIGO)  from PROD.PAGO), 1));
select setval('QUITO.SEQ_KARDEX',      greatest((select max(KRD_NUMERO)  from PROD.KARDEX), 1));
select setval('QUITO.SEQ_METODO_PAGO', greatest((select max(MTP_CODIGO)  from QUITO.METODO_PAGO), 1));

commit;

/* Comprobación: lo que había contra lo que quedó */
select 'CLIENTE' tabla, (select count(*) from PROD.CLIENTE) antes, (select count(*) from QUITO.CLIENTE) despues union all
select 'PRODUCTO', (select count(*) from PROD.PRODUCTO), (select count(*) from QUITO.PRODUCTO) union all
select 'PEDIDO', (select count(*) from PROD.PEDIDO), (select count(*) from QUITO.PEDIDO) union all
select 'PROD_CARRITO', (select count(*) from LK_COMELE.PROD_CARRITO), (select count(*) from QUITO.PROD_CARRITO) union all
select 'STOCK B001+B002', (select sum(PRB_EXISTENCIA) from PROD.PROD_BODGA where BOD_CODIGO <> 'B003'), (select sum(PRB_EXISTENCIA) from QUITO.PROD_BODGA);


/*==============================================================*/
/* PARTE C - SERVIDOR GUAYAQUIL: bodega B003 (Mall del Sol) con  */
/* su stock y su kardex, desde PROD por el link viejo LK_PROD.   */
/* Se corre después de la primera replicación (10 PARTE A).     */
/*==============================================================*/
begin;

insert into GUAYAQUIL.BODEGA     select * from LK_PROD.BODEGA     where BOD_CODIGO = 'B003';
insert into GUAYAQUIL.PROD_BODGA select * from LK_PROD.PROD_BODGA where BOD_CODIGO = 'B003';
insert into GUAYAQUIL.KARDEX (KRD_NUMERO, BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, PED_NUMERO, KRD_FECHA,
                              KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO)
select KRD_NUMERO, BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO,
       case when PED_NUMERO in (select PED_NUMERO from GUAYAQUIL.PEDIDO) then PED_NUMERO end,
       KRD_FECHA, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO
  from LK_PROD.KARDEX where BOD_CODIGO = 'B003';

commit;

select 'STOCK B003' tabla, (select sum(PRB_EXISTENCIA) from LK_PROD.PROD_BODGA where BOD_CODIGO = 'B003') antes,
       (select sum(PRB_EXISTENCIA) from GUAYAQUIL.PROD_BODGA) despues union all
select 'KARDEX B003', (select count(*) from LK_PROD.KARDEX where BOD_CODIGO = 'B003'), (select count(*) from GUAYAQUIL.KARDEX);


/*==============================================================*/
/* PARTE D - SERVIDOR QUITO: se borra la versión 1               */
/* (las funciones viejas que usaban PROD caen con el esquema)    */
/*==============================================================*/
drop schema if exists LK_COMELE cascade;
drop schema if exists PROD cascade;


/*==============================================================*/
/* PARTE E - SERVIDOR GUAYAQUIL: se borra la versión 1           */
/* (el esquema PUBLIC es de la tienda 2 y NO se toca)            */
/*==============================================================*/
drop schema if exists LK_PROD cascade;
drop schema if exists COMELE cascade;

select schema_name from information_schema.schemata
 where schema_name in ('prod', 'comele', 'lk_prod', 'lk_comele', 'quito', 'guayaquil', 'lk_quito', 'lk_guayaquil', 'dwh', 'anterior')
 order by 1;
