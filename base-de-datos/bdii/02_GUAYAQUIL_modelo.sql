/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL (Supabase, proyecto "Athletix v2")        */
/* Esquema : GUAYAQUIL                                           */
/* Contiene:                                                     */
/*  1. FRAGMENTO GUAYAQUIL (fragmentación horizontal por ciudad):*/
/*     bodega, existencias, pedidos, detalle, pagos, datos de    */
/*     factura y kardex de la sucursal Mall del Sol (SUC003).    */
/*     Misma estructura que el fragmento del servidor QUITO.     */
/*  2. RÉPLICAS desde QUITO (job_replicacion cada minuto):       */
/*     CATEGORIA, PRODUCTO, PRODUCTO_TALLA, SUCURSAL, TRANSACCION*/
/*     y CLIENTE, para que Mall del Sol atienda aunque Quito no  */
/*     responda.                                                 */
/* Las tablas de la tienda 2 (esquema public) no se tocan.       */
/* Autor: Geovanny Morocho                                       */
/*==============================================================*/

create schema if not exists GUAYAQUIL;

comment on schema GUAYAQUIL is
'Servidor Guayaquil: fragmento de la sucursal Mall del Sol y réplicas del catálogo y clientes';

set search_path = GUAYAQUIL, public;

/*==============================================================*/
/*                  TABLAS REPLICADAS DESDE QUITO                */
/* Misma estructura que en QUITO; solo las modifica              */
/* sp_replicacion (archivo 10).                                  */
/*==============================================================*/
/*==============================================================*/
/* Table: CATEGORIA (réplica)                                   */
/*==============================================================*/
create table CATEGORIA (
   CAT_CODIGO           VARCHAR(4)           not null
      constraint CKC_CAT_CODIGO_CATEGORI check (CAT_CODIGO = upper(CAT_CODIGO)),
   CAT_DESCRIPCION      VARCHAR(120)         not null,
   constraint PK_CATEGORIA primary key (CAT_CODIGO)
);

comment on table CATEGORIA is
'Réplica de QUITO.CATEGORIA : categorías de los productos';
comment on column CATEGORIA.CAT_CODIGO is
'Código de la categoría';
comment on column CATEGORIA.CAT_DESCRIPCION is
'Nombre de la categoría';

/*==============================================================*/
/* Table: PRODUCTO (réplica)                                    */
/*==============================================================*/
create table PRODUCTO (
   PRD_CODIGO           VARCHAR(10)          not null,
   CAT_CODIGO           VARCHAR(4)           not null,
   PRD_NOMBRE           VARCHAR(80)          not null,
   PRD_DESCRIPCION      VARCHAR(600)         not null,
   PRD_GENERO           CHAR(1)              not null
      constraint CKC_PRD_GENERO_PRODUCTO check (PRD_GENERO in ('H','M','U')),
   PRD_PRECIO_VENTA     NUMERIC(10,2)        not null,
   PRD_PAGA_IVA         CHAR(1)              not null,
   PRD_TIENE_TALLA      CHAR(1)              not null,
   PRD_VISIBLE          CHAR(1)              not null,
   PRD_ETIQUETA         VARCHAR(20)          null,
   PRD_CARACTERISTICAS  VARCHAR(1000)        null,
   PRD_FICHA            VARCHAR(1000)        null,
   PRD_STOCK_MIN        INTEGER              not null,
   constraint PK_PRODUCTO primary key (PRD_CODIGO)
);

comment on table PRODUCTO is
'Réplica de QUITO.PRODUCTO : catálogo que se muestra en la tienda';
comment on column PRODUCTO.PRD_CODIGO is
'Código interno del producto';
comment on column PRODUCTO.CAT_CODIGO is
'Código de la categoría';
comment on column PRODUCTO.PRD_NOMBRE is
'Nombre comercial del producto';
comment on column PRODUCTO.PRD_DESCRIPCION is
'Descripción del producto';
comment on column PRODUCTO.PRD_GENERO is
'Público del producto (H=Hombre, M=Mujer, U=Unisex)';
comment on column PRODUCTO.PRD_PRECIO_VENTA is
'Precio de venta sin IVA';
comment on column PRODUCTO.PRD_PAGA_IVA is
'Indicador si paga IVA (S=Si, N=No)';
comment on column PRODUCTO.PRD_TIENE_TALLA is
'Indicador si se vende por talla (S=Si, N=No)';
comment on column PRODUCTO.PRD_VISIBLE is
'Indicador si se muestra en la tienda (S=Si, N=No)';
comment on column PRODUCTO.PRD_ETIQUETA is
'Etiqueta de la tienda (por ejemplo Nuevo)';
comment on column PRODUCTO.PRD_CARACTERISTICAS is
'Características, una por línea';
comment on column PRODUCTO.PRD_FICHA is
'Ficha técnica, una línea por dato';
comment on column PRODUCTO.PRD_STOCK_MIN is
'Stock mínimo por bodega';

create index CATEGORIA_PRODUCTO_FK on PRODUCTO (CAT_CODIGO ASC);

