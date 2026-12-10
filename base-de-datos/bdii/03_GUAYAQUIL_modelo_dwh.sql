/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL (Supabase, proyecto "Athletix v2")        */
/* Esquema : DWH (data warehouse, modelo estrella)               */
/* Hechos      : HEC_VENTAS     (cada producto vendido)          */
/* Bitácora    : CONTROL_CARGA  (cuándo se cargó el DWH)         */
/*               HEC_INVENTARIO (existencia de cada bodega/día)  */
/* Dimensiones : DIM_CLIENTE, DIM_CATEGORIA, DIM_PRODUCTO,       */
/*               DIM_SUCURSAL, DIM_FORMA_PAGO, DIM_TIEMPO,       */
/*               DIM_HORA                                        */
/* Se carga con los dos fragmentos: el de Quito por el link      */
/* LK_QUITO y el de Guayaquil local (archivo 11).                */
/* Autor: Geovanny Morocho                                       */
/*==============================================================*/

create schema if not exists DWH;

comment on schema DWH is
'Data warehouse de ventas e inventario de ATHLETIX (servidor Guayaquil)';

set search_path = DWH, public;

/*==============================================================*/
/* Table: DIM_CLIENTE                                           */
/*==============================================================*/
create table DIM_CLIENTE (
   CLI_CEDULA           VARCHAR(20),
   CLI_NOMBRE           VARCHAR(121),
   CLI_TIPO_DOCUMENTO   VARCHAR(10),
   CLI_PAIS             VARCHAR(40),
   CLI_FECHA_REGISTRO   DATE,
   CLI_NUM_PEDIDOS      NUMERIC(6),
   CLI_FRECUENTE        VARCHAR(1)
);

comment on table DIM_CLIENTE is
'Dimensión cliente: quién compra. CLI_FRECUENTE = S si tiene 2 o más pedidos no cancelados';

/*==============================================================*/
/* Table: DIM_CATEGORIA                                         */
/*==============================================================*/
create table DIM_CATEGORIA (
   CAT_CODIGO           VARCHAR(4),
   CAT_DESCRIPCION      VARCHAR(120)
);

comment on table DIM_CATEGORIA is
'Dimensión categoría del producto';

/*==============================================================*/
/* Table: DIM_PRODUCTO                                          */
/*==============================================================*/
create table DIM_PRODUCTO (
   PRD_CODIGO           VARCHAR(10),
   CAT_CODIGO           VARCHAR(4),
   PRD_NOMBRE           VARCHAR(80),
   PRD_GENERO           VARCHAR(10),
   PRD_PRECIO_VENTA     NUMERIC(10,2),
   PRD_STOCK_MIN        NUMERIC(6)
);

comment on table DIM_PRODUCTO is
'Dimensión producto: qué se vende';

/*==============================================================*/
/* Table: DIM_SUCURSAL                                          */
/*==============================================================*/
create table DIM_SUCURSAL (
   SUC_CODIGO           VARCHAR(8),
   SUC_DESCRIPCION      VARCHAR(100),
   CIU_NOMBRE           VARCHAR(50),
   PRO_DESCRIPCION      VARCHAR(100),
   SERVIDOR             VARCHAR(10)
);

comment on table DIM_SUCURSAL is
'Dimensión sucursal con su ciudad, provincia y el servidor donde están sus datos';

/*==============================================================*/
/* Table: DIM_FORMA_PAGO                                        */
/*==============================================================*/
create table DIM_FORMA_PAGO (
   PAG_FORMA            VARCHAR(10),
   PAG_DESCRIPCION      VARCHAR(60)
);

comment on table DIM_FORMA_PAGO is
'Dimensión forma de pago: tarjeta o efectivo en la tienda';

