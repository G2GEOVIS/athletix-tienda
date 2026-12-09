/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Database links entre los dos servidores (postgres_fdw)        */
/*                                                               */
/* Equivalencia con Oracle (taller 6.2):                         */
/*   tnsnames.ora ............ CREATE SERVER (host y base)       */
/*   CREATE DATABASE LINK .... CREATE USER MAPPING               */
/*   tabla@link .............. IMPORT FOREIGN SCHEMA: las tablas */
/*                             remotas quedan en el esquema      */
/*                             LK_COMELE / LK_PROD               */
/*   tnsping ................. SELECT al otro servidor           */
/*                                                               */
/* Los dos proyectos se conectan por el pooler de Supabase       */
/* (modo sesión, puerto 5432), que acepta IPv4.                  */
/* La clave es la del usuario de enlace del archivo 04.          */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO: link hacia GUAYAQUIL (LK_COMELE)    */
/*==============================================================*/

--PUNTO 1: extensión que permite los links
create extension if not exists postgres_fdw with schema extensions;

--PUNTO 2: "tnsnames": dónde está el servidor Guayaquil
create server SRV_GUAYAQUIL
   foreign data wrapper postgres_fdw
   options (host 'aws-0-us-east-1.pooler.supabase.com', port '5432', dbname 'postgres', fetch_size '500');

--PUNTO 3: "database link": con qué usuario entra Quito a Guayaquil
create user mapping for postgres
   server SRV_GUAYAQUIL
   options (user 'u_enlace_guayaquil.umujfngetzifneqerirl', password 'ESCRIBE_AQUI_LA_CLAVE');

--PUNTO 4: las tablas de COMELE quedan visibles en Quito como LK_COMELE.tabla
create schema if not exists LK_COMELE;
import foreign schema COMELE from server SRV_GUAYAQUIL into LK_COMELE;
revoke all on schema LK_COMELE from public, anon, authenticated;

--PUNTO 5: prueba del link (equivale a SELECT * FROM tab@lk_comele)
select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_comele' order by 1;
select inet_server_addr() as servidor_guayaquil, count(*) as productos_replicados from LK_COMELE.PRODUCTO;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL: link hacia QUITO (LK_PROD)      */
/*==============================================================*/

--PUNTO 1: extensión que permite los links
create extension if not exists postgres_fdw with schema extensions;

--PUNTO 2: "tnsnames": dónde está el servidor Quito
create server SRV_QUITO
   foreign data wrapper postgres_fdw
   options (host 'aws-0-us-east-1.pooler.supabase.com', port '5432', dbname 'postgres', fetch_size '500');

--PUNTO 3: "database link": con qué usuario entra Guayaquil a Quito
create user mapping for postgres
   server SRV_QUITO
   options (user 'u_enlace_quito.baisrbbblgwaghqnhsow', password 'ESCRIBE_AQUI_LA_CLAVE');

--PUNTO 4: las tablas de PROD quedan visibles en Guayaquil como LK_PROD.tabla
create schema if not exists LK_PROD;
import foreign schema PROD from server SRV_QUITO into LK_PROD;
revoke all on schema LK_PROD from public, anon, authenticated;

--PUNTO 5: prueba del link
select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_prod' order by 1;
select count(*) as clientes_en_quito from LK_PROD.CLIENTE;


/*==============================================================*/
/* Para volver a crear los links (si cambia la clave):           */
/*   alter user mapping for postgres server SRV_GUAYAQUIL         */
/*     options (set password 'NUEVA_CLAVE');                      */
/*   drop schema LK_COMELE cascade; (y repetir el PUNTO 4)        */
/*==============================================================*/
