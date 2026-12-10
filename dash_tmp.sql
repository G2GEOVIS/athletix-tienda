create or replace function public.admin_reportes(p_tienda smallint default null) returns jsonb
language plpgsql security definer set search_path = quito, public as $$
declare
  v_suc     varchar := case when p_tienda is null then null else public.api_sucursal_codigo(p_tienda) end;
  v_hoy     date    := (now() at time zone 'America/Guayaquil')::date;
  v_desde   date;
  v_mes     date    := date_trunc('month', v_hoy)::date;
  v_res     jsonb;
begin
  if not public.tiene_rol('ADMINISTRADOR', 'ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO', 'FINANCIERO') then
    raise exception 'Tu rol no puede ver los reportes.';
  end if;
  -- Quien trabaja en una sola tienda ve solo su tienda
  v_suc := coalesce((quito.fn_empleado()).suc_codigo, v_suc);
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
        'pedidos_mes',     count(distinct ped_numero) filter (where cancelado = 'N' and fecha >= v_mes),
        'unidades',        coalesce(sum(cantidad) filter (where cancelado = 'N'), 0),
        'unidades_mes',    coalesce(sum(cantidad) filter (where cancelado = 'N' and fecha >= v_mes), 0),
        -- mismo número de días del mes anterior, para comparar un mes que va por la mitad
        'ventas_mes_ant_parcial', coalesce(sum(vtotal) filter (where cancelado = 'N' and fecha >= v_mes - interval '1 month'
                                                                 and fecha < (v_mes - interval '1 month')::date + (v_hoy - v_mes + 1)), 0))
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
    -- Tallas por reponer con el stock de AHORA (bodegas de Quito + réplica de Mall del Sol) y lo vendido en 30 días según el DWH
    'reponer', (select coalesce(jsonb_agg(jsonb_build_object('tienda', s.suc_descripcion, 'numero_tienda', public.api_sucursal_numero(s.suc_codigo),
                  'bodega', e.bod_codigo, 'codigo', lower(p.prd_codigo), 'producto', p.prd_nombre, 'talla', e.pta_talla,
                  'existencia', e.prb_existencia, 'minimo', p.prd_stock_min, 'vendidas', coalesce(i.vendidas_30_dias, 0))
                  order by (e.prb_existencia = 0) desc, coalesce(i.vendidas_30_dias, 0) desc, e.prb_existencia, s.suc_descripcion), '[]')
                  from (select e.* from quito.v_existencia e join quito.producto p on p.prd_codigo = e.prd_codigo
                         where p.prd_visible = 'S' and e.prb_existencia <= p.prd_stock_min
                           and (v_suc is null or 'SUC' || substr(e.bod_codigo, 2) = v_suc)
                         order by (e.prb_existencia = 0) desc, e.prb_existencia limit 60) e
                  join quito.producto p on p.prd_codigo = e.prd_codigo
                  join quito.sucursal s on s.suc_codigo = 'SUC' || substr(e.bod_codigo, 2)
                  left join lk_dwh.hec_inventario i on i.fecha = (select max(fecha) from lk_dwh.hec_inventario)
                        and i.bod_codigo = e.bod_codigo and i.prd_codigo = e.prd_codigo and i.pta_talla = e.pta_talla),
    'agotadas', (select count(*) from quito.v_existencia e join quito.producto p on p.prd_codigo = e.prd_codigo
                  where p.prd_visible = 'S' and e.prb_existencia = 0 and (v_suc is null or 'SUC' || substr(e.bod_codigo, 2) = v_suc))
  ) into v_res;
  return v_res;
end $$;

create or replace function public.admin_agregar_stock(p_codigo text, p_talla text, p_tienda smallint, p_cantidad integer) returns integer
language plpgsql security definer set search_path = quito, public as $$
declare
  v_suc     varchar := public.api_sucursal_codigo(p_tienda);
  v_bod     varchar := 'B' || substr(public.api_sucursal_codigo(p_tienda), 4);
  v_esquema varchar := quito.fn_fragmento(public.api_sucursal_codigo(p_tienda));
  v_prd     quito.producto%ROWTYPE;
  v_nuevo   integer;
begin
  if not public.puede_editar_productos() then raise exception 'Tu rol no puede cambiar el stock.'; end if;
  if v_esquema is null then raise exception 'Elige una tienda válida.'; end if;
  if not quito.fn_en_alcance(v_suc) then raise exception 'Solo puedes cargar stock en la bodega de tu tienda.'; end if;
  if p_cantidad is null or p_cantidad < 1 or p_cantidad > 1000 then raise exception 'Escribe una cantidad entre 1 y 1000.'; end if;
  select * into v_prd from quito.producto where prd_codigo = upper(p_codigo);
  if v_prd.prd_codigo is null or not exists (select 1 from quito.producto_talla where prd_codigo = v_prd.prd_codigo and pta_talla = upper(p_talla)) then
    raise exception 'Ese producto o talla ya no existe.';
  end if;

  call quito.sp_movimiento_stock(v_esquema, v_bod, v_prd.prd_codigo, upper(p_talla), 'AJUSTE ENTRADA', p_cantidad, null, v_prd.prd_nombre);
  select prb_existencia into v_nuevo from quito.v_existencia where prd_codigo = v_prd.prd_codigo and pta_talla = upper(p_talla) and bod_codigo = v_bod;
  return v_nuevo;
end $$;

revoke execute on function public.admin_agregar_stock(text, text, smallint, integer) from public, anon;
grant execute on function public.admin_agregar_stock(text, text, smallint, integer) to authenticated;
