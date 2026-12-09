/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Paso de los datos reales de la tienda 1 al modelo nuevo       */
/* Las tablas que usaba la página se guardan como respaldo en el */
/* esquema ANTERIOR (no se borra nada) y sus datos pasan a PROD  */
/* (Quito) y a COMELE (Guayaquil, por el link LK_COMELE).        */
/* Orden de padres a hijos y con COMMIT entre servidores: el     */
/* disparador de Guayaquil necesita ver al cliente confirmado.   */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO                                      */
/*==============================================================*/

--PUNTO 1: respaldo de las tablas anteriores de la tienda
BEGIN;
create schema if not exists ANTERIOR;
drop view if exists public.vista_resenas;
drop view if exists public.vista_calificaciones;
alter table public.movimiento_stock set schema ANTERIOR;
alter table public.dato_factura     set schema ANTERIOR;
alter table public.pago             set schema ANTERIOR;
alter table public.detalle_pedido   set schema ANTERIOR;
alter table public.pedido           set schema ANTERIOR;
alter table public.carrito          set schema ANTERIOR;
alter table public.favorito         set schema ANTERIOR;
alter table public.resena           set schema ANTERIOR;
alter table public.metodo_pago      set schema ANTERIOR;
alter table public.administrador    set schema ANTERIOR;
alter table public.cliente          set schema ANTERIOR;
alter table public.producto_imagen  set schema ANTERIOR;
alter table public.producto_talla   set schema ANTERIOR;
alter table public.producto         set schema ANTERIOR;
alter table public.categoria        set schema ANTERIOR;
alter table public.tienda           set schema ANTERIOR;
revoke all on schema ANTERIOR from public, anon, authenticated;
COMMIT;

--PUNTO 2: clientes (PROD.CLIENTE)
BEGIN;
INSERT INTO PROD.CLIENTE (CLI_CEDULA, EMP_RUC, CLI_USUARIO, CLI_TIPO_DOCUMENTO, CLI_NOMBRES, CLI_APELLIDOS,
                          CLI_CELULAR, CLI_CORREO, CLI_DIRECCION, CLI_PAIS, CLI_FECHA_REGISTRO)
SELECT upper(trim(c.cli_cedula)), '1793214567001', c.cli_usuario,
       case when c.cli_tipo_documento = 'Pasaporte' then 'P' else 'C' end,
       c.cli_nombres, c.cli_apellidos, trim(c.cli_celular), lower(c.cli_correo), c.cli_direccion, c.cli_pais, c.cli_fecha_registro
  FROM ANTERIOR.cliente c;
COMMIT;

--PUNTO 3: cuentas, administrador, tarjetas, carrito y favoritos en COMELE (Guayaquil) por el link
BEGIN;
INSERT INTO LK_COMELE.USUARIO_A (URA_USUARIO, CLI_CEDULA, URA_CORREO, URA_FECHA_CREACION, URA_ULTIMO_INGRESO)
SELECT c.cli_usuario, upper(trim(c.cli_cedula)), lower(c.cli_correo), c.cli_fecha_registro, NULL FROM ANTERIOR.cliente c;

INSERT INTO LK_COMELE.METODO_PAGO (MTP_CODIGO, CLI_CEDULA, MTP_MARCA, MTP_ULTIMOS4, MTP_TITULAR, MTP_MES_VENCE, MTP_ANIO_VENCE)
SELECT m.mtp_codigo, upper(trim(m.cli_cedula)), m.mtp_marca, m.mtp_ultimos4, m.mtp_titular, m.mtp_mes_vence, m.mtp_anio_vence
  FROM ANTERIOR.metodo_pago m;

INSERT INTO LK_COMELE.CARRITO (CLI_CEDULA, CRR_FECHA_C, CRR_FECHA_A)
SELECT upper(trim(cli_cedula)), min(car_fecha), max(car_fecha) FROM ANTERIOR.carrito GROUP BY cli_cedula;

INSERT INTO LK_COMELE.PROD_CARRITO (CLI_CEDULA, PRD_CODIGO, PCA_TALLA, PCA_CANTIDAD, PCA_FECHA)
SELECT upper(trim(c.cli_cedula)), upper(c.prd_codigo), upper(c.car_talla), c.car_cantidad, c.car_fecha
  FROM ANTERIOR.carrito c
 WHERE EXISTS (SELECT 1 FROM PROD.PRODUCTO_TALLA t WHERE t.PRD_CODIGO = upper(c.prd_codigo) AND t.PTA_TALLA = upper(c.car_talla));

INSERT INTO LK_COMELE.FAVORITO (CLI_CEDULA, PRD_CODIGO, FAV_FECHA)
SELECT upper(trim(cli_cedula)), upper(prd_codigo), fav_fecha FROM ANTERIOR.favorito;
COMMIT;

