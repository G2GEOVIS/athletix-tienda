/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: GUAYAQUIL (Supabase, proyecto "Athletix v2")        */
/* Esquema : COMELE (comercio electrónico)                       */
/* Lo que hace el cliente en la página: cuentas, tarjetas,       */
/* carrito, favoritos y reseñas, más las tablas REPLICADAS desde */
/* PROD de Quito (CATEGORIA, PRODUCTO, PRODUCTO_TALLA, SUCURSAL  */
/* y CLIENTE) que se llenan con sp_replicacion (archivo 09).     */
/* Ejecutar en: SQL Editor de Supabase del proyecto Athletix v2  */
/* (las tablas de la tienda 2 en public NO se tocan).            */
/* Autor: Geovanny Morocho                                       */
/*==============================================================*/

create schema if not exists COMELE;

comment on schema COMELE is
'Esquema del módulo de comercio electrónico de ATHLETIX (servidor Guayaquil)';

set search_path = COMELE, public;

/*==============================================================*/
/*                     TABLAS REPLICADAS                         */
/* Misma estructura que en PROD; el origen de los datos es el    */
/* servidor Quito y solo las modifica sp_replicacion.            */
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
'Réplica de PROD.CATEGORIA (servidor Quito): categorías de los productos';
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
'Réplica de PROD.PRODUCTO (servidor Quito): catálogo que se muestra en la tienda';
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
/* Se replica con la existencia TOTAL de las tres bodegas para  */
/* que la tienda muestre la disponibilidad sin usar el link.    */
/*==============================================================*/
create table PRODUCTO_TALLA (
   PRD_CODIGO           VARCHAR(10)          not null,
   PTA_TALLA            VARCHAR(5)           not null,
   PTA_EXISTENCIA_TOTAL INTEGER              not null,
   constraint PK_PRODUCTO_TALLA primary key (PRD_CODIGO, PTA_TALLA)
);

comment on table PRODUCTO_TALLA is
'Réplica de PROD.PRODUCTO_TALLA con la existencia total de las bodegas';
comment on column PRODUCTO_TALLA.PRD_CODIGO is
'Código del producto';
comment on column PRODUCTO_TALLA.PTA_TALLA is
'Talla (U = talla única)';
comment on column PRODUCTO_TALLA.PTA_EXISTENCIA_TOTAL is
'Suma de PROD.PROD_BODGA.PRB_EXISTENCIA de las tres bodegas al momento de replicar';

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
'Réplica de PROD.SUCURSAL (servidor Quito): locales de retiro';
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
'Réplica de PROD.CLIENTE (servidor Quito), sin la dirección del cliente';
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
/*                  TABLAS PROPIAS DE COMELE                     */
/* CLI_CEDULA y PRD_CODIGO apuntan a tablas del servidor Quito: */
/* esa relación se valida con los disparadores del archivo 06    */
/* (integridad referencial distribuida por el link LK_PROD).     */
/*==============================================================*/

/*==============================================================*/
/* Table: USUARIO_A                                             */
/*==============================================================*/
create table USUARIO_A (
   URA_USUARIO          UUID                 not null,
   CLI_CEDULA           VARCHAR(20)          not null,
   URA_CORREO           VARCHAR(120)         not null
      constraint CKC_URA_CORREO_USUARIO_ check (URA_CORREO = lower(URA_CORREO)),
   URA_FECHA_CREACION   TIMESTAMPTZ          not null default now(),
   URA_ULTIMO_INGRESO   TIMESTAMPTZ          null,
   constraint PK_USUARIO_A primary key (URA_USUARIO),
   constraint AK_CLI_CEDULA_USUARIO_ unique (CLI_CEDULA)
);

comment on table USUARIO_A is
'Tabla que contiene las cuentas de usuario de la tienda en línea (la clave la guarda Supabase Auth cifrada con bcrypt)';
comment on column USUARIO_A.URA_USUARIO is
'Identificador de la cuenta en Supabase Auth';
comment on column USUARIO_A.CLI_CEDULA is
'Cliente dueño de la cuenta (PROD.CLIENTE del servidor Quito)';
comment on column USUARIO_A.URA_CORREO is
'Correo con el que inicia sesión';
comment on column USUARIO_A.URA_FECHA_CREACION is
'Fecha en que se creó la cuenta';
comment on column USUARIO_A.URA_ULTIMO_INGRESO is
'Última vez que el cliente usó la tienda';

