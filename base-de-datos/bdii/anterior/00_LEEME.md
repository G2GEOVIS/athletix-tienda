# Proyecto Final Base de Datos II · E-commerce ATHLETIX

Base de datos distribuida de la tienda 1 de ATHLETIX (https://g2geovis.github.io/athletix-tienda/) en dos servidores PostgreSQL de Supabase, con replicación y data warehouse. La página de la tienda trabaja directamente sobre este modelo.

## Servidores

| Servidor | Proyecto de Supabase | Esquemas | Contenido |
|---|---|---|---|
| Quito | Athletix (`baisrbbblgwaghqnhsow`) | PROD | Empresa, provincias, ciudades, sucursales, bodegas, catálogo, existencias por bodega, kardex, clientes, pedidos, detalle, pagos y datos de factura |
| Guayaquil | Athletix v2 (`umujfngetzifneqerirl`) | COMELE | Cuentas (USUARIO_A), administradores, tarjetas, carrito, favoritos y reseñas, más las réplicas de CATEGORIA, PRODUCTO, PRODUCTO_TALLA, SUCURSAL y CLIENTE |
| Guayaquil | Athletix v2 | DWH | Modelo estrella: HEC_VENTAS con DIM_CLIENTE, DIM_CATEGORIA, DIM_PRODUCTO, DIM_SUCURSAL, DIM_FORMA_PAGO y DIM_TIEMPO |

Los links son `LK_COMELE` (Quito → Guayaquil) y `LK_PROD` (Guayaquil → Quito), creados con postgres_fdw. Las tablas de la tienda 2 (esquema `public` del proyecto Athletix v2) no se tocaron. Las tablas anteriores de la tienda 1 quedaron como respaldo en el esquema `ANTERIOR` del servidor Quito.

## Orden de los archivos

| Archivo | Servidor | Qué hace |
|---|---|---|
| 01_QUITO_modelo_prod.sql | Quito | Tablas de PROD con checks, comentarios, índices y claves foráneas |
| 02_GUAYAQUIL_modelo_comele.sql | Guayaquil | Tablas de COMELE y tablas réplica |
| 03_GUAYAQUIL_modelo_dwh.sql | Guayaquil | Dimensiones y tabla de hechos |
| 04_usuarios_y_roles.sql | Parte A Quito, parte B Guayaquil | Usuarios de enlace y roles con sus GRANT |
| 05_database_links.sql | Parte A Quito, parte B Guayaquil | Servidores, user mapping e IMPORT FOREIGN SCHEMA |
| 06_disparadores.sql | Parte A Quito, parte B Guayaquil | Kardex, hora de retiro e integridad referencial distribuida |
| 07_QUITO_inserts_prod.sql | Quito | Datos iniciales: empresa, ubicación, sucursales, bodegas, transacciones, catálogo y existencias |
| 08_QUITO_procedimientos.sql | Quito | sp_registrar_pedido, sp_cambiar_estado, sp_cancelar_pedido, sp_ajustar_stock |
| 09_GUAYAQUIL_replicacion.sql | Guayaquil | sp_replicacion (MERGE + DELETE) y job cada minuto |
| 10_GUAYAQUIL_carga_dwh.sql | Guayaquil | sp_carga_dw y job diario |
| 11_QUITO_api_tienda.sql | Quito | Funciones que usa la página (catálogo, carrito, compra, pedidos, reseñas, administrador) |
| 12_migracion_datos_tienda1.sql | Parte A Quito, parte B Guayaquil | Paso de los clientes, pedidos, tarjetas y carritos reales al modelo nuevo |
| 13_consultas_demostracion.sql | Los dos | Consultas para la presentación |

## Equivalencias con lo visto en Oracle

| Oracle (talleres) | Aquí (PostgreSQL en Supabase) |
|---|---|
| PDB | Esquema (PROD, COMELE, DWH) |
| tnsnames.ora | CREATE SERVER con el host del otro proyecto |
| CREATE DATABASE LINK | CREATE USER MAPPING + IMPORT FOREIGN SCHEMA |
| tabla@link | LK_COMELE.tabla / LK_PROD.tabla |
| DBMS_SCHEDULER | pg_cron (cron.schedule, cron.job, cron.job_run_details) |
| V$SESSION | pg_stat_activity con pg_blocking_pids |
| EXPLAIN PLAN | EXPLAIN ANALYZE |

## Claves

Las claves de los usuarios de enlace (`U_ENLACE_QUITO`, `U_ENLACE_GUAYAQUIL`) no están en ningún archivo: en los scripts aparecen como `ESCRIBE_AQUI_LA_CLAVE`.

## Herramienta para la presentación

pgAdmin 4 con dos conexiones (Host: aws-0-us-east-1.pooler.supabase.com, puerto 5432, base postgres):
- Quito: usuario `postgres.baisrbbblgwaghqnhsow`
- Guayaquil: usuario `postgres.umujfngetzifneqerirl`

La contraseña es la de la base de cada proyecto (Supabase → Project Settings → Database).
