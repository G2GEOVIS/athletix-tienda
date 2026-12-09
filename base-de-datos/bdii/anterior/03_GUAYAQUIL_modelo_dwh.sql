/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL (Supabase, proyecto "Athletix v2")        */
/* Esquema : DWH (data warehouse, modelo estrella)               */
/* Hechos  : HEC_VENTAS (una fila por producto vendido)          */
/* Dimens. : DIM_CLIENTE, DIM_CATEGORIA, DIM_PRODUCTO,           */
/*           DIM_SUCURSAL, DIM_FORMA_PAGO, DIM_TIEMPO            */
/* Se carga desde PROD (servidor Quito) por el link LK_PROD con  */
/* el procedimiento sp_carga_dw (archivo 10).                    */
/* Autor: Geovanny Morocho                                       */
/*==============================================================*/

create schema if not exists DWH;

comment on schema DWH is
'Data warehouse de ventas de ATHLETIX (servidor Guayaquil)';

set search_path = DWH, public;

/*==============================================================*/
/* Table: DIM_CLIENTE                                           */
/*==============================================================*/
create table DIM_CLIENTE (
   CLI_CEDULA           VARCHAR(20),
   CLI_NOMBRE           VARCHAR(121),
   CLI_TIPO_DOCUMENTO   VARCHAR(10),
   CLI_PAIS             VARCHAR(40),
   CLI_FECHA_REGISTRO   DATE
);

comment on table DIM_CLIENTE is
'Dimensión cliente: quién compra';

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
   PRD_PRECIO_VENTA     NUMERIC(10,2)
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
   PRO_DESCRIPCION      VARCHAR(100)
);

comment on table DIM_SUCURSAL is
'Dimensión sucursal con su ciudad y provincia: dónde se vende';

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
'Dimensión tiempo: cuándo se vende (una fila por cada día con ventas)';

/*==============================================================*/
/* Table: HEC_VENTAS                                            */
/*==============================================================*/
create table HEC_VENTAS (
   PED_NUMERO           INTEGER,
   FECHA                DATE,
   CLI_CEDULA           VARCHAR(20),
   SUC_CODIGO           VARCHAR(8),
   PRD_CODIGO           VARCHAR(10),
   CAT_CODIGO           VARCHAR(4),
   PAG_FORMA            VARCHAR(10),
   DPE_TALLA            VARCHAR(5),
   DPE_CANTIDAD         INTEGER,
   DPE_PRECIO_UNI       NUMERIC(10,2),
   VTOTPRD              NUMERIC(14,2),
   VIVA                 NUMERIC(14,2),
   VTOTAL               NUMERIC(14,2)
);

comment on table HEC_VENTAS is
'Tabla de hechos: cada producto vendido en un pedido que no fue cancelado';
comment on column HEC_VENTAS.VTOTPRD is
'Cantidad por precio unitario (sin IVA)';
comment on column HEC_VENTAS.VIVA is
'IVA de la línea';
comment on column HEC_VENTAS.VTOTAL is
'Total de la línea con IVA';

revoke all on schema DWH from public, anon, authenticated;
revoke all on all tables in schema DWH from public, anon, authenticated;

/* Comprobación */
select table_name from information_schema.tables where table_schema = 'dwh' order by table_name;