/*==============================================================*/
/* Table: ADMINISTRADOR                                         */
/*==============================================================*/
create table ADMINISTRADOR (
   ADM_USUARIO          UUID                 not null,
   ADM_NOMBRE           VARCHAR(100)         not null,
   ADM_FECHA_ALTA       TIMESTAMPTZ          not null default now(),
   constraint PK_ADMINISTRADOR primary key (ADM_USUARIO)
);

comment on table ADMINISTRADOR is
'Tabla que contiene las cuentas que pueden entrar al panel del administrador';
comment on column ADMINISTRADOR.ADM_USUARIO is
'Identificador de la cuenta en Supabase Auth';
comment on column ADMINISTRADOR.ADM_NOMBRE is
'Nombre del administrador';
comment on column ADMINISTRADOR.ADM_FECHA_ALTA is
'Fecha en que se le dio el permiso';

/*==============================================================*/
/* Table: METODO_PAGO                                           */
/*==============================================================*/
create sequence SEQ_METODO_PAGO start 1;

create table METODO_PAGO (
   MTP_CODIGO           INTEGER              not null default nextval('SEQ_METODO_PAGO'),
   CLI_CEDULA           VARCHAR(20)          not null,
   MTP_MARCA            VARCHAR(20)          not null
      constraint CKC_MTP_MARCA_METODO_P check (MTP_MARCA in ('Visa','Mastercard','American Express','Diners Club','Discover','JCB','UnionPay','Maestro')),
   MTP_ULTIMOS4         CHAR(4)              not null
      constraint CKC_MTP_ULTIMOS4_METODO_P check (MTP_ULTIMOS4 ~ '^[0-9]{4}$'),
   MTP_TITULAR          VARCHAR(60)          not null,
   MTP_MES_VENCE        SMALLINT             not null
      constraint CKC_MTP_MES_VENCE_METODO_P check (MTP_MES_VENCE between 1 and 12),
   MTP_ANIO_VENCE       SMALLINT             not null
      constraint CKC_MTP_ANIO_VENCE_METODO_P check (MTP_ANIO_VENCE >= 2026),
   constraint PK_METODO_PAGO primary key (MTP_CODIGO),
   constraint AK_MTP_TARJETA_METODO_P unique (CLI_CEDULA, MTP_MARCA, MTP_ULTIMOS4, MTP_MES_VENCE, MTP_ANIO_VENCE)
);

comment on table METODO_PAGO is
'Tabla que contiene las tarjetas guardadas por el cliente (solo los últimos 4 dígitos, nunca el número completo ni el CVV)';
comment on column METODO_PAGO.MTP_CODIGO is
'Código de la tarjeta guardada';
comment on column METODO_PAGO.CLI_CEDULA is
'Cliente dueño de la tarjeta';
comment on column METODO_PAGO.MTP_MARCA is
'Marca de la tarjeta';
comment on column METODO_PAGO.MTP_ULTIMOS4 is
'Últimos 4 dígitos';
comment on column METODO_PAGO.MTP_TITULAR is
'Nombre del titular';
comment on column METODO_PAGO.MTP_MES_VENCE is
'Mes de vencimiento';
comment on column METODO_PAGO.MTP_ANIO_VENCE is
'Año de vencimiento';

create index CLIENTE_METODOPAGO_FK on METODO_PAGO (CLI_CEDULA ASC);

/*==============================================================*/
/* Table: CARRITO                                               */
/*==============================================================*/
create table CARRITO (
   CLI_CEDULA           VARCHAR(20)          not null,
   CRR_FECHA_C          TIMESTAMPTZ          not null default now(),
   CRR_FECHA_A          TIMESTAMPTZ          not null default now(),
   constraint PK_CARRITO primary key (CLI_CEDULA)
);

comment on table CARRITO is
'Tabla que contiene el carrito de compras de cada cliente (uno por cliente)';
comment on column CARRITO.CLI_CEDULA is
'Cliente dueño del carrito';
comment on column CARRITO.CRR_FECHA_C is
'Fecha en que se creó el carrito';
comment on column CARRITO.CRR_FECHA_A is
'Fecha de la última actualización del carrito';

/*==============================================================*/
/* Table: PROD_CARRITO                                          */
/*==============================================================*/
create table PROD_CARRITO (
   CLI_CEDULA           VARCHAR(20)          not null,
   PRD_CODIGO           VARCHAR(10)          not null,
   PCA_TALLA            VARCHAR(5)           not null,
   PCA_CANTIDAD         INTEGER              not null
      constraint CKC_PCA_CANTIDAD_PROD_CAR check (PCA_CANTIDAD between 1 and 9999),
   PCA_FECHA            TIMESTAMPTZ          not null default now(),
   constraint PK_PROD_CARRITO primary key (CLI_CEDULA, PRD_CODIGO, PCA_TALLA)
);

