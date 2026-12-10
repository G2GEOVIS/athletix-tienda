/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Dashboard del administrador (pestaña "Reportes" de la tienda) */
/* La página se conecta a QUITO; el DWH está en GUAYAQUIL. Por   */
/* eso Quito lee el DWH por un link (LK_DWH) y la función        */
/* PUBLIC.ADMIN_REPORTES devuelve todo el tablero en un JSON,    */
/* solo si quien la llama es administrador.                      */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR GUAYAQUIL: el usuario de enlace puede leer */
/* el DWH (solo lectura, con el rol ROL_ANALISTA_DWH)            */
/*==============================================================*/
grant usage on schema DWH to ROL_ANALISTA_DWH;
grant select on all tables in schema DWH to ROL_ANALISTA_DWH;
grant ROL_ANALISTA_DWH to U_ENLACE_GUAYAQUIL;

select grantee, table_name, privilege_type from information_schema.role_table_grants
 where table_schema = 'dwh' and grantee = 'rol_analista_dwh' order by 2;


/*==============================================================*/
/* PARTE B - SERVIDOR QUITO: link al DWH y función del tablero   */
/*==============================================================*/
drop schema if exists LK_DWH cascade;
create schema LK_DWH;
import foreign schema DWH from server SRV_GUAYAQUIL into LK_DWH;
revoke all on schema LK_DWH from public, anon, authenticated;

