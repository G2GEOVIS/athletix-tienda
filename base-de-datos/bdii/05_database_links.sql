/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Database links entre los dos servidores (postgres_fdw)        */
/*                                                               */
/* Equivalencia con Oracle (taller 6.2):                         */
/*   tnsnames.ora ............ CREATE SERVER (host y base)       */
/*   CREATE DATABASE LINK .... CREATE USER MAPPING               */
/*   tabla@link .............. LK_GUAYAQUIL.tabla / LK_QUITO.tabla*/
/*   tnsping ................. SELECT al otro servidor           */
/* Los proyectos se conectan por el pooler de Supabase (modo     */
/* sesión, puerto 5432). La clave es la del usuario de enlace.   */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO: link hacia GUAYAQUIL (LK_GUAYAQUIL) */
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

--PUNTO 4: las tablas del servidor Guayaquil quedan como LK_GUAYAQUIL.tabla
create schema if not exists LK_GUAYAQUIL;
import foreign schema GUAYAQUIL from server SRV_GUAYAQUIL into LK_GUAYAQUIL;
revoke all on schema LK_GUAYAQUIL from public, anon, authenticated;

--PUNTO 5: prueba del link (equivale a SELECT * FROM tab@lk_guayaquil)
select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_guayaquil' order by 1;
select count(*) as productos_en_guayaquil from LK_GUAYAQUIL.PRODUCTO;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL: link hacia QUITO (LK_QUITO)     */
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

--PUNTO 4: las tablas del servidor Quito quedan como LK_QUITO.tabla
create schema if not exists LK_QUITO;
import foreign schema QUITO from server SRV_QUITO into LK_QUITO;
revoke all on schema LK_QUITO from public, anon, authenticated;

--PUNTO 5: prueba del link
select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_quito' order by 1;
select count(*) as clientes_en_quito from LK_QUITO.CLIENTE;
