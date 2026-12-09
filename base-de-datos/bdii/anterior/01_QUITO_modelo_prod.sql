/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: QUITO (Supabase, proyecto "Athletix")               */
/* Esquema : PROD                                                */
/* Módulo administrativo de la empresa: empresa, ubicación,      */
/* sucursales, bodegas, catálogo, inventario (kardex), clientes  */
/* y ventas (pedido, detalle, pago y datos de factura).          */
/* Ejecutar en: SQL Editor de Supabase del proyecto Athletix     */
/* (o pgAdmin conectado al servidor Quito).                      */
/* Autor: Geovanny Morocho                                       */
/*==============================================================*/

create schema if not exists PROD;

comment on schema PROD is
'Esquema del módulo administrativo de ATHLETIX (servidor Quito)';

set search_path = PROD, public;

/*==============================================================*/
/* Table: EMPRESA                                               */
/*==============================================================*/
create table EMPRESA (
   EMP_RUC              VARCHAR(13)          not null
      constraint CKC_EMP_RUC_EMPRESA check (EMP_RUC ~ '^[0-9]{13}$'),
   EMP_DESCRIPCION      VARCHAR(100)         not null,
   EMP_DIRECCION        VARCHAR(200)         not null,
   EMP_TELEFONO         VARCHAR(10)          not null,
   EMP_CORREO           VARCHAR(120)         not null
      constraint CKC_EMP_CORREO_EMPRESA check (EMP_CORREO = lower(EMP_CORREO)),
   EMP_REPRESENTANTE    VARCHAR(60)          not null,
   EMP_IVA              NUMERIC(10,4)        not null
      constraint CKC_EMP_IVA_EMPRESA check (EMP_IVA >= 0 and EMP_IVA < 1),
   constraint PK_EMPRESA primary key (EMP_RUC)
);

comment on table EMPRESA is
'Tabla que contiene los datos de la empresa ATHLETIX';
comment on column EMPRESA.EMP_RUC is
'RUC de la empresa';
comment on column EMPRESA.EMP_DESCRIPCION is
'Razón social de la empresa';
comment on column EMPRESA.EMP_DIRECCION is
'Dirección de la matriz';
comment on column EMPRESA.EMP_TELEFONO is
'Teléfono de la empresa';
comment on column EMPRESA.EMP_CORREO is
'Correo de la empresa';
comment on column EMPRESA.EMP_REPRESENTANTE is
'Representante legal de la empresa';
comment on column EMPRESA.EMP_IVA is
'Porcentaje de IVA que cobra la empresa (0.15 = 15%)';

/*==============================================================*/
/* Table: PROVINCIA                                             */
/*==============================================================*/
create table PROVINCIA (
   PRO_CODIGO           VARCHAR(2)           not null
      constraint CKC_PRO_CODIGO_PROVINCI check (PRO_CODIGO = upper(PRO_CODIGO)),
   PRO_DESCRIPCION      VARCHAR(100)         not null,
   constraint PK_PROVINCIA primary key (PRO_CODIGO)
);

comment on table PROVINCIA is
'Tabla que contiene las provincias del Ecuador donde la empresa tiene sucursales';
comment on column PROVINCIA.PRO_CODIGO is
'Código de la provincia';
comment on column PROVINCIA.PRO_DESCRIPCION is
'Nombre de la provincia';

/*==============================================================*/
/* Table: CIUDAD                                                */
/*==============================================================*/
create table CIUDAD (
   CIU_CODIGO           VARCHAR(4)           not null
      constraint CKC_CIU_CODIGO_CIUDAD check (CIU_CODIGO = upper(CIU_CODIGO)),
   PRO_CODIGO           VARCHAR(2)           not null
      constraint CKC_PRO_CODIGO_CIUDAD check (PRO_CODIGO = upper(PRO_CODIGO)),
   CIU_NOMBRE           VARCHAR(50)          not null,
   constraint PK_CIUDAD primary key (CIU_CODIGO)
);

comment on table CIUDAD is
'Tabla que contiene las ciudades donde la empresa tiene sucursales';
comment on column CIUDAD.CIU_CODIGO is
'Código de la ciudad';
comment on column CIUDAD.PRO_CODIGO is
'Código de la provincia a la que pertenece la ciudad';
comment on column CIUDAD.CIU_NOMBRE is
'Nombre de la ciudad';

create index PROVINCIA_CIUDAD_FK on CIUDAD (PRO_CODIGO ASC);