/*--------------------------------------------------------------*/
/* ADMIN_REPORTES(p_tienda): tablero de los últimos 6 meses     */
/* (o desde el primer mes con ventas).                          */
/* p_tienda = 1, 2 o 3 filtra una sucursal; null = las tres.    */
/* Las ventas no cuentan los pedidos cancelados.                */
/*--------------------------------------------------------------*/
create or replace function public.admin_reportes(p_tienda smallint default null) returns jsonb
language plpgsql security definer set search_path = quito, public as $$
declare
  v_suc     varchar := case when p_tienda is null then null else public.api_sucursal_codigo(p_tienda) end;
  v_hoy     date    := (now() at time zone 'America/Guayaquil')::date;
  v_desde   date;
  v_mes     date    := date_trunc('month', v_hoy)::date;
  v_res     jsonb;
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede ver los reportes.'; end if;
  -- Últimos 6 meses, o desde el primer mes con ventas si la tienda es más nueva
  v_desde := greatest((date_trunc('month', v_hoy) - interval '5 months')::date,
                      coalesce((select date_trunc('month', min(fecha))::date from lk_dwh.hec_ventas), v_mes));

  --PUNTO 1: ventas del periodo (una sola lectura del DWH por el link)
  create temporary table if not exists tmp_rep (ped_numero integer, fecha date, hora numeric, suc_codigo varchar, prd_codigo varchar,
         cat_codigo varchar, pag_forma varchar, cancelado varchar, cantidad integer, vtotal numeric) on commit drop;
  delete from tmp_rep where true;  -- Supabase (pg_safeupdate) no acepta DELETE sin WHERE desde la página
  insert into tmp_rep
  select ped_numero, fecha, hora, suc_codigo, prd_codigo, cat_codigo, pag_forma, cancelado, dpe_cantidad, vtotal
    from lk_dwh.hec_ventas
   where fecha >= v_desde and (v_suc is null or suc_codigo = v_suc);

  --PUNTO 2: el tablero
  select jsonb_build_object(
    'actualizado', (select max(fecha) from lk_dwh.control_carga where proceso = 'SP_CARGA_DW'),
    'desde', v_desde,
    'indicadores', (select jsonb_build_object(
        'ventas',          coalesce(sum(vtotal) filter (where cancelado = 'N'), 0),
        'pedidos',         count(distinct ped_numero) filter (where cancelado = 'N'),
        'ticket',          round(coalesce(sum(vtotal) filter (where cancelado = 'N'), 0)
                                 / nullif(count(distinct ped_numero) filter (where cancelado = 'N'), 0), 2),
        'cancelados',      count(distinct ped_numero) filter (where cancelado = 'S'),
        'todos',           count(distinct ped_numero),
        'ventas_mes',      coalesce(sum(vtotal) filter (where cancelado = 'N' and fecha >= v_mes), 0),
        'ventas_mes_ant',  coalesce(sum(vtotal) filter (where cancelado = 'N' and fecha >= v_mes - interval '1 month' and fecha < v_mes), 0),
        'pedidos_mes',     count(distinct ped_numero) filter (where cancelado = 'N' and fecha >= v_mes))
      from tmp_rep),
    'por_mes', (select jsonb_agg(jsonb_build_object('mes', to_char(m, 'YYYY-MM'),
                  'ventas', (select coalesce(sum(vtotal), 0) from tmp_rep where cancelado = 'N' and fecha >= m and fecha < m + interval '1 month'),
                  'pedidos', (select count(distinct ped_numero) from tmp_rep where cancelado = 'N' and fecha >= m and fecha < m + interval '1 month'))
                  order by m)
                  from generate_series(v_desde, v_mes, interval '1 month') m),
    'por_tienda', (select coalesce(jsonb_agg(jsonb_build_object('tienda', s.suc_descripcion, 'servidor', s.servidor,
                  'ventas', coalesce(x.ventas, 0), 'pedidos', coalesce(x.pedidos, 0)) order by coalesce(x.ventas, 0) desc), '[]')
                  from lk_dwh.dim_sucursal s
                  left join (select suc_codigo, sum(vtotal) ventas, count(distinct ped_numero) pedidos from tmp_rep where cancelado = 'N' group by 1) x
                         on x.suc_codigo = s.suc_codigo
                 where v_suc is null or s.suc_codigo = v_suc),
    'por_categoria', (select coalesce(jsonb_agg(jsonb_build_object('categoria', c.cat_descripcion, 'ventas', x.ventas) order by x.ventas desc), '[]')
                  from (select cat_codigo, sum(vtotal) ventas from tmp_rep where cancelado = 'N' group by 1) x
                  join lk_dwh.dim_categoria c on c.cat_codigo = x.cat_codigo),
    'por_franja', (select coalesce(jsonb_agg(jsonb_build_object('franja', f.franja, 'pedidos', f.pedidos) order by f.hora), '[]')
                  from (select d.franja, min(d.hora) hora, count(distinct r.ped_numero) filter (where r.cancelado = 'N') pedidos
                          from lk_dwh.dim_hora d left join tmp_rep r on r.hora = d.hora
                         group by d.franja) f),
    'por_forma', (select coalesce(jsonb_agg(jsonb_build_object('forma', case x.pag_forma when 'TARJETA' then 'Tarjeta' else 'En tienda' end,
                  'pedidos', x.pedidos, 'ventas', x.ventas) order by x.pedidos desc), '[]')
                  from (select pag_forma, count(distinct ped_numero) pedidos, sum(vtotal) ventas from tmp_rep where cancelado = 'N' group by 1) x),
    'top', (select coalesce(jsonb_agg(jsonb_build_object('producto', p.prd_nombre, 'codigo', lower(p.prd_codigo), 'unidades', x.unidades, 'ventas', x.ventas)
                  order by x.unidades desc, x.ventas desc), '[]')
                  from (select prd_codigo, sum(cantidad) unidades, sum(vtotal) ventas from tmp_rep where cancelado = 'N'
                         group by 1 order by 2 desc, 3 desc limit 5) x
                  join lk_dwh.dim_producto p on p.prd_codigo = x.prd_codigo),
    'reponer', (select coalesce(jsonb_agg(jsonb_build_object('tienda', s.suc_descripcion, 'producto', p.prd_nombre, 'talla', i.pta_talla,
                  'existencia', i.prb_existencia, 'minimo', i.prd_stock_min, 'vendidas', i.vendidas_30_dias)
                  order by i.vendidas_30_dias desc, i.prb_existencia, s.suc_descripcion), '[]')
                  from (select * from lk_dwh.hec_inventario
                         where fecha = (select max(fecha) from lk_dwh.hec_inventario) and bajo_minimo = 'S'
                           and (v_suc is null or suc_codigo = v_suc)
                         order by vendidas_30_dias desc, prb_existencia limit 8) i
                  join lk_dwh.dim_sucursal s on s.suc_codigo = i.suc_codigo
                  join lk_dwh.dim_producto p on p.prd_codigo = i.prd_codigo)
  ) into v_res;
  return v_res;
end $$;

revoke execute on function public.admin_reportes(smallint) from public, anon;
grant execute on function public.admin_reportes(smallint) to authenticated;

/* Comprobación (como postgres no es administrador de la tienda: se prueba desde la página o con el bloque del archivo 14) */
select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_dwh' order by 1;