comment on table PROD_CARRITO is
'Tabla que contiene los productos que el cliente tiene en su carrito';
comment on column PROD_CARRITO.CLI_CEDULA is
'Carrito (cliente) al que pertenece la línea';
comment on column PROD_CARRITO.PRD_CODIGO is
'Producto (PROD.PRODUCTO del servidor Quito)';
comment on column PROD_CARRITO.PCA_TALLA is
'Talla elegida (U si no usa talla)';
comment on column PROD_CARRITO.PCA_CANTIDAD is
'Unidades';
comment on column PROD_CARRITO.PCA_FECHA is
'Fecha en que se agregó';

create index CARRITO_PRODCARRITO_FK on PROD_CARRITO (CLI_CEDULA ASC);
create index PRODUCTO_PRODCARR_FK on PROD_CARRITO (PRD_CODIGO ASC);

/*==============================================================*/
/* Table: FAVORITO                                              */
/*==============================================================*/
create table FAVORITO (
   CLI_CEDULA           VARCHAR(20)          not null,
   PRD_CODIGO           VARCHAR(10)          not null,
   FAV_FECHA            TIMESTAMPTZ          not null default now(),
   constraint PK_FAVORITO primary key (CLI_CEDULA, PRD_CODIGO)
);

comment on table FAVORITO is
'Tabla que contiene los productos que el cliente guardó para después';
comment on column FAVORITO.CLI_CEDULA is
'Cliente';
comment on column FAVORITO.PRD_CODIGO is
'Producto guardado';
comment on column FAVORITO.FAV_FECHA is
'Fecha en que lo guardó';

create index PRODUCTO_FAVORITO_FK on FAVORITO (PRD_CODIGO ASC);

/*==============================================================*/
/* Table: RESENA                                                */
/*==============================================================*/
create table RESENA (
   CLI_CEDULA           VARCHAR(20)          not null,
   PRD_CODIGO           VARCHAR(10)          not null,
   RES_AUTOR            VARCHAR(60)          not null,
   RES_ESTRELLAS        SMALLINT             not null
      constraint CKC_RES_ESTRELLAS_RESENA check (RES_ESTRELLAS between 1 and 5),
   RES_COMENTARIO       VARCHAR(1000)        not null
      constraint CKC_RES_COMENTARIO_RESENA check (length(trim(RES_COMENTARIO)) >= 10),
   RES_FECHA            TIMESTAMPTZ          not null default now(),
   constraint PK_RESENA primary key (CLI_CEDULA, PRD_CODIGO)
);

comment on table RESENA is
'Tabla que contiene las reseñas de los productos (solo de clientes que compraron el producto)';
comment on column RESENA.CLI_CEDULA is
'Cliente que escribió la reseña';
comment on column RESENA.PRD_CODIGO is
'Producto reseñado';
comment on column RESENA.RES_AUTOR is
'Nombre que se muestra (nombre y primera letra del apellido)';
comment on column RESENA.RES_ESTRELLAS is
'Calificación de 1 a 5 estrellas';
comment on column RESENA.RES_COMENTARIO is
'Comentario del cliente';
comment on column RESENA.RES_FECHA is
'Fecha de la reseña';

create index PRODUCTO_RESENA_FK on RESENA (PRD_CODIGO ASC);

/*==============================================================*/
/* Claves foráneas locales                                      */
/*==============================================================*/
alter table PRODUCTO
   add constraint FK_PRODUCTO_CATEGORIA foreign key (CAT_CODIGO)
      references CATEGORIA (CAT_CODIGO);

alter table PRODUCTO_TALLA
   add constraint FK_PRODTALLA_PRODUCTO foreign key (PRD_CODIGO)
      references PRODUCTO (PRD_CODIGO) on delete cascade;

alter table PROD_CARRITO
   add constraint FK_PRODCARR_CARRITO foreign key (CLI_CEDULA)
      references CARRITO (CLI_CEDULA) on delete cascade;

/*==============================================================*/
/* Seguridad de Supabase: el esquema no se publica en la API     */
/*==============================================================*/
revoke all on schema COMELE from public, anon, authenticated;
revoke all on all tables in schema COMELE from public, anon, authenticated;

/* Comprobación */
select table_name from information_schema.tables where table_schema = 'comele' order by table_name;