/*==============================================================*/
/* Table: PRODUCTO_TALLA (réplica)                              */
/*==============================================================*/
create table PRODUCTO_TALLA (
   PRD_CODIGO           VARCHAR(10)          not null,
   PTA_TALLA            VARCHAR(5)           not null,
   constraint PK_PRODUCTO_TALLA primary key (PRD_CODIGO, PTA_TALLA)
);

comment on table PRODUCTO_TALLA is
'Réplica de QUITO.PRODUCTO_TALLA: tallas en que se vende cada producto';
comment on column PRODUCTO_TALLA.PRD_CODIGO is
'Código del producto';
comment on column PRODUCTO_TALLA.PTA_TALLA is
'Talla (U = talla única)';

create index PRODUCTO_PRODTALLA_FK on PRODUCTO_TALLA (PRD_CODIGO ASC);

/*==============================================================*/
/* Table: SUCURSAL (réplica)                                    */
/*==============================================================*/
create table SUCURSAL (
   SUC_CODIGO           VARCHAR(8)           not null,
   CIU_CODIGO           VARCHAR(4)           not null,
   SUC_DESCRIPCION      VARCHAR(100)         not null,
   SUC_DIRECCION        VARCHAR(200)         not null,
   SUC_HORARIO          VARCHAR(60)          not null,
   SUC_HORA_APERTURA    TIME                 not null,
   SUC_HORA_CIERRE      TIME                 not null,
   constraint PK_SUCURSAL primary key (SUC_CODIGO)
);

comment on table SUCURSAL is
'Réplica de QUITO.SUCURSAL : locales de retiro';
comment on column SUCURSAL.SUC_CODIGO is
'Código de la sucursal';
comment on column SUCURSAL.CIU_CODIGO is
'Código de la ciudad';
comment on column SUCURSAL.SUC_DESCRIPCION is
'Nombre de la sucursal';
comment on column SUCURSAL.SUC_DIRECCION is
'Dirección';
comment on column SUCURSAL.SUC_HORARIO is
'Horario de atención';
comment on column SUCURSAL.SUC_HORA_APERTURA is
'Hora de apertura';
comment on column SUCURSAL.SUC_HORA_CIERRE is
'Hora de cierre';

/*==============================================================*/
/* Table: CLIENTE (réplica)                                     */
/*==============================================================*/
create table CLIENTE (
   CLI_CEDULA           VARCHAR(20)          not null,
   CLI_USUARIO          UUID                 not null,
   CLI_TIPO_DOCUMENTO   CHAR(1)              not null,
   CLI_NOMBRES          VARCHAR(60)          not null,
   CLI_APELLIDOS        VARCHAR(60)          not null,
   CLI_CELULAR          VARCHAR(16)          not null,
   CLI_CORREO           VARCHAR(120)         not null,
   CLI_PAIS             VARCHAR(40)          not null,
   CLI_FECHA_REGISTRO   TIMESTAMPTZ          not null,
   constraint PK_CLIENTE primary key (CLI_CEDULA)
);

comment on table CLIENTE is
'Réplica de QUITO.CLIENTE , sin la dirección del cliente';
comment on column CLIENTE.CLI_CEDULA is
'Cédula o pasaporte';
comment on column CLIENTE.CLI_USUARIO is
'Cuenta del cliente en Supabase Auth';
comment on column CLIENTE.CLI_TIPO_DOCUMENTO is
'Tipo de documento (C=Cédula, P=Pasaporte)';
comment on column CLIENTE.CLI_NOMBRES is
'Nombres';
comment on column CLIENTE.CLI_APELLIDOS is
'Apellidos';
comment on column CLIENTE.CLI_CELULAR is
'Celular';
comment on column CLIENTE.CLI_CORREO is
'Correo';
comment on column CLIENTE.CLI_PAIS is
'País';
comment on column CLIENTE.CLI_FECHA_REGISTRO is
'Fecha de registro';


/*==============================================================*/
/* Table: TRANSACCION (réplica)                                 */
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
'Réplica de QUITO.TRANSACCION: tipos de movimiento del inventario';
comment on column TRANSACCION.TRN_CODIGO is
'Código de la transacción (VENTA, CANCELACION, INGRESO, AJUSTE ENTRADA, AJUSTE SALIDA)';
comment on column TRANSACCION.TRN_DESCRIPCION is
'Descripción de la transacción';
comment on column TRANSACCION.TRN_TIPO is
'Tipo de movimiento (E=Entrada a la bodega, S=Salida de la bodega)';

/*==============================================================*/
/*              FRAGMENTO GUAYAQUIL (SUC003)                     */
/* Mismas tablas que el fragmento Quito; un CHECK asegura que    */
/* aquí solo hay filas de Mall del Sol. CLI_CEDULA, PRD_CODIGO y */
/* MTP_CODIGO apuntan a tablas del servidor QUITO: esa relación  */
/* la validan los disparadores del archivo 06 por el link.       */
/*==============================================================*/
/*==============================================================*/
/* Table: BODEGA                                                */
/*==============================================================*/
create table BODEGA (
   BOD_CODIGO           VARCHAR(4)           not null
      constraint CKC_BOD_CODIGO_BODEGA check (BOD_CODIGO = 'B003'),
   SUC_CODIGO           VARCHAR(8)           not null
      constraint CKC_SUC_CODIGO_BODEGA check (SUC_CODIGO = 'SUC003'),
   BOD_DESCRIPCION      VARCHAR(100)         not null,
   constraint PK_BODEGA primary key (BOD_CODIGO),
   constraint AK_SUC_CODIGO_BODEGA unique (SUC_CODIGO)
);