/*==============================================================*/
/* Table: SUCURSAL                                              */
/*==============================================================*/
create table SUCURSAL (
   SUC_CODIGO           VARCHAR(8)           not null
      constraint CKC_SUC_CODIGO_SUCURSAL check (SUC_CODIGO = upper(SUC_CODIGO)),
   EMP_RUC              VARCHAR(13)          not null,
   CIU_CODIGO           VARCHAR(4)           not null
      constraint CKC_CIU_CODIGO_SUCURSAL check (CIU_CODIGO = upper(CIU_CODIGO)),
   SUC_DESCRIPCION      VARCHAR(100)         not null,
   SUC_DIRECCION        VARCHAR(200)         not null,
   SUC_HORARIO          VARCHAR(60)          not null,
   SUC_HORA_APERTURA    TIME                 not null,
   SUC_HORA_CIERRE      TIME                 not null,
   constraint CKC_SUC_HORAS_SUCURSAL check (SUC_HORA_CIERRE > SUC_HORA_APERTURA),
   constraint PK_SUCURSAL primary key (SUC_CODIGO),
   constraint AK_SUC_DESCRIPCION_SUCURSAL unique (SUC_DESCRIPCION)
);

comment on table SUCURSAL is
'Tabla que contiene las sucursales (locales) donde el cliente retira su pedido';
comment on column SUCURSAL.SUC_CODIGO is
'Código de la sucursal';
comment on column SUCURSAL.EMP_RUC is
'RUC de la empresa a la que pertenece la sucursal';
comment on column SUCURSAL.CIU_CODIGO is
'Código de la ciudad donde está la sucursal';
comment on column SUCURSAL.SUC_DESCRIPCION is
'Nombre comercial de la sucursal';
comment on column SUCURSAL.SUC_DIRECCION is
'Dirección de la sucursal';
comment on column SUCURSAL.SUC_HORARIO is
'Horario de atención como se muestra al cliente';
comment on column SUCURSAL.SUC_HORA_APERTURA is
'Hora a la que abre la sucursal';
comment on column SUCURSAL.SUC_HORA_CIERRE is
'Hora a la que cierra la sucursal';

create index EMPRESA_SUCURSAL_FK on SUCURSAL (EMP_RUC ASC);
create index CIUDAD_SUCURSAL_FK on SUCURSAL (CIU_CODIGO ASC);

/*==============================================================*/
/* Table: BODEGA                                                */
/*==============================================================*/
create table BODEGA (
   BOD_CODIGO           VARCHAR(4)           not null
      constraint CKC_BOD_CODIGO_BODEGA check (BOD_CODIGO = upper(BOD_CODIGO)),
   SUC_CODIGO           VARCHAR(8)           not null
      constraint CKC_SUC_CODIGO_BODEGA check (SUC_CODIGO = upper(SUC_CODIGO)),
   BOD_DESCRIPCION      VARCHAR(100)         not null,
   constraint PK_BODEGA primary key (BOD_CODIGO),
   constraint AK_SUC_CODIGO_BODEGA unique (SUC_CODIGO)
);

comment on table BODEGA is
'Tabla que contiene las bodegas donde se almacenan los productos (una por sucursal)';
comment on column BODEGA.BOD_CODIGO is
'Código de la bodega';
comment on column BODEGA.SUC_CODIGO is
'Código de la sucursal a la que pertenece la bodega';
comment on column BODEGA.BOD_DESCRIPCION is
'Descripción de la bodega';

create index SUCURSAL_BODEGA_FK on BODEGA (SUC_CODIGO ASC);

/*==============================================================*/
/* Table: CATEGORIA                                             */
/*==============================================================*/
create table CATEGORIA (
   CAT_CODIGO           VARCHAR(4)           not null
      constraint CKC_CAT_CODIGO_CATEGORI check (CAT_CODIGO = upper(CAT_CODIGO)),
   CAT_DESCRIPCION      VARCHAR(120)         not null,
   constraint PK_CATEGORIA primary key (CAT_CODIGO),
   constraint AK_CAT_DESCRIPCION_CATEGORI unique (CAT_DESCRIPCION)
);

comment on table CATEGORIA is
'Tabla que contiene las categorías de los productos';
comment on column CATEGORIA.CAT_CODIGO is
'Código de la categoría';
comment on column CATEGORIA.CAT_DESCRIPCION is
'Nombre de la categoría';