--PUNTO 4: pedidos con su detalle, pago y datos de factura
BEGIN;
INSERT INTO PROD.PEDIDO (PED_NUMERO, SUC_CODIGO, CLI_CEDULA, PED_FECHA, PED_ESTADO, PED_SUBTOTAL, PED_IVA, PED_TOTAL,
                         PED_CLAVE_PAGO, PED_CODIGO_RETIRO, PED_HORA_RETIRO, PED_FACTURA)
SELECT p.ped_numero, 'SUC' || lpad(p.tie_codigo::text, 3, '0'), upper(trim(p.cli_cedula)), p.ped_fecha, upper(p.ped_estado),
       p.ped_subtotal, p.ped_iva, p.ped_total, p.ped_clave_pago,
       coalesce(p.ped_codigo_retiro, upper(substr(md5(p.ped_numero::text), 1, 6))),
       coalesce(p.ped_hora_estimada, p.ped_fecha + interval '1 hour'), coalesce(p.ped_factura, p.ped_numero)
  FROM ANTERIOR.pedido p;

INSERT INTO PROD.DETALLE_PEDIDO (PED_NUMERO, PRD_CODIGO, DPE_TALLA, DPE_CANTIDAD, DPE_PRECIO_UNI)
SELECT d.ped_numero, upper(d.prd_codigo), upper(d.dpe_talla), d.dpe_cantidad, d.dpe_precio FROM ANTERIOR.detalle_pedido d;

INSERT INTO PROD.PAGO (PAG_CODIGO, PED_NUMERO, MTP_CODIGO, PAG_FORMA, PAG_MARCA, PAG_ULTIMOS4, PAG_MONTO, PAG_FECHA, PAG_ESTADO)
SELECT g.pag_codigo, g.ped_numero, g.mtp_codigo, upper(g.pag_forma), g.pag_marca, g.pag_ultimos4, g.pag_monto, g.pag_fecha,
       case g.pag_estado when 'Aprobado' then 'A' when 'Pendiente' then 'P' else 'N' end
  FROM ANTERIOR.pago g;

INSERT INTO PROD.DATO_FACTURA (PED_NUMERO, DFA_TIPO, DFA_IDENTIFICACION, DFA_NOMBRE, DFA_DIRECCION, DFA_CORREO, DFA_TELEFONO)
SELECT f.ped_numero, upper(f.dfa_tipo), f.dfa_identificacion, f.dfa_nombre, f.dfa_direccion, lower(f.dfa_correo), f.dfa_telefono
  FROM ANTERIOR.dato_factura f;

--las secuencias siguen después del último número usado
SELECT setval('PROD.SEQ_PEDIDO',  greatest((SELECT max(PED_NUMERO)  FROM PROD.PEDIDO), 1));
SELECT setval('PROD.SEQ_FACTURA', greatest((SELECT max(PED_FACTURA) FROM PROD.PEDIDO), 1));
SELECT setval('PROD.SEQ_PAGO',    greatest((SELECT max(PAG_CODIGO)  FROM PROD.PAGO), 1));
COMMIT;

/* Comprobación en Quito */
SELECT 'CLIENTE' tabla, COUNT(*) FROM PROD.CLIENTE UNION ALL
SELECT 'PEDIDO', COUNT(*) FROM PROD.PEDIDO UNION ALL
SELECT 'DETALLE_PEDIDO', COUNT(*) FROM PROD.DETALLE_PEDIDO UNION ALL
SELECT 'PAGO', COUNT(*) FROM PROD.PAGO UNION ALL
SELECT 'USUARIO_A (Guayaquil)', COUNT(*) FROM LK_COMELE.USUARIO_A UNION ALL
SELECT 'METODO_PAGO (Guayaquil)', COUNT(*) FROM LK_COMELE.METODO_PAGO UNION ALL
SELECT 'PROD_CARRITO (Guayaquil)', COUNT(*) FROM LK_COMELE.PROD_CARRITO;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

--PUNTO 1: administrador de la tienda (cuenta de Supabase Auth del dueño de la tienda)
INSERT INTO COMELE.ADMINISTRADOR (ADM_USUARIO, ADM_NOMBRE)
SELECT c.CLI_USUARIO, upper(c.CLI_NOMBRES || ' ' || c.CLI_APELLIDOS)
  FROM LK_PROD.CLIENTE c WHERE c.CLI_USUARIO = '536d59bd-dceb-42e5-9b8d-0950fe961aa8';

--PUNTO 2: la secuencia de tarjetas sigue después de la última
SELECT setval('COMELE.SEQ_METODO_PAGO', greatest((SELECT max(MTP_CODIGO) FROM COMELE.METODO_PAGO), 1));

--PUNTO 3: réplicas y data warehouse con los datos reales
CALL COMELE.SP_REPLICACION();
CALL DWH.SP_CARGA_DW();

SELECT 'ADMINISTRADOR' tabla, COUNT(*) FROM COMELE.ADMINISTRADOR UNION ALL
SELECT 'CLIENTE (réplica)', COUNT(*) FROM COMELE.CLIENTE UNION ALL
SELECT 'HEC_VENTAS', COUNT(*) FROM DWH.HEC_VENTAS;