comment on table BODEGA is
'Fragmento Guayaquil: bodega de Mall del Sol (B003)';
comment on column BODEGA.BOD_CODIGO is
'Código de la bodega';
comment on column BODEGA.SUC_CODIGO is
'Código de la sucursal a la que pertenece la bodega';
comment on column BODEGA.BOD_DESCRIPCION is
'Descripción de la bodega';

create index SUCURSAL_BODEGA_FK on BODEGA (SUC_CODIGO ASC);

/*==============================================================*/
/* Table: PROD_BODGA                                            */
/*==============================================================*/
create table PROD_BODGA (
   PRD_CODIGO           VARCHAR(10)          not null,
   PTA_TALLA            VARCHAR(5)           not null,
   BOD_CODIGO           VARCHAR(4)           not null
      constraint CKC_BOD_CODIGO_PROD_BOD check (BOD_CODIGO = 'B003'),
   PRB_EXISTENCIA       INTEGER              not null default 0
      constraint CKC_PRB_EXISTENCIA_PROD_BOD check (PRB_EXISTENCIA between 0 and 100000),
   constraint PK_PROD_BODGA primary key (PRD_CODIGO, PTA_TALLA, BOD_CODIGO)
);

comment on table PROD_BODGA is
'Fragmento Guayaquil: existencia de cada producto y talla en la bodega de Mall del Sol';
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
/* Table: PEDIDO                                                */
/*==============================================================*/
create sequence SEQ_PEDIDO start 500001;
create sequence SEQ_FACTURA start 500001;

create table PEDIDO (
   PED_NUMERO           INTEGER              not null default nextval('SEQ_PEDIDO')
      constraint CKC_PED_NUMERO_PEDIDO check (PED_NUMERO >= 1),
   SUC_CODIGO           VARCHAR(8)           not null
      constraint CKC_SUC_CODIGO_PEDIDO check (SUC_CODIGO = 'SUC003'),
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
'Fragmento Guayaquil: pedidos que se retiran en Mall del Sol (numeración desde 500001)';
comment on column PEDIDO.PED_NUMERO is
'Número del pedido';
comment on column PEDIDO.SUC_CODIGO is
'Sucursal donde el cliente retira el pedido: SUC003 en este servidor';
comment on column PEDIDO.CLI_CEDULA is
'Cliente que hizo el pedido (QUITO.CLIENTE, se valida con TIB_PEDIDO por el link)';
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
'Fragmento Guayaquil: productos de cada pedido de Mall del Sol';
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
create sequence SEQ_PAGO start 500001;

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
'Fragmento Guayaquil: pago de cada pedido de Mall del Sol (simulado, sin cobro real)';
comment on column PAGO.PAG_CODIGO is
'Código del pago';
comment on column PAGO.PED_NUMERO is
'Pedido que se paga';
comment on column PAGO.MTP_CODIGO is
'Tarjeta guardada que se usó (QUITO.METODO_PAGO, se valida con TIB_PAGO por el link)';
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
'Fragmento Guayaquil: datos de la factura a nombre de otra persona o empresa';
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
create sequence SEQ_KARDEX start 500001;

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
'Fragmento Guayaquil: movimientos de inventario de la bodega de Mall del Sol';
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
/* Claves foráneas locales                                      */
/*==============================================================*/
alter table PRODUCTO
   add constraint FK_PRODUCTO_CATEGORIA foreign key (CAT_CODIGO)
      references CATEGORIA (CAT_CODIGO);

alter table PRODUCTO_TALLA
   add constraint FK_PRODTALLA_PRODUCTO foreign key (PRD_CODIGO)
      references PRODUCTO (PRD_CODIGO) on delete cascade;

alter table BODEGA
   add constraint FK_BODEGA_SUCURSAL foreign key (SUC_CODIGO)
      references SUCURSAL (SUC_CODIGO);

alter table PROD_BODGA
   add constraint FK_PRODBODE_BODEGA foreign key (BOD_CODIGO)
      references BODEGA (BOD_CODIGO);

alter table PEDIDO
   add constraint FK_PEDIDO_SUCURSAL foreign key (SUC_CODIGO)
      references SUCURSAL (SUC_CODIGO);

alter table DETALLE_PEDIDO
   add constraint FK_DETAPEDI_PEDIDO foreign key (PED_NUMERO)
      references PEDIDO (PED_NUMERO) on delete cascade;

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
/* Seguridad de Supabase: el esquema no se publica en la API     */
/*==============================================================*/
revoke all on schema GUAYAQUIL from public, anon, authenticated;
revoke all on all tables in schema GUAYAQUIL from public, anon, authenticated;

/* Comprobación */
select table_name from information_schema.tables where table_schema = 'guayaquil' order by table_name;