/*==============================================================*/
/* Table: PRODUCTO                                              */
/*==============================================================*/
create table PRODUCTO (
   PRD_CODIGO           VARCHAR(10)          not null
      constraint CKC_PRD_CODIGO_PRODUCTO check (PRD_CODIGO ~ '^[A-Z0-9]{2,10}$'),
   CAT_CODIGO           VARCHAR(4)           not null
      constraint CKC_CAT_CODIGO_PRODUCTO check (CAT_CODIGO = upper(CAT_CODIGO)),
   PRD_NOMBRE           VARCHAR(80)          not null
      constraint CKC_PRD_NOMBRE_PRODUCTO check (length(trim(PRD_NOMBRE)) >= 3),
   PRD_DESCRIPCION      VARCHAR(600)         not null
      constraint CKC_PRD_DESCRIPCION_PRODUCTO check (length(trim(PRD_DESCRIPCION)) between 20 and 600),
   PRD_GENERO           CHAR(1)              not null
      constraint CKC_PRD_GENERO_PRODUCTO check (PRD_GENERO in ('H','M','U')),
   PRD_PRECIO_VENTA     NUMERIC(10,2)        not null
      constraint CKC_PRD_PRECIO_VENTA_PRODUCTO check (PRD_PRECIO_VENTA > 0 and PRD_PRECIO_VENTA < 100000),
   PRD_PAGA_IVA         CHAR(1)              not null default 'S'
      constraint CKC_PRD_PAGA_IVA_PRODUCTO check (PRD_PAGA_IVA in ('S','N')),
   PRD_TIENE_TALLA      CHAR(1)              not null
      constraint CKC_PRD_TIENE_TALLA_PRODUCTO check (PRD_TIENE_TALLA in ('S','N')),
   PRD_VISIBLE          CHAR(1)              not null default 'S'
      constraint CKC_PRD_VISIBLE_PRODUCTO check (PRD_VISIBLE in ('S','N')),
   PRD_ETIQUETA         VARCHAR(20)          null,
   PRD_CARACTERISTICAS  VARCHAR(1000)        null,
   PRD_FICHA            VARCHAR(1000)        null,
   PRD_STOCK_MIN        INTEGER              not null default 2
      constraint CKC_PRD_STOCK_MIN_PRODUCTO check (PRD_STOCK_MIN >= 0),
   constraint CKC_PRD_GENERO_CATEGORIA_PRODUCTO check ((CAT_CODIGO = 'C001') = (PRD_GENERO <> 'U')),
   constraint PK_PRODUCTO primary key (PRD_CODIGO),
   constraint AK_PRD_NOMBRE_PRODUCTO unique (PRD_NOMBRE)
);

comment on table PRODUCTO is
'Tabla que contiene los productos que comercializa la empresa';
comment on column PRODUCTO.PRD_CODIGO is
'Código interno del producto';
comment on column PRODUCTO.CAT_CODIGO is
'Código de la categoría';
comment on column PRODUCTO.PRD_NOMBRE is
'Nombre comercial del producto';
comment on column PRODUCTO.PRD_DESCRIPCION is
'Descripción del producto que ve el cliente';
comment on column PRODUCTO.PRD_GENERO is
'Público del producto (H=Hombre, M=Mujer, U=Unisex). El calzado es H o M; el resto es U';
comment on column PRODUCTO.PRD_PRECIO_VENTA is
'Precio de venta del producto sin IVA';
comment on column PRODUCTO.PRD_PAGA_IVA is
'Indicador si el producto paga IVA (S=Si, N=No)';
comment on column PRODUCTO.PRD_TIENE_TALLA is
'Indicador si el producto se vende por talla (S=Si, N=No; sin talla se usa la talla U)';
comment on column PRODUCTO.PRD_VISIBLE is
'Indicador si el producto se muestra en la tienda (S=Si, N=No)';
comment on column PRODUCTO.PRD_ETIQUETA is
'Etiqueta que se muestra en la tienda (por ejemplo Nuevo)';
comment on column PRODUCTO.PRD_CARACTERISTICAS is
'Características del producto, una por línea';
comment on column PRODUCTO.PRD_FICHA is
'Ficha técnica, una línea por dato con el formato Dato: Valor';
comment on column PRODUCTO.PRD_STOCK_MIN is
'Stock mínimo por bodega antes de reponer mercadería';

create index CATEGORIA_PRODUCTO_FK on PRODUCTO (CAT_CODIGO ASC);

/*==============================================================*/
/* Table: PRODUCTO_TALLA                                        */
/*==============================================================*/
create table PRODUCTO_TALLA (
   PRD_CODIGO           VARCHAR(10)          not null,
   PTA_TALLA            VARCHAR(5)           not null
      constraint CKC_PTA_TALLA_PRODUCTO check (PTA_TALLA = upper(PTA_TALLA)),
   constraint PK_PRODUCTO_TALLA primary key (PRD_CODIGO, PTA_TALLA)
);

comment on table PRODUCTO_TALLA is
'Tabla que contiene las tallas en que se vende cada producto (U = talla única)';
comment on column PRODUCTO_TALLA.PRD_CODIGO is
'Código del producto';
comment on column PRODUCTO_TALLA.PTA_TALLA is
'Talla del producto (U cuando el producto no usa talla)';

create index PRODUCTO_PRODTALLA_FK on PRODUCTO_TALLA (PRD_CODIGO ASC);

/*==============================================================*/
/* Table: PRODUCTO_IMAGEN                                       */
/*==============================================================*/
create table PRODUCTO_IMAGEN (
   PRD_CODIGO           VARCHAR(10)          not null,
   PIM_ORDEN            SMALLINT             not null
      constraint CKC_PIM_ORDEN_PRODUCTO check (PIM_ORDEN between 1 and 6),
   PIM_URL              VARCHAR(300)         not null
      constraint CKC_PIM_URL_PRODUCTO check (length(trim(PIM_URL)) > 0),
   PIM_DESCRIPCION      VARCHAR(80)          not null,
   constraint PK_PRODUCTO_IMAGEN primary key (PRD_CODIGO, PIM_ORDEN)
);

