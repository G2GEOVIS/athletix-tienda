# Proyecto Final Base de Datos II · E-commerce ATHLETIX

Base de datos distribuida de la tienda 1 de ATHLETIX (https://g2geovis.github.io/athletix-tienda/) en dos servidores PostgreSQL de Supabase, uno para Quito y otro para Guayaquil, con replicación en los dos sentidos y un data warehouse. La página de la tienda trabaja directamente sobre este modelo, por lo que cada compra hecha en la página queda en el servidor de la ciudad donde se retira.

## Cómo se repartieron los datos

La empresa tiene tres sucursales: Quicentro y El Recreo en Quito, y Mall del Sol en Guayaquil. Los datos que cambian con cada venta se fragmentaron horizontalmente por ciudad, ya que cada sucursal trabaja sobre todo con su propia bodega y sus propios pedidos, mientras que el catálogo y los clientes son de toda la empresa y se quedaron en la matriz (Quito).

| Servidor | Proyecto de Supabase | Esquema | Qué tiene |
|---|---|---|---|
| Quito | Athletix (`baisrbbblgwaghqnhsow`) | QUITO | Datos globales: empresa, provincias, ciudades, sucursales, transacciones, catálogo (categorías, productos, tallas e imágenes), clientes, cuentas, administradores, tarjetas, carrito, favoritos y reseñas |
| Quito | Athletix | QUITO | Fragmento Quito (SUC001 y SUC002): bodegas B001 y B002, existencias, pedidos, detalle, pagos, datos de factura y kardex |
| Quito | Athletix | QUITO | Réplica EXISTENCIA_GUAYAQUIL con el stock de Mall del Sol |
| Guayaquil | Athletix v2 (`umujfngetzifneqerirl`) | GUAYAQUIL | Fragmento Guayaquil (SUC003): bodega B003, existencias, pedidos, detalle, pagos, datos de factura y kardex |
| Guayaquil | Athletix v2 | GUAYAQUIL | Réplicas de CATEGORIA, PRODUCTO, PRODUCTO_TALLA, SUCURSAL, TRANSACCION, USUARIO_BD_CLIENTE y CLIENTE (fragmento vertical: sin correo, celular, dirección ni cuenta) |
| Guayaquil | Athletix v2 | DWH | Modelo estrella: HEC_VENTAS y HEC_INVENTARIO con DIM_CLIENTE, DIM_CATEGORIA, DIM_PRODUCTO, DIM_SUCURSAL, DIM_FORMA_PAGO, DIM_TIEMPO y DIM_HORA |

Los CHECK de cada fragmento (por ejemplo `CKC_SUC_CODIGO_PEDIDO`) no dejan guardar un pedido de Guayaquil en Quito ni al revés. En Quito las vistas `V_PEDIDO`, `V_DETALLE_PEDIDO`, `V_PAGO`, `V_DATO_FACTURA`, `V_BODEGA`, `V_KARDEX` y `V_EXISTENCIA` vuelven a juntar los fragmentos, así la página consulta los pedidos de un cliente sin saber en qué servidor está cada uno.

Los links son `LK_GUAYAQUIL` (Quito → Guayaquil) y `LK_QUITO` (Guayaquil → Quito), creados con postgres_fdw. Las tablas de la tienda 2 (esquema `public` del proyecto Athletix v2) no se tocaron.

## Transacción distribuida

Cuando un cliente compra y elige retirar en Mall del Sol, el procedimiento `QUITO.SP_REGISTRAR_PEDIDO` crea el pedido, el detalle y el pago en el servidor Guayaquil por el link, baja el stock de la bodega B003 con bloqueo de fila (`FOR UPDATE`) y deja la venta en el kardex de Guayaquil. Si una talla no alcanza, se deshace todo en los dos servidores. Del lado de Guayaquil, los disparadores revisan en Quito que el cliente, la talla y la tarjeta existan antes de aceptar la fila (integridad referencial distribuida).

## Replicación

| Sentido | Procedimiento | Job | Tablas |
|---|---|---|---|
| Quito → Guayaquil | `GUAYAQUIL.SP_REPLICACION` | `job_replicacion`, cada minuto, en Guayaquil | CATEGORIA, PRODUCTO, PRODUCTO_TALLA, SUCURSAL, TRANSACCION, CLIENTE |
| Guayaquil → Quito | `QUITO.SP_REPLICAR_EXISTENCIAS` | `job_existencias`, cada minuto, en Quito | Existencias de la bodega B003 |

Las dos usan MERGE para insertar o actualizar y un DELETE para lo que ya no existe en el origen. Con la réplica del catálogo y los clientes, Mall del Sol puede seguir consultando productos aunque Quito no responda, y con la réplica del stock la página muestra las unidades de las tres bodegas sin ir a Guayaquil en cada visita.

## Data warehouse

`DWH.SP_CARGA_DW` llena las dimensiones y HEC_VENTAS con las ventas de las tres sucursales (fragmento Quito por el link y fragmento Guayaquil local). Los pedidos cancelados también entran, marcados con `CANCELADO = 'S'`, por lo que se puede medir cuánto se cancela en cada tienda. `DWH.SP_CARGA_INVENTARIO` guarda cada día una foto del stock de cada talla en cada bodega, con las unidades vendidas en los últimos 30 días y si está bajo el mínimo. Los jobs `job_carga_inventario` y `job_carga_dw` corren cada hora, y cada carga queda anotada en `DWH.CONTROL_CARGA`.

El administrador ve estos datos en la pestaña **Reportes** de su panel en la tienda: la página llama a `ADMIN_REPORTES` en Quito, y esa función lee el DWH de Guayaquil por el link `LK_DWH`. Con este modelo se responde, por ejemplo, cuánto vende cada sucursal, qué categoría vende más cada mes, a qué hora compran los clientes, si pagan más con tarjeta o en la tienda, quiénes son clientes frecuentes y qué tallas hay que reponer en cada bodega.

## Orden de los archivos

| Archivo | Servidor | Qué hace |
|---|---|---|
| 01_QUITO_modelo.sql | Quito | Tablas globales y del fragmento Quito con checks, comentarios, índices y claves foráneas |
| 02_GUAYAQUIL_modelo.sql | Guayaquil | Tablas del fragmento Guayaquil y tablas réplica |
| 03_GUAYAQUIL_modelo_dwh.sql | Guayaquil | Dimensiones y tablas de hechos |
| 04_usuarios_y_roles.sql | Parte A Quito, parte B Guayaquil | Usuarios de enlace y roles con sus GRANT |
| 05_database_links.sql | Parte A Quito, parte B Guayaquil | Servidores, user mapping e IMPORT FOREIGN SCHEMA |
| 06_disparadores.sql | Parte A Quito, parte B Guayaquil | Hora de retiro, números de registro e integridad referencial distribuida |
| 07_QUITO_inserts.sql | Quito | Datos iniciales: empresa, ubicación, sucursales, transacciones, catálogo y stock de B001 y B002 con su kardex |
| 08_GUAYAQUIL_inserts.sql | Guayaquil | Bodega B003 con su stock y kardex (después de la primera replicación) |
| 09_QUITO_procedimientos.sql | Quito | sp_registrar_pedido, sp_cambiar_estado, sp_cancelar_pedido, sp_ajustar_stock y sp_movimiento_stock |
| 10_replicacion.sql | Parte A Guayaquil, parte B Quito | Replicación en los dos sentidos y sus jobs |
| 11_GUAYAQUIL_carga_dwh.sql | Guayaquil | Carga del DWH y de la foto de inventario, con sus jobs |
| 12_QUITO_api_tienda.sql | Quito | Vistas globales y funciones que usa la página (catálogo, carrito, compra, pedidos, reseñas, administrador) |
| 13_migracion.sql | Por partes | Paso de la primera versión (PROD y COMELE) a este diseño sin perder clientes, pedidos ni stock |
| 14_consultas_demostracion.sql | Los dos | Consultas para la presentación |
| 15_QUITO_datos_prueba.sql | Quito | Historial de compras de prueba para los clientes que ya tienen cuenta (las tres tiendas, con pagos, facturas y cancelados) |
| 16_dashboard_admin.sql | Parte A Guayaquil, parte B Quito | Link LK_DWH y función ADMIN_REPORTES del dashboard del administrador |
| 17_roles.sql | Parte A Quito, parte B Guayaquil | Roles de la tienda (ROL, EMPLEADO y control en cada función del panel) y roles de la base para pgAdmin y SQL Developer |
| 18_funciones_sqldeveloper.sql | Parte A Guayaquil, parte B Quito | Funciones para la demostración desde SQL Developer (cargar el DWH, replicar al momento, pruebas que se deshacen solas) |
| 19_kardex_automatico.sql | Parte A Guayaquil, parte B Quito | Disparador que registra en el KARDEX cualquier cambio manual de stock (AJUSTE ENTRADA/SALIDA) y existencias por tienda en el catálogo |
| 20_rol_cliente.sql | Parte A Quito, parte B Guayaquil | ROL_CLIENTE y U_CLIENTE: solo leen el catálogo y las sucursales |
| 21_seguridad_cliente.sql | Parte A Quito, parte B Guayaquil | Row Level Security: U_CLIENTE ve solo sus pedidos, pagos y facturas; vista QUITO.V_MIS_FACTURAS |
| 22_distribucion_segura.sql | Parte A Quito, parte B Guayaquil, parte C Quito | Fragmentación vertical de CLIENTE (sin correo, celular ni cuenta en Guayaquil) y mínimo privilegio en el link |
| 23_auditoria.sql | Parte A Quito, parte B Guayaquil | Tabla AUDITORIA con disparadores en pedidos, pagos, facturas, stock, precios, clientes y personal |
| 24_control_replicacion.sql | Parte A Guayaquil, parte B Quito | CONTROL_REPLICACION, jobs controlados, V_VERIFICAR_REPLICACION y V_INSTANCIAS |

En una instalación nueva el orden es 01, 02, 03, 04, 05, 06, 07, 09, 10 parte A, 08, 10 parte B, 11, 12, 16, 17, 18, 19, 20, 21, 22, 23 y 24. El 17 reemplaza la tabla ADMINISTRADOR por EMPLEADO y vuelve a crear las funciones del panel con el control de rol, por eso siempre va después del 12 y del 16. El archivo 13 solo se usó una vez, en la base que ya estaba en uso. La primera versión de los scripts está en la carpeta `anterior`.

## Roles

| Rol de la tienda | Qué puede hacer |
|---|---|
| Cliente | Toda cuenta sin rol: compra, carrito, favoritos, reseñas y sus pedidos |
| Administrador | Todo el panel, incluida la pestaña Equipo para dar y quitar roles |
| Encargado de tienda | Atiende y cambia el estado de los pedidos de su tienda; ve su stock y sus reportes |
| Gestor de inventario | Crea y edita productos y ajusta el stock (de la bodega de su tienda o de todas) |
| Financiero | Ve pedidos, pagos y reportes, sin cambiar nada |

En la base, ROL_CLIENTE (usuario U_CLIENTE) solo lee el catálogo y las sucursales.

Los roles se guardan en `QUITO.ROL` y `QUITO.EMPLEADO`, y cada función del panel los revisa con `TIENE_ROL` y `FN_EN_ALCANCE` (un empleado con sucursal solo ve su fragmento). Para quien entra con pgAdmin o SQL Developer están los roles de la base `ROL_GESTOR_INVENTARIO` y `ROL_FINANCIERO`, con los usuarios de ejemplo `U_INVENTARIO` y `U_FINANCIERO` en los dos servidores.

## Equivalencias con lo visto en Oracle

| Oracle (talleres) | Aquí (PostgreSQL en Supabase) |
|---|---|
| PDB | Esquema (QUITO, GUAYAQUIL, DWH) |
| tnsnames.ora | CREATE SERVER con el host del otro proyecto |
| CREATE DATABASE LINK | CREATE USER MAPPING + IMPORT FOREIGN SCHEMA |
| tabla@link | LK_GUAYAQUIL.tabla / LK_QUITO.tabla |
| Vista con UNION ALL de tabla y tabla@link | QUITO.V_PEDIDO y las demás vistas globales |
| DBMS_SCHEDULER | pg_cron (cron.schedule, cron.job, cron.job_run_details) |
| V$SESSION / V$LOCK | pg_stat_activity con pg_blocking_pids |
| EXPLAIN PLAN | EXPLAIN ANALYZE |

## Claves

Las claves de los usuarios de enlace (`U_ENLACE_QUITO`, `U_ENLACE_GUAYAQUIL`) no están en ningún archivo: en los scripts aparecen como `ESCRIBE_AQUI_LA_CLAVE`.

## Herramienta para la presentación

pgAdmin 4 con dos conexiones (Host: aws-0-us-east-1.pooler.supabase.com, puerto 5432, base postgres):
- Quito: usuario `postgres.baisrbbblgwaghqnhsow`
- Guayaquil: usuario `postgres.umujfngetzifneqerirl`

La contraseña es la de la base de cada proyecto (Supabase → Project Settings → Database).