/*==============================================================*/
/* Table: DIM_TIEMPO                                            */
/*==============================================================*/
create table DIM_TIEMPO (
   FECHA                DATE,
   DIA                  NUMERIC(2),
   MES                  NUMERIC(2),
   ANIO                 NUMERIC(4),
   DIA_SEMANA           VARCHAR(15),
   NOMBRE_MES           VARCHAR(20),
   TRIMESTRE            NUMERIC(1),
   SEMESTRE             NUMERIC(1),
   SEMANA_ANIO          NUMERIC(2),
   ANIO_ISO             NUMERIC(4),
   ANIO_CALENDARIO      NUMERIC(4),
   SEMANA_MES           NUMERIC(1),
   DIA_ANIO             NUMERIC(3),
   ES_BISIESTO          VARCHAR(1),
   ES_FIN_SEMANA        VARCHAR(1),
   DIA_MES              NUMERIC(2)
);

comment on table DIM_TIEMPO is
'Dimensión tiempo: un registro por cada día con ventas o con foto del inventario';

/*==============================================================*/
/* Table: DIM_HORA                                              */
/*==============================================================*/
create table DIM_HORA (
   HORA                 NUMERIC(2),
   FRANJA               VARCHAR(15),
   EN_HORARIO           VARCHAR(1)
);

comment on table DIM_HORA is
'Dimensión hora del día (0 a 23): franja y si las sucursales están abiertas (10:00 a 21:00)';

/*==============================================================*/
/* Table: HEC_VENTAS                                            */
/*==============================================================*/
create table HEC_VENTAS (
   PED_NUMERO           INTEGER,
   FECHA                DATE,
   HORA                 NUMERIC(2),
   CLI_CEDULA           VARCHAR(20),
   SUC_CODIGO           VARCHAR(8),
   PRD_CODIGO           VARCHAR(10),
   CAT_CODIGO           VARCHAR(4),
   PAG_FORMA            VARCHAR(10),
   PED_ESTADO           VARCHAR(10),
   CANCELADO            VARCHAR(1),
   DPE_TALLA            VARCHAR(5),
   DPE_CANTIDAD         INTEGER,
   DPE_PRECIO_UNI       NUMERIC(10,2),
   VTOTPRD              NUMERIC(14,2),
   VIVA                 NUMERIC(14,2),
   VTOTAL               NUMERIC(14,2)
);

comment on table HEC_VENTAS is
'Hechos de ventas: cada producto de cada pedido de las tres sucursales (incluye los cancelados con CANCELADO = S para medir la tasa de cancelación)';
comment on column HEC_VENTAS.VTOTPRD is
'Cantidad por precio unitario (sin IVA)';
comment on column HEC_VENTAS.VIVA is
'IVA de la línea';
comment on column HEC_VENTAS.VTOTAL is
'Total de la línea con IVA';

/*==============================================================*/
/* Table: HEC_INVENTARIO                                        */
/*==============================================================*/
create table HEC_INVENTARIO (
   FECHA                DATE,
   SUC_CODIGO           VARCHAR(8),
   BOD_CODIGO           VARCHAR(4),
   PRD_CODIGO           VARCHAR(10),
   CAT_CODIGO           VARCHAR(4),
   PTA_TALLA            VARCHAR(5),
   PRB_EXISTENCIA       INTEGER,
   PRD_STOCK_MIN        INTEGER,
   BAJO_MINIMO          VARCHAR(1),
   VENDIDAS_30_DIAS     INTEGER
);

comment on table HEC_INVENTARIO is
'Hechos de inventario: foto diaria de la existencia de cada talla en cada bodega, con lo vendido en los últimos 30 días (para decidir qué reponer y dónde)';

/*==============================================================*/
/* Table: CONTROL_CARGA                                         */
/*==============================================================*/
create table CONTROL_CARGA (
   PROCESO              VARCHAR(30),
   FECHA                TIMESTAMPTZ,
   FILAS                INTEGER
);

comment on table CONTROL_CARGA is
'Bitácora de las cargas del DWH: qué proceso corrió, cuándo y cuántas filas dejó';

revoke all on schema DWH from public, anon, authenticated;
revoke all on all tables in schema DWH from public, anon, authenticated;

/* Comprobación */
select table_name from information_schema.tables where table_schema = 'dwh' order by table_name;