comment on table PRODUCTO_IMAGEN is
'Tabla que contiene las fotos de cada producto (máximo 6)';
comment on column PRODUCTO_IMAGEN.PRD_CODIGO is
'Código del producto';
comment on column PRODUCTO_IMAGEN.PIM_ORDEN is
'Orden en que se muestra la foto';
comment on column PRODUCTO_IMAGEN.PIM_URL is
'Dirección de la foto';
comment on column PRODUCTO_IMAGEN.PIM_DESCRIPCION is
'Texto alternativo de la foto';

create index PRODUCTO_PRODIMAGEN_FK on PRODUCTO_IMAGEN (PRD_CODIGO ASC);

/*==============================================================*/
/* Table: PROD_BODGA                                            */
/*==============================================================*/
create table PROD_BODGA (
   PRD_CODIGO           VARCHAR(10)          not null,
   PTA_TALLA            VARCHAR(5)           not null,
   BOD_CODIGO           VARCHAR(4)           not null
      constraint CKC_BOD_CODIGO_PROD_BOD check (BOD_CODIGO = upper(BOD_CODIGO)),
   PRB_EXISTENCIA       INTEGER              not null default 0
      constraint CKC_PRB_EXISTENCIA_PROD_BOD check (PRB_EXISTENCIA between 0 and 100000),
   constraint PK_PROD_BODGA primary key (PRD_CODIGO, PTA_TALLA, BOD_CODIGO)
);

comment on table PROD_BODGA is
'Tabla que contiene la existencia de cada producto y talla en cada bodega';
comment on column PROD_BODGA.PRD_CODIGO is
'Código del producto';
comment on column PROD_BODGA.PTA_TALLA is
'Talla del producto';
comment on column PROD_BODGA.BOD_CODIGO is
'Código de la bodega';
comment on column PROD_BODGA.PRB_EXISTENCIA is
'Unidades disponibles en la bodega (nunca negativas)';

create index PRODTALLA_PRODBODE_FK on PROD_BODGA (PRD_CODIGO ASC, PTA_TALLA ASC);
create index BODEGA_PRODBODE_FK on PROD_BODGA (BOD_CODIGO ASC);

/*==============================================================*/
/* Table: TRANSACCION                                           */
/*==============================================================*/
create table TRANSACCION (
   TRN_CODIGO           VARCHAR(15)          not null
      constraint CKC_TRN_CODIGO_TRANSACC check (TRN_CODIGO = upper(TRN_CODIGO)),
   TRN_DESCRIPCION      VARCHAR(120)         not null,
   TRN_TIPO             CHAR(1)              not null
      constraint CKC_TRN_TIPO_TRANSACC check (TRN_TIPO in ('E','S')),
   constraint PK_TRANSACCION primary key (TRN_CODIGO)
);

comment on table TRANSACCION is
'Tabla que contiene los tipos de movimiento del inventario';
comment on column TRANSACCION.TRN_CODIGO is
'Código de la transacción (VENTA, CANCELACION, INGRESO, AJUSTE ENTRADA, AJUSTE SALIDA)';
comment on column TRANSACCION.TRN_DESCRIPCION is
'Descripción de la transacción';
comment on column TRANSACCION.TRN_TIPO is
'Tipo de movimiento (E=Entrada a la bodega, S=Salida de la bodega)';

/*==============================================================*/
/* Table: CLIENTE                                               */
/*==============================================================*/
create table CLIENTE (
   CLI_CEDULA           VARCHAR(20)          not null
      constraint CKC_CLI_CEDULA_CLIENTE check (CLI_CEDULA = upper(CLI_CEDULA)),
   EMP_RUC              VARCHAR(13)          not null,
   CLI_USUARIO          UUID                 not null,
   CLI_TIPO_DOCUMENTO   CHAR(1)              not null default 'C'
      constraint CKC_CLI_TIPO_DOCUMENTO_CLIENTE check (CLI_TIPO_DOCUMENTO in ('C','P')),
   CLI_NOMBRES          VARCHAR(60)          not null
      constraint CKC_CLI_NOMBRES_CLIENTE check (CLI_NOMBRES ~ '^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ'' -]{2,60}$'),
   CLI_APELLIDOS        VARCHAR(60)          not null
      constraint CKC_CLI_APELLIDOS_CLIENTE check (CLI_APELLIDOS ~ '^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ'' -]{2,60}$'),
   CLI_CELULAR          VARCHAR(16)          not null,
   CLI_CORREO           VARCHAR(120)         not null
      constraint CKC_CLI_CORREO_CLIENTE check (CLI_CORREO = lower(CLI_CORREO)),
   CLI_DIRECCION        VARCHAR(150)         null
      constraint CKC_CLI_DIRECCION_CLIENTE check (CLI_DIRECCION is null or length(trim(CLI_DIRECCION)) between 8 and 150),
   CLI_PAIS             VARCHAR(40)          not null default 'Ecuador',
   CLI_FECHA_REGISTRO   TIMESTAMPTZ          not null default now(),
   constraint CKC_CLI_DOCUMENTO_CLIENTE check ((CLI_TIPO_DOCUMENTO = 'C' and CLI_CEDULA ~ '^[0-9]{10}$')
                                            or (CLI_TIPO_DOCUMENTO = 'P' and CLI_CEDULA ~ '^[A-Z0-9]{5,20}$')),
   constraint CKC_CLI_CELULAR_CLIENTE check ((CLI_PAIS = 'Ecuador' and CLI_CELULAR ~ '^09[0-9]{8}$')
                                          or (CLI_PAIS <> 'Ecuador' and CLI_CELULAR ~ '^\+[1-9][0-9]{6,14}$')),
   constraint PK_CLIENTE primary key (CLI_CEDULA),
   constraint AK_CLI_USUARIO_CLIENTE unique (CLI_USUARIO),
   constraint AK_CLI_CORREO_CLIENTE unique (CLI_CORREO),
   constraint AK_CLI_CELULAR_CLIENTE unique (CLI_CELULAR)
);

comment on table CLIENTE is
'Tabla que contiene los clientes registrados en la tienda en línea';
comment on column CLIENTE.CLI_CEDULA is
'Cédula (10 dígitos) o pasaporte del cliente';
comment on column CLIENTE.EMP_RUC is
'RUC de la empresa';
comment on column CLIENTE.CLI_USUARIO is
'Identificador de la cuenta del cliente en Supabase Auth (la contraseña se guarda cifrada en Auth)';
comment on column CLIENTE.CLI_TIPO_DOCUMENTO is
'Tipo de documento (C=Cédula, P=Pasaporte)';
comment on column CLIENTE.CLI_NOMBRES is
'Nombres del cliente';
comment on column CLIENTE.CLI_APELLIDOS is
'Apellidos del cliente';
comment on column CLIENTE.CLI_CELULAR is
'Celular del cliente (09XXXXXXXX en Ecuador o +código y número en otro país)';
comment on column CLIENTE.CLI_CORREO is
'Correo del cliente';
comment on column CLIENTE.CLI_DIRECCION is
'Dirección del cliente (opcional)';
comment on column CLIENTE.CLI_PAIS is
'País donde vive el cliente';
comment on column CLIENTE.CLI_FECHA_REGISTRO is
'Fecha en que el cliente creó su cuenta';

create index EMPRESA_CLIENTE_FK on CLIENTE (EMP_RUC ASC);

/*==============================================================*/
/* Table: PEDIDO                                                */
/*==============================================================*/
create sequence SEQ_PEDIDO start 1;
create sequence SEQ_FACTURA start 1;

create table PEDIDO (
   PED_NUMERO           INTEGER              not null default nextval('SEQ_PEDIDO')
      constraint CKC_PED_NUMERO_PEDIDO check (PED_NUMERO >= 1),
   SUC_CODIGO           VARCHAR(8)           not null
      constraint CKC_SUC_CODIGO_PEDIDO check (SUC_CODIGO = upper(SUC_CODIGO)),
   CLI_CEDULA           VARCHAR(20)          not null,
   PED_FECHA            TIMESTAMPTZ          not null default now(),
   PED_ESTADO           VARCHAR(10)          not null default 'RECIBIDO'
      constraint CKC_PED_ESTADO_PEDIDO check (PED_ESTADO in ('RECIBIDO','PREPARANDO','LISTO','RETIRADO','CANCELADO')),
   PED_SUBTOTAL         NUMERIC(10,2)        not null
      constraint CKC_PED_SUBTOTAL_PEDIDO check (PED_SUBTOTAL >= 0),
   PED_IVA              NUMERIC(10,2)        not null
      constraint CKC_PED_IVA_PEDIDO check (PED_IVA >= 0),
   PED_TOTAL            NUMERIC(10,2)        not null,
   PED_CLAVE_PAGO       UUID                 null,
   PED_CODIGO_RETIRO    CHAR(6)              not null,
   PED_HORA_RETIRO      TIMESTAMPTZ          not null,
   PED_FACTURA          INTEGER              not null default nextval('SEQ_FACTURA'),
   constraint CKC_PED_TOTAL_PEDIDO check (PED_TOTAL = PED_SUBTOTAL + PED_IVA),
   constraint PK_PEDIDO primary key (PED_NUMERO),
   constraint AK_PED_CLAVE_PAGO_PEDIDO unique (PED_CLAVE_PAGO),
   constraint AK_PED_FACTURA_PEDIDO unique (PED_FACTURA)
);

comment on table PEDIDO is
'Tabla que contiene los pedidos (cabecera de la venta) que se retiran en una sucursal';
comment on column PEDIDO.PED_NUMERO is
'Número del pedido';
comment on column PEDIDO.SUC_CODIGO is
'Sucursal donde el cliente retira el pedido (su bodega entrega la mercadería)';
comment on column PEDIDO.CLI_CEDULA is
'Cliente que hizo el pedido';
comment on column PEDIDO.PED_FECHA is
'Fecha y hora del pedido';
comment on column PEDIDO.PED_ESTADO is
'Estado del pedido (RECIBIDO, PREPARANDO, LISTO, RETIRADO, CANCELADO)';
comment on column PEDIDO.PED_SUBTOTAL is
'Suma de los productos sin IVA';
comment on column PEDIDO.PED_IVA is
'Valor del IVA';
comment on column PEDIDO.PED_TOTAL is
'Total a pagar (subtotal + IVA)';
comment on column PEDIDO.PED_CLAVE_PAGO is
'Identificador del intento de pago, evita registrar dos veces la misma compra';
comment on column PEDIDO.PED_CODIGO_RETIRO is
'Código que el cliente presenta en la sucursal para retirar';
comment on column PEDIDO.PED_HORA_RETIRO is
'Hora desde la que el pedido está listo, dentro del horario de la sucursal';
comment on column PEDIDO.PED_FACTURA is
'Número de factura del pedido';

create index SUCURSAL_PEDIDO_FK on PEDIDO (SUC_CODIGO ASC);
create index CLIENTE_PEDIDO_FK on PEDIDO (CLI_CEDULA ASC);

/*==============================================================*/
/* Table: DETALLE_PEDIDO                                        */
/*==============================================================*/
create table DETALLE_PEDIDO (
   PED_NUMERO           INTEGER              not null,
   PRD_CODIGO           VARCHAR(10)          not null,
   DPE_TALLA            VARCHAR(5)           not null,
   DPE_CANTIDAD         INTEGER              not null
      constraint CKC_DPE_CANTIDAD_DETALLE_ check (DPE_CANTIDAD >= 1),
   DPE_PRECIO_UNI       NUMERIC(10,2)        not null
      constraint CKC_DPE_PRECIO_UNI_DETALLE_ check (DPE_PRECIO_UNI > 0),
   constraint PK_DETALLE_PEDIDO primary key (PED_NUMERO, PRD_CODIGO, DPE_TALLA)
);

comment on table DETALLE_PEDIDO is
'Tabla que contiene los productos de cada pedido';
comment on column DETALLE_PEDIDO.PED_NUMERO is
'Número del pedido';
comment on column DETALLE_PEDIDO.PRD_CODIGO is
'Código del producto';
comment on column DETALLE_PEDIDO.DPE_TALLA is
'Talla vendida (U si el producto no usa talla)';
comment on column DETALLE_PEDIDO.DPE_CANTIDAD is
'Unidades vendidas';
comment on column DETALLE_PEDIDO.DPE_PRECIO_UNI is
'Precio unitario sin IVA al momento de la venta';

create index PEDIDO_DETAPEDI_FK on DETALLE_PEDIDO (PED_NUMERO ASC);
create index PRODTALLA_DETAPEDI_FK on DETALLE_PEDIDO (PRD_CODIGO ASC, DPE_TALLA ASC);

/*==============================================================*/
/* Table: PAGO                                                  */
/*==============================================================*/
create sequence SEQ_PAGO start 1;

create table PAGO (
   PAG_CODIGO           INTEGER              not null default nextval('SEQ_PAGO'),
   PED_NUMERO           INTEGER              not null,
   MTP_CODIGO           INTEGER              null,
   PAG_FORMA            VARCHAR(10)          not null
      constraint CKC_PAG_FORMA_PAGO check (PAG_FORMA in ('TARJETA','EN TIENDA')),
   PAG_MARCA            VARCHAR(20)          null,
   PAG_ULTIMOS4         CHAR(4)              null
      constraint CKC_PAG_ULTIMOS4_PAGO check (PAG_ULTIMOS4 is null or PAG_ULTIMOS4 ~ '^[0-9]{4}$'),
   PAG_MONTO            NUMERIC(10,2)        not null
      constraint CKC_PAG_MONTO_PAGO check (PAG_MONTO > 0),
   PAG_FECHA            TIMESTAMPTZ          not null default now(),
   PAG_ESTADO           CHAR(1)              not null
      constraint CKC_PAG_ESTADO_PAGO check (PAG_ESTADO in ('A','P','N')),
   constraint CKC_PAG_TARJETA_PAGO check (PAG_FORMA = 'EN TIENDA' or (PAG_MARCA is not null and PAG_ULTIMOS4 is not null)),
   constraint PK_PAGO primary key (PAG_CODIGO),
   constraint AK_PED_NUMERO_PAGO unique (PED_NUMERO)
);

comment on table PAGO is
'Tabla que contiene el pago de cada pedido (simulado, no se hace un cobro real)';
comment on column PAGO.PAG_CODIGO is
'Código del pago';
comment on column PAGO.PED_NUMERO is
'Pedido que se paga';
comment on column PAGO.MTP_CODIGO is
'Tarjeta guardada que se usó (tabla METODO_PAGO del servidor Guayaquil, se valida con un trigger por el link)';
comment on column PAGO.PAG_FORMA is
'Forma de pago (TARJETA o EN TIENDA, es decir en efectivo al retirar)';
comment on column PAGO.PAG_MARCA is
'Marca de la tarjeta';
comment on column PAGO.PAG_ULTIMOS4 is
'Últimos 4 dígitos de la tarjeta (nunca se guarda el número completo)';
comment on column PAGO.PAG_MONTO is
'Valor pagado';
comment on column PAGO.PAG_FECHA is
'Fecha del pago';
comment on column PAGO.PAG_ESTADO is
'Estado del pago (A=Aprobado, P=Pendiente de pagar en la tienda, N=Anulado)';

create index PEDIDO_PAGO_FK on PAGO (PED_NUMERO ASC);

/*==============================================================*/
/* Table: DATO_FACTURA                                          */
/*==============================================================*/
create table DATO_FACTURA (
   PED_NUMERO           INTEGER              not null,
   DFA_TIPO             VARCHAR(10)          not null
      constraint CKC_DFA_TIPO_DATO_FAC check (DFA_TIPO in ('CEDULA','RUC','PASAPORTE')),
   DFA_IDENTIFICACION   VARCHAR(20)          not null,
   DFA_NOMBRE           VARCHAR(120)         not null,
   DFA_DIRECCION        VARCHAR(150)         not null,
   DFA_CORREO           VARCHAR(120)         not null
      constraint CKC_DFA_CORREO_DATO_FAC check (DFA_CORREO = lower(DFA_CORREO)),
   DFA_TELEFONO         VARCHAR(15)          null,
   constraint PK_DATO_FACTURA primary key (PED_NUMERO)
);

comment on table DATO_FACTURA is
'Tabla que contiene los datos de la factura cuando sale a nombre de otra persona o empresa';
comment on column DATO_FACTURA.PED_NUMERO is
'Pedido al que pertenece la factura';
comment on column DATO_FACTURA.DFA_TIPO is
'Tipo de identificación (CEDULA, RUC, PASAPORTE)';
comment on column DATO_FACTURA.DFA_IDENTIFICACION is
'Número de identificación';
comment on column DATO_FACTURA.DFA_NOMBRE is
'Nombre o razón social';
comment on column DATO_FACTURA.DFA_DIRECCION is
'Dirección';
comment on column DATO_FACTURA.DFA_CORREO is
'Correo donde se envía la factura';
comment on column DATO_FACTURA.DFA_TELEFONO is
'Teléfono (opcional)';

/*==============================================================*/
/* Table: KARDEX                                                */
/*==============================================================*/
create sequence SEQ_KARDEX start 1;

create table KARDEX (
   KRD_NUMERO           INTEGER              not null default nextval('SEQ_KARDEX'),
   BOD_CODIGO           VARCHAR(4)           not null,
   PRD_CODIGO           VARCHAR(10)          not null,
   PTA_TALLA            VARCHAR(5)           not null,
   TRN_CODIGO           VARCHAR(15)          not null,
   PED_NUMERO           INTEGER              null,
   KRD_FECHA            TIMESTAMPTZ          not null default now(),
   KRD_CANTIDAD         INTEGER              not null
      constraint CKC_KRD_CANTIDAD_KARDEX check (KRD_CANTIDAD > 0),
   KRD_SALDO_ANTERIOR   INTEGER              not null,
   KRD_SALDO            INTEGER              not null
      constraint CKC_KRD_SALDO_KARDEX check (KRD_SALDO >= 0),
   constraint PK_KARDEX primary key (KRD_NUMERO)
);

comment on table KARDEX is
'Tabla que registra cada movimiento de inventario de cada bodega';
comment on column KARDEX.KRD_NUMERO is
'Número del movimiento';
comment on column KARDEX.BOD_CODIGO is
'Bodega donde ocurre el movimiento';
comment on column KARDEX.PRD_CODIGO is
'Producto que se mueve';
comment on column KARDEX.PTA_TALLA is
'Talla que se mueve';
comment on column KARDEX.TRN_CODIGO is
'Tipo de movimiento (ver TRANSACCION)';
comment on column KARDEX.PED_NUMERO is
'Pedido que provocó el movimiento (venta o cancelación)';
comment on column KARDEX.KRD_FECHA is
'Fecha del movimiento';
comment on column KARDEX.KRD_CANTIDAD is
'Unidades que entran o salen';
comment on column KARDEX.KRD_SALDO_ANTERIOR is
'Existencia antes del movimiento';
comment on column KARDEX.KRD_SALDO is
'Existencia después del movimiento';

create index BODEGA_KARDEX_FK on KARDEX (BOD_CODIGO ASC);
create index PRODTALLA_KARDEX_FK on KARDEX (PRD_CODIGO ASC, PTA_TALLA ASC);
create index TRANSACCION_KARDEX_FK on KARDEX (TRN_CODIGO ASC);
create index PEDIDO_KARDEX_FK on KARDEX (PED_NUMERO ASC);

/*==============================================================*/
/* Claves foráneas (integridad referencial local del servidor)  */
/*==============================================================*/
alter table CIUDAD
   add constraint FK_CIUDAD_PROVINCIA foreign key (PRO_CODIGO)
      references PROVINCIA (PRO_CODIGO);

alter table SUCURSAL
   add constraint FK_SUCURSAL_EMPRESA foreign key (EMP_RUC)
      references EMPRESA (EMP_RUC);

alter table SUCURSAL
   add constraint FK_SUCURSAL_CIUDAD foreign key (CIU_CODIGO)
      references CIUDAD (CIU_CODIGO);

alter table BODEGA
   add constraint FK_BODEGA_SUCURSAL foreign key (SUC_CODIGO)
      references SUCURSAL (SUC_CODIGO);

alter table PRODUCTO
   add constraint FK_PRODUCTO_CATEGORIA foreign key (CAT_CODIGO)
      references CATEGORIA (CAT_CODIGO);

alter table PRODUCTO_TALLA
   add constraint FK_PRODTALLA_PRODUCTO foreign key (PRD_CODIGO)
      references PRODUCTO (PRD_CODIGO) on delete cascade;

alter table PRODUCTO_IMAGEN
   add constraint FK_PRODIMAGEN_PRODUCTO foreign key (PRD_CODIGO)
      references PRODUCTO (PRD_CODIGO) on delete cascade;

alter table PROD_BODGA
   add constraint FK_PRODBODE_PRODTALLA foreign key (PRD_CODIGO, PTA_TALLA)
      references PRODUCTO_TALLA (PRD_CODIGO, PTA_TALLA) on delete cascade;

alter table PROD_BODGA
   add constraint FK_PRODBODE_BODEGA foreign key (BOD_CODIGO)
      references BODEGA (BOD_CODIGO);

alter table CLIENTE
   add constraint FK_CLIENTE_EMPRESA foreign key (EMP_RUC)
      references EMPRESA (EMP_RUC);

alter table PEDIDO
   add constraint FK_PEDIDO_SUCURSAL foreign key (SUC_CODIGO)
      references SUCURSAL (SUC_CODIGO);

alter table PEDIDO
   add constraint FK_PEDIDO_CLIENTE foreign key (CLI_CEDULA)
      references CLIENTE (CLI_CEDULA);

alter table DETALLE_PEDIDO
   add constraint FK_DETAPEDI_PEDIDO foreign key (PED_NUMERO)
      references PEDIDO (PED_NUMERO) on delete cascade;

alter table DETALLE_PEDIDO
   add constraint FK_DETAPEDI_PRODUCTO foreign key (PRD_CODIGO)
      references PRODUCTO (PRD_CODIGO);

alter table PAGO
   add constraint FK_PAGO_PEDIDO foreign key (PED_NUMERO)
      references PEDIDO (PED_NUMERO) on delete cascade;

alter table DATO_FACTURA
   add constraint FK_DATOFACT_PEDIDO foreign key (PED_NUMERO)
      references PEDIDO (PED_NUMERO) on delete cascade;

alter table KARDEX
   add constraint FK_KARDEX_PRODBODE foreign key (PRD_CODIGO, PTA_TALLA, BOD_CODIGO)
      references PROD_BODGA (PRD_CODIGO, PTA_TALLA, BOD_CODIGO) on delete cascade;

alter table KARDEX
   add constraint FK_KARDEX_TRANSACCION foreign key (TRN_CODIGO)
      references TRANSACCION (TRN_CODIGO);

alter table KARDEX
   add constraint FK_KARDEX_PEDIDO foreign key (PED_NUMERO)
      references PEDIDO (PED_NUMERO) on delete set null;

/*==============================================================*/
/* Seguridad de Supabase: el esquema PROD no se publica en la   */
/* API; la página solo usa las funciones del archivo 11.         */
/*==============================================================*/
revoke all on schema PROD from public, anon, authenticated;
revoke all on all tables in schema PROD from public, anon, authenticated;

/* Comprobación */
select table_name from information_schema.tables where table_schema = 'prod' order by table_name;
