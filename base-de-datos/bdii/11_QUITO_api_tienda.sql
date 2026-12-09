/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: QUITO - Funciones que usa la página de la tienda 1  */
/* La página (Supabase JS) solo llama a estas funciones; ellas   */
/* leen y escriben en PROD (local) y en COMELE (Guayaquil, por   */
/* el link LK_COMELE). Devuelven los datos con los nombres que   */
/* la página ya usaba, por eso las vistas no cambian.            */
/* Todas son SECURITY DEFINER y revisan quién está conectado     */
/* (auth.uid()) antes de mostrar o cambiar algo.                 */
/*==============================================================*/
set search_path = public;

/*==============================================================*/
/* Ayudas                                                       */
/*==============================================================*/
-- Cédula del cliente conectado
create or replace function public.mi_cedula() returns varchar
language sql stable security definer set search_path = prod, public as $$
  select cli_cedula from prod.cliente where cli_usuario = auth.uid();
$$;

-- ¿El usuario conectado es administrador? (tabla ADMINISTRADOR del servidor Guayaquil)
create or replace function public.es_admin() returns boolean
language plpgsql stable security definer set search_path = prod, public as $$
begin
  if auth.uid() is null then return false; end if;
  return exists (select 1 from lk_comele.administrador where adm_usuario = auth.uid());
end $$;

-- Conversión de códigos del modelo a los de la página
create or replace function public.api_sucursal_numero(v varchar) returns smallint
language sql immutable as $$ select substr(v, 4)::smallint $$;
create or replace function public.api_sucursal_codigo(n smallint) returns varchar
language sql immutable as $$ select 'SUC' || lpad(n::text, 3, '0') $$;
create or replace function public.api_estado(v varchar) returns varchar
language sql immutable as $$ select initcap(lower(v)) $$;
create or replace function public.api_forma(v varchar) returns varchar
language sql immutable as $$ select case v when 'TARJETA' then 'Tarjeta' else 'En tienda' end $$;
create or replace function public.api_pago_estado(v char) returns varchar
language sql immutable as $$ select case v when 'A' then 'Aprobado' when 'P' then 'Pendiente' else 'Anulado' end $$;
create or replace function public.api_genero(v char) returns varchar
language sql immutable as $$ select case v when 'H' then 'Hombre' when 'M' then 'Mujer' else 'Unisex' end $$;
create or replace function public.api_codigo_pedido(n integer, f timestamptz) returns text
language sql immutable as $$ select 'AX-' || to_char(f, 'YYYY') || '-' || lpad(n::text, 5, '0') $$;

/*==============================================================*/
/* Catálogo (lo puede ver cualquiera)                           */
/*==============================================================*/
create or replace function public.catalogo() returns jsonb
language plpgsql stable security definer set search_path = prod, public as $$
declare
  v_admin boolean := public.es_admin();
begin
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'prd_codigo', lower(p.prd_codigo),
      'cat_codigo', substr(p.cat_codigo, 2)::int,
      'prd_nombre', p.prd_nombre,
      'prd_descripcion', p.prd_descripcion,
      'prd_genero', public.api_genero(p.prd_genero),
      'prd_precio', p.prd_precio_venta,
      'prd_visible', p.prd_visible = 'S',
      'prd_tiene_talla', p.prd_tiene_talla = 'S',
      'prd_etiqueta', p.prd_etiqueta,
      'prd_caracteristicas', p.prd_caracteristicas,
      'prd_ficha', p.prd_ficha,
      'producto_talla', (select coalesce(jsonb_agg(jsonb_build_object('pta_talla', t.pta_talla,
                                 'pta_cantidad', prod.fn_existencia_total(t.prd_codigo, t.pta_talla))), '[]')
                           from prod.producto_talla t where t.prd_codigo = p.prd_codigo),
      'producto_imagen', (select coalesce(jsonb_agg(jsonb_build_object('pim_orden', i.pim_orden, 'pim_url', i.pim_url,
                                 'pim_descripcion', i.pim_descripcion) order by i.pim_orden), '[]')
                            from prod.producto_imagen i where i.prd_codigo = p.prd_codigo)) order by p.prd_codigo)
      from prod.producto p
     where p.prd_visible = 'S' or v_admin), '[]');
end $$;

create or replace function public.sucursales() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'tie_codigo', public.api_sucursal_numero(s.suc_codigo),
           'tie_nombre', s.suc_descripcion, 'tie_direccion', s.suc_direccion,
           'tie_ciudad', initcap(lower(c.ciu_nombre)), 'tie_horario', s.suc_horario,
           'tie_apertura', s.suc_hora_apertura, 'tie_cierre', s.suc_hora_cierre) order by s.suc_codigo), '[]')
    from prod.sucursal s join prod.ciudad c on c.ciu_codigo = s.ciu_codigo;
$$;

/*==============================================================*/
/* Reseñas (COMELE.RESENA en Guayaquil)                         */
/*==============================================================*/
create or replace function public.calificaciones() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(prd_codigo), 'promedio', promedio, 'opiniones', opiniones)), '[]')
    from (select prd_codigo, round(avg(res_estrellas), 1) promedio, count(*) opiniones
            from lk_comele.resena group by prd_codigo) x;
$$;

create or replace function public.resenas_producto(p_codigo text) returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(r.prd_codigo), 'es_mia', r.cli_cedula = public.mi_cedula(),
           'autor', r.res_autor, 'res_estrellas', r.res_estrellas, 'res_comentario', r.res_comentario, 'res_fecha', r.res_fecha)
           order by r.res_fecha desc), '[]')
    from (select * from lk_comele.resena where prd_codigo = upper(p_codigo) order by res_fecha desc limit 50) r;
$$;

create or replace function public.mis_resenas() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(r.prd_codigo), 'es_mia', true, 'autor', r.res_autor,
           'res_estrellas', r.res_estrellas, 'res_comentario', r.res_comentario, 'res_fecha', r.res_fecha)), '[]')
    from lk_comele.resena r where r.cli_cedula = public.mi_cedula();
$$;

create or replace function public.guardar_resena(p_producto text, p_estrellas integer, p_comentario text) returns boolean
language plpgsql security definer set search_path = prod, public as $$
declare
  v_cedula varchar := public.mi_cedula();
  v_autor  varchar;
  v_codigo varchar := upper(p_producto);
begin
  if v_cedula is null then raise exception 'Inicia sesión para continuar.'; end if;
  if p_estrellas is null or p_estrellas not between 1 and 5 then raise exception 'Elige de 1 a 5 estrellas.'; end if;
  if length(trim(coalesce(p_comentario, ''))) < 10 then raise exception 'Escribe al menos 10 caracteres en tu reseña.'; end if;
  if length(p_comentario) > 1000 then raise exception 'Tu reseña puede tener hasta 1000 caracteres.'; end if;
  if not exists (select 1 from prod.pedido p join prod.detalle_pedido d on d.ped_numero = p.ped_numero
                  where p.cli_cedula = v_cedula and d.prd_codigo = v_codigo and p.ped_estado <> 'CANCELADO') then
    raise exception 'Solo puedes reseñar productos que compraste.';
  end if;
  select split_part(cli_nombres, ' ', 1) || ' ' || left(cli_apellidos, 1) || '.' into v_autor from prod.cliente where cli_cedula = v_cedula;

  update lk_comele.resena set res_estrellas = p_estrellas, res_comentario = trim(p_comentario), res_autor = v_autor, res_fecha = now()
   where cli_cedula = v_cedula and prd_codigo = v_codigo;
  if not found then
    insert into lk_comele.resena (cli_cedula, prd_codigo, res_autor, res_estrellas, res_comentario, res_fecha)
    values (v_cedula, v_codigo, v_autor, p_estrellas, trim(p_comentario), now());
  end if;
  return true;
end $$;

create or replace function public.borrar_resena(p_producto text) returns boolean
language plpgsql security definer set search_path = prod, public as $$
begin
  delete from lk_comele.resena where cli_cedula = public.mi_cedula() and prd_codigo = upper(p_producto);
  return true;
end $$;

/*==============================================================*/
/* Cliente                                                      */
/*==============================================================*/
create or replace function public.api_cliente_json(c prod.cliente) returns jsonb
language sql stable as $$
  select jsonb_build_object('cli_usuario', c.cli_usuario, 'cli_cedula', c.cli_cedula, 'cli_pais', c.cli_pais,
           'cli_tipo_documento', case c.cli_tipo_documento when 'C' then 'Cédula' else 'Pasaporte' end,
           'cli_nombres', c.cli_nombres, 'cli_apellidos', c.cli_apellidos, 'cli_celular', c.cli_celular,
           'cli_direccion', c.cli_direccion, 'cli_correo', c.cli_correo, 'cli_fecha_registro', c.cli_fecha_registro)
$$;

create or replace function public.cedula_registrada(p_cedula text) returns boolean
language sql stable security definer set search_path = prod, public as $$
  select exists (select 1 from prod.cliente where cli_cedula = upper(trim(p_cedula)));
$$;
create or replace function public.celular_registrado(p_celular text) returns boolean
language sql stable security definer set search_path = prod, public as $$
  select exists (select 1 from prod.cliente where cli_celular = trim(p_celular) and cli_usuario is distinct from auth.uid());
$$;
create or replace function public.correo_registrado(p_correo text) returns boolean
language sql stable security definer set search_path = prod, public as $$
  select exists (select 1 from prod.cliente where cli_correo = lower(trim(p_correo)));
$$;

create or replace function public.mi_perfil() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select public.api_cliente_json(c) from prod.cliente c where c.cli_usuario = auth.uid();
$$;

create or replace function public.crear_cliente(p_cedula text, p_pais text, p_nombres text, p_apellidos text,
                                                p_celular text, p_direccion text) returns jsonb
language plpgsql security definer set search_path = prod, public as $$
declare
  v_correo  varchar;
  v_cedula  varchar := upper(trim(p_cedula));
  v_pais    varchar := coalesce(nullif(trim(p_pais), ''), 'Ecuador');
  v_tipo    char(1) := case when coalesce(nullif(trim(p_pais), ''), 'Ecuador') = 'Ecuador' then 'C' else 'P' end;
  v_cliente prod.cliente;
begin
  if auth.uid() is null then raise exception 'Inicia sesión para continuar.'; end if;
  select lower(email) into v_correo from auth.users where id = auth.uid();
  if exists (select 1 from prod.cliente where cli_usuario = auth.uid()) then
    return public.mi_perfil();
  end if;
  if v_tipo = 'C' and not public.cedula_valida(v_cedula) then raise exception 'La cédula no es válida.'; end if;
  if exists (select 1 from prod.cliente where cli_cedula = v_cedula) then raise exception 'Ya existe una cuenta con esta cédula.'; end if;
  if exists (select 1 from prod.cliente where cli_correo = v_correo) then raise exception 'Ya existe una cuenta con este correo.'; end if;
  if exists (select 1 from prod.cliente where cli_celular = trim(p_celular)) then raise exception 'Este celular ya está registrado en otra cuenta.'; end if;

  insert into prod.cliente (cli_cedula, emp_ruc, cli_usuario, cli_tipo_documento, cli_nombres, cli_apellidos,
                            cli_celular, cli_correo, cli_direccion, cli_pais)
  values (v_cedula, (select emp_ruc from prod.empresa limit 1), auth.uid(), v_tipo, trim(p_nombres), trim(p_apellidos),
          trim(p_celular), v_correo, nullif(trim(coalesce(p_direccion, '')), ''), v_pais)
  returning * into v_cliente;

  -- La cuenta del cliente también queda en COMELE.USUARIO_A (servidor Guayaquil)
  insert into lk_comele.usuario_a (ura_usuario, cli_cedula, ura_correo, ura_fecha_creacion, ura_ultimo_ingreso)
  values (auth.uid(), v_cedula, v_correo, now(), now());

  return public.api_cliente_json(v_cliente);
end $$;

create or replace function public.actualizar_cliente(p_nombres text, p_apellidos text, p_celular text, p_direccion text) returns jsonb
language plpgsql security definer set search_path = prod, public as $$
declare
  v_cliente prod.cliente;
begin
  if exists (select 1 from prod.cliente where cli_celular = trim(p_celular) and cli_usuario <> auth.uid()) then
    raise exception 'Este celular ya está registrado en otra cuenta.';
  end if;
  update prod.cliente set cli_nombres = trim(p_nombres), cli_apellidos = trim(p_apellidos), cli_celular = trim(p_celular),
                          cli_direccion = nullif(trim(coalesce(p_direccion, '')), '')
   where cli_usuario = auth.uid()
  returning * into v_cliente;
  if v_cliente.cli_cedula is null then raise exception 'Inicia sesión para continuar.'; end if;
  return public.api_cliente_json(v_cliente);
end $$;

/*==============================================================*/
/* Tarjetas guardadas (COMELE.METODO_PAGO en Guayaquil)         */
/*==============================================================*/
create or replace function public.mis_tarjetas() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('mtp_codigo', m.mtp_codigo, 'mtp_marca', m.mtp_marca, 'mtp_ultimos4', m.mtp_ultimos4,
           'mtp_titular', m.mtp_titular, 'mtp_mes_vence', m.mtp_mes_vence, 'mtp_anio_vence', m.mtp_anio_vence) order by m.mtp_codigo desc), '[]')
    from lk_comele.metodo_pago m where m.cli_cedula = public.mi_cedula();
$$;

create or replace function public.guardar_tarjeta(p_marca text, p_ultimos4 text, p_titular text, p_mes integer, p_anio integer) returns integer
language plpgsql security definer set search_path = prod, public as $$
declare
  v_cedula varchar := public.mi_cedula();
  v_codigo integer;
begin
  if v_cedula is null then raise exception 'Inicia sesión para continuar.'; end if;
  select mtp_codigo into v_codigo from lk_comele.metodo_pago
   where cli_cedula = v_cedula and mtp_marca = p_marca and mtp_ultimos4 = p_ultimos4 and mtp_mes_vence = p_mes and mtp_anio_vence = p_anio;
  if v_codigo is not null then return v_codigo; end if;

  -- El código lo pone Quito: la secuencia de Guayaquil no se puede usar por el link
  select coalesce(max(mtp_codigo), 0) + 1 into v_codigo from lk_comele.metodo_pago;
  insert into lk_comele.metodo_pago (mtp_codigo, cli_cedula, mtp_marca, mtp_ultimos4, mtp_titular, mtp_mes_vence, mtp_anio_vence)
  values (v_codigo, v_cedula, p_marca, p_ultimos4, trim(p_titular), p_mes, p_anio);
  return v_codigo;
end $$;

create or replace function public.borrar_tarjeta(p_id integer) returns boolean
language plpgsql security definer set search_path = prod, public as $$
begin
  delete from lk_comele.metodo_pago where mtp_codigo = p_id and cli_cedula = public.mi_cedula();
  return true;
end $$;

/*==============================================================*/
/* Carrito y favoritos (COMELE en Guayaquil)                    */
/*==============================================================*/
create or replace function public.mi_carrito() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(prd_codigo), 'car_talla', pca_talla, 'car_cantidad', pca_cantidad)
           order by pca_fecha), '[]')
    from lk_comele.prod_carrito where cli_cedula = public.mi_cedula();
$$;

-- Deja en el servidor Guayaquil exactamente las líneas que el cliente ve en pantalla
create or replace function public.guardar_carrito(p_lineas jsonb) returns boolean
language plpgsql security definer set search_path = prod, public as $$
declare
  v_cedula varchar := public.mi_cedula();
  r record;
begin
  if v_cedula is null then return false; end if;
  -- Solo productos y tallas que existen y se venden (así el disparador remoto no rechaza nada)
  create temporary table if not exists tmp_carrito (prd_codigo varchar, pca_talla varchar, pca_cantidad integer) on commit drop;
  delete from tmp_carrito;
  insert into tmp_carrito
  select t.prd_codigo, t.pta_talla, least(9999, greatest(1, max((x->>'cantidad')::int)))
    from jsonb_array_elements(coalesce(p_lineas, '[]')) x
    join prod.producto_talla t on t.prd_codigo = upper(x->>'id') and t.pta_talla = upper(coalesce(nullif(x->>'talla', ''), 'U'))
    join prod.producto p on p.prd_codigo = t.prd_codigo and p.prd_visible = 'S'
   group by t.prd_codigo, t.pta_talla;

  if not exists (select 1 from lk_comele.carrito where cli_cedula = v_cedula) then
    insert into lk_comele.carrito (cli_cedula, crr_fecha_c, crr_fecha_a) values (v_cedula, now(), now());
  else
    update lk_comele.carrito set crr_fecha_a = now() where cli_cedula = v_cedula;
  end if;

  delete from lk_comele.prod_carrito c
   where c.cli_cedula = v_cedula
     and not exists (select 1 from tmp_carrito t where t.prd_codigo = c.prd_codigo and t.pca_talla = c.pca_talla);

  for r in select t.* from tmp_carrito t loop
    update lk_comele.prod_carrito set pca_cantidad = r.pca_cantidad
     where cli_cedula = v_cedula and prd_codigo = r.prd_codigo and pca_talla = r.pca_talla and pca_cantidad <> r.pca_cantidad;
    if not exists (select 1 from lk_comele.prod_carrito where cli_cedula = v_cedula and prd_codigo = r.prd_codigo and pca_talla = r.pca_talla) then
      insert into lk_comele.prod_carrito (cli_cedula, prd_codigo, pca_talla, pca_cantidad, pca_fecha)
      values (v_cedula, r.prd_codigo, r.pca_talla, r.pca_cantidad, clock_timestamp());
    end if;
  end loop;
  return true;
end $$;

create or replace function public.vaciar_carrito() returns boolean
language plpgsql security definer set search_path = prod, public as $$
begin
  delete from lk_comele.prod_carrito where cli_cedula = public.mi_cedula();
  return true;
end $$;

create or replace function public.mis_favoritos() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(lower(prd_codigo) order by fav_fecha), '[]')
    from lk_comele.favorito where cli_cedula = public.mi_cedula();
$$;

create or replace function public.guardar_favoritos(p_ids jsonb) returns boolean
language plpgsql security definer set search_path = prod, public as $$
declare
  v_cedula varchar := public.mi_cedula();
  v_ids    varchar[];
  v_id     varchar;
begin
  if v_cedula is null then return false; end if;
  select coalesce(array_agg(p.prd_codigo), '{}') into v_ids
    from prod.producto p where p.prd_codigo in (select upper(x) from jsonb_array_elements_text(coalesce(p_ids, '[]')) x);
  delete from lk_comele.favorito where cli_cedula = v_cedula and not (prd_codigo = any (v_ids));
  foreach v_id in array v_ids loop
    if not exists (select 1 from lk_comele.favorito where cli_cedula = v_cedula and prd_codigo = v_id) then
      insert into lk_comele.favorito (cli_cedula, prd_codigo, fav_fecha) values (v_cedula, v_id, clock_timestamp());
    end if;
  end loop;
  return true;
end $$;

/*==============================================================*/
/* Pedidos                                                      */
/*==============================================================*/
-- Pedido completo con los nombres que usa la página
create or replace function public.api_pedido_json(p prod.pedido, con_cliente boolean) returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select jsonb_build_object(
    'ped_numero', p.ped_numero, 'ped_factura', p.ped_factura, 'ped_estado', public.api_estado(p.ped_estado),
    'ped_subtotal', p.ped_subtotal, 'ped_iva', p.ped_iva, 'ped_total', p.ped_total, 'ped_fecha', p.ped_fecha,
    'ped_codigo_retiro', p.ped_codigo_retiro, 'ped_hora_estimada', p.ped_hora_retiro,
    'tienda', (select jsonb_build_object('tie_nombre', s.suc_descripcion, 'tie_direccion', s.suc_direccion, 'tie_horario', s.suc_horario,
                      'tie_ciudad', initcap(lower(c.ciu_nombre)))
                 from prod.sucursal s join prod.ciudad c on c.ciu_codigo = s.ciu_codigo where s.suc_codigo = p.suc_codigo),
    'pago', (select coalesce(jsonb_agg(jsonb_build_object('pag_forma', public.api_forma(g.pag_forma), 'pag_marca', g.pag_marca,
                      'pag_ultimos4', g.pag_ultimos4, 'pag_monto', g.pag_monto, 'pag_fecha', g.pag_fecha,
                      'pag_estado', public.api_pago_estado(g.pag_estado))), '[]')
               from prod.pago g where g.ped_numero = p.ped_numero),
    'detalle_pedido', (select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(d.prd_codigo), 'dpe_talla', d.dpe_talla,
                      'dpe_cantidad', d.dpe_cantidad, 'dpe_precio', d.dpe_precio_uni)), '[]')
                         from prod.detalle_pedido d where d.ped_numero = p.ped_numero),
    'dato_factura', (select coalesce(jsonb_agg(jsonb_build_object('dfa_tipo', case f.dfa_tipo when 'CEDULA' then 'Cedula' when 'RUC' then 'RUC' else 'Pasaporte' end,
                      'dfa_identificacion', f.dfa_identificacion, 'dfa_nombre', f.dfa_nombre, 'dfa_direccion', f.dfa_direccion,
                      'dfa_correo', f.dfa_correo, 'dfa_telefono', f.dfa_telefono)), '[]')
                       from prod.dato_factura f where f.ped_numero = p.ped_numero),
    'cliente', case when con_cliente then (select public.api_cliente_json(c) from prod.cliente c where c.cli_cedula = p.cli_cedula) end)
$$;

create or replace function public.mis_pedidos() returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(public.api_pedido_json(p, false) order by p.ped_fecha desc), '[]')
    from prod.pedido p where p.cli_cedula = public.mi_cedula();
$$;

create or replace function public.un_pedido(p_numero integer) returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select public.api_pedido_json(p, true) from prod.pedido p
   where p.ped_numero = p_numero and (p.cli_cedula = public.mi_cedula() or public.es_admin());
$$;

create or replace function public.compro_producto(p_codigo text) returns text
language sql stable security definer set search_path = prod, public as $$
  select public.api_codigo_pedido(p.ped_numero, p.ped_fecha)
    from prod.pedido p join prod.detalle_pedido d on d.ped_numero = p.ped_numero
   where p.cli_cedula = public.mi_cedula() and d.prd_codigo = upper(p_codigo) and p.ped_estado <> 'CANCELADO'
   order by p.ped_numero desc limit 1;
$$;

-- La compra: llama al procedimiento PROD.SP_REGISTRAR_PEDIDO
create or replace function public.crear_pedido(p_items jsonb, p_clave uuid, p_tienda smallint, p_tarjeta integer)
returns table (ped_numero integer, ped_codigo text, ped_total numeric, ped_codigo_retiro char(6), ped_hora_estimada timestamptz, ped_factura integer)
language plpgsql security definer set search_path = prod, public as $$
declare
  v_cedula prod.pedido.cli_cedula%TYPE := public.mi_cedula();
  v_numero prod.pedido.ped_numero%TYPE;
begin
  if auth.uid() is null then raise exception 'Debes iniciar sesión para comprar.'; end if;
  if v_cedula is null then raise exception 'Completa tu perfil antes de comprar.'; end if;

  -- Si el mismo intento de pago llega dos veces se devuelve el pedido que ya se creó
  select p.ped_numero into v_numero from prod.pedido p where p.ped_clave_pago = p_clave and p.cli_cedula = v_cedula;
  if v_numero is null then
    if jsonb_array_length(coalesce(p_items, '[]')) > 60 then raise exception 'Demasiados productos en un solo pedido.'; end if;
    if (select count(*) from prod.pedido p where p.cli_cedula = v_cedula and p.ped_fecha > now() - interval '1 minute') >= 5 then
      raise exception 'Hiciste demasiados pedidos seguidos. Espera un minuto.';
    end if;
    call prod.sp_registrar_pedido(v_cedula, public.api_sucursal_codigo(p_tienda), p_items, p_clave, p_tarjeta, v_numero);
  end if;

  return query
  select p.ped_numero, public.api_codigo_pedido(p.ped_numero, p.ped_fecha), p.ped_total, p.ped_codigo_retiro, p.ped_hora_retiro, p.ped_factura
    from prod.pedido p where p.ped_numero = v_numero;
end $$;

create or replace function public.guardar_dato_factura(p_numero integer, p_tipo text, p_identificacion text, p_nombre text,
                                                       p_direccion text, p_correo text, p_telefono text) returns boolean
language plpgsql security definer set search_path = prod, public as $$
declare
  v_id  text := upper(trim(coalesce(p_identificacion, '')));
  v_tel text := nullif(trim(coalesce(p_telefono, '')), '');
begin
  if not exists (select 1 from prod.pedido where ped_numero = p_numero and cli_cedula = public.mi_cedula()) then
    raise exception 'No encontramos ese pedido en tu cuenta.';
  end if;
  if p_tipo not in ('Cedula', 'RUC', 'Pasaporte') then raise exception 'Tipo de documento no válido.'; end if;
  if p_tipo = 'Cedula' and v_id !~ '^[0-9]{10}$' then raise exception 'La cédula debe tener 10 números.'; end if;
  if p_tipo = 'RUC' and v_id !~ '^[0-9]{10}001$' then raise exception 'El RUC debe tener 13 números y terminar en 001.'; end if;
  if p_tipo = 'Pasaporte' and v_id !~ '^[A-Z0-9]{5,20}$' then raise exception 'El pasaporte debe tener de 5 a 20 letras y números.'; end if;
  if length(trim(coalesce(p_nombre, ''))) < 3 or length(p_nombre) > 120 then raise exception 'El nombre o razón social no es válido.'; end if;
  if length(trim(coalesce(p_direccion, ''))) < 8 or length(p_direccion) > 150 then raise exception 'Escribe la dirección completa.'; end if;
  if coalesce(p_correo, '') !~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$' then raise exception 'El correo no es válido.'; end if;

  insert into prod.dato_factura (ped_numero, dfa_tipo, dfa_identificacion, dfa_nombre, dfa_direccion, dfa_correo, dfa_telefono)
  values (p_numero, upper(p_tipo), v_id, trim(p_nombre), trim(p_direccion), lower(trim(p_correo)), v_tel)
  on conflict (ped_numero) do update set dfa_tipo = excluded.dfa_tipo, dfa_identificacion = excluded.dfa_identificacion,
     dfa_nombre = excluded.dfa_nombre, dfa_direccion = excluded.dfa_direccion, dfa_correo = excluded.dfa_correo, dfa_telefono = excluded.dfa_telefono;
  return true;
end $$;

/*==============================================================*/
/* Administrador                                                */
/*==============================================================*/
create or replace function public.pedidos_nuevos() returns integer
language plpgsql stable security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then return 0; end if;
  return (select count(*) from prod.pedido where ped_estado = 'RECIBIDO');
end $$;

create or replace function public.pedidos_admin()
returns table (ped_numero integer, ped_codigo text, ped_estado varchar, ped_total numeric, ped_fecha timestamptz,
               cliente text, cli_correo varchar, cli_celular varchar, cli_cedula varchar,
               tie_nombre varchar, tie_horario varchar, productos text,
               ped_codigo_retiro char(6), ped_hora_estimada timestamptz, pago text)
language plpgsql stable security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede ver todos los pedidos.'; end if;
  return query
  select p.ped_numero, public.api_codigo_pedido(p.ped_numero, p.ped_fecha), public.api_estado(p.ped_estado), p.ped_total, p.ped_fecha,
         (c.cli_nombres || ' ' || c.cli_apellidos)::text, c.cli_correo, c.cli_celular, c.cli_cedula,
         s.suc_descripcion, s.suc_horario,
         (select string_agg(d.dpe_cantidad || ' × ' || r.prd_nombre || case when d.dpe_talla = 'U' then '' else ' (talla ' || d.dpe_talla || ')' end, ', ')
            from prod.detalle_pedido d join prod.producto r on r.prd_codigo = d.prd_codigo where d.ped_numero = p.ped_numero),
         p.ped_codigo_retiro, p.ped_hora_retiro,
         (select case when g.pag_forma = 'EN TIENDA' then 'Efectivo en la tienda al retirar' else g.pag_marca || ' •••• ' || g.pag_ultimos4 end
                 || case g.pag_estado when 'N' then ' (anulado)' when 'P' then ' (pendiente)' else '' end
            from prod.pago g where g.ped_numero = p.ped_numero)
    from prod.pedido p join prod.cliente c on c.cli_cedula = p.cli_cedula join prod.sucursal s on s.suc_codigo = p.suc_codigo
   order by p.ped_fecha desc;
end $$;

create or replace function public.cambiar_estado_pedido(p_numero integer, p_estado varchar) returns void
language plpgsql security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede cambiar el estado.'; end if;
  call prod.sp_cambiar_estado(p_numero, upper(p_estado));
end $$;

create or replace function public.detalles_pedidos(p_numeros integer[]) returns jsonb
language sql stable security definer set search_path = prod, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('ped_numero', d.ped_numero, 'prd_codigo', lower(d.prd_codigo), 'dpe_talla', d.dpe_talla,
           'dpe_cantidad', d.dpe_cantidad, 'dpe_precio', d.dpe_precio_uni)), '[]')
    from prod.detalle_pedido d
   where d.ped_numero = any (p_numeros) and public.es_admin();
$$;

create or replace function public.admin_pagos() returns jsonb
language plpgsql stable security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede ver los pagos.'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('pag_codigo', g.pag_codigo, 'ped_numero', g.ped_numero,
           'pag_forma', public.api_forma(g.pag_forma), 'pag_marca', g.pag_marca, 'pag_ultimos4', g.pag_ultimos4, 'pag_monto', g.pag_monto,
           'pag_fecha', g.pag_fecha, 'pag_estado', public.api_pago_estado(g.pag_estado),
           'pedido', jsonb_build_object('ped_fecha', p.ped_fecha, 'cliente', jsonb_build_object('cli_nombres', c.cli_nombres, 'cli_apellidos', c.cli_apellidos)))
           order by g.pag_fecha desc)
      from prod.pago g join prod.pedido p on p.ped_numero = g.ped_numero join prod.cliente c on c.cli_cedula = p.cli_cedula), '[]');
end $$;

-- Stock por talla (suma de las 3 bodegas) y movimientos del KARDEX
create or replace function public.admin_stock() returns jsonb
language plpgsql stable security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede ver el stock.'; end if;
  return jsonb_build_object(
    'tallas', (select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(t.prd_codigo), 'pta_talla', t.pta_talla,
                 'pta_cantidad', prod.fn_existencia_total(t.prd_codigo, t.pta_talla),
                 'bodegas', (select jsonb_object_agg(s.suc_descripcion, b.prb_existencia) from prod.prod_bodga b
                               join prod.bodega o on o.bod_codigo = b.bod_codigo join prod.sucursal s on s.suc_codigo = o.suc_codigo
                              where b.prd_codigo = t.prd_codigo and b.pta_talla = t.pta_talla))), '[]')
                 from prod.producto_talla t),
    'movimientos', (select coalesce(jsonb_agg(jsonb_build_object('mst_codigo', k.krd_numero, 'prd_codigo', lower(k.prd_codigo), 'pta_talla', k.pta_talla,
                 'mst_motivo', case k.trn_codigo when 'VENTA' then 'Venta' when 'CANCELACION' then 'Cancelación' when 'INGRESO' then 'Alta' else 'Ajuste' end,
                 'mst_bodega', s.suc_descripcion,
                 'mst_cantidad', case when t.trn_tipo = 'S' then -k.krd_cantidad else k.krd_cantidad end,
                 'mst_stock_anterior', k.krd_saldo_anterior, 'mst_stock_nuevo', k.krd_saldo, 'ped_numero', k.ped_numero, 'mst_fecha', k.krd_fecha,
                 'pedido', case when k.ped_numero is null then null else jsonb_build_object('ped_fecha', p.ped_fecha) end) order by k.krd_numero desc), '[]')
                 from (select * from prod.kardex order by krd_numero desc limit 400) k
                 join prod.transaccion t on t.trn_codigo = k.trn_codigo
                 join prod.bodega o on o.bod_codigo = k.bod_codigo join prod.sucursal s on s.suc_codigo = o.suc_codigo
                 left join prod.pedido p on p.ped_numero = k.ped_numero));
end $$;

create or replace function public.admin_activar(p_codigo text, p_activo boolean) returns boolean
language plpgsql security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede cambiar productos.'; end if;
  update prod.producto set prd_visible = case when p_activo then 'S' else 'N' end where prd_codigo = upper(p_codigo);
  return true;
end $$;

create or replace function public.admin_borrar_producto(p_codigo text) returns boolean
language plpgsql security definer set search_path = prod, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede borrar productos.'; end if;
  if exists (select 1 from prod.detalle_pedido where prd_codigo = upper(p_codigo)) then
    raise exception 'Este producto ya tiene ventas registradas: no se puede borrar. Ocúltalo para que no se muestre en la tienda.';
  end if;
  delete from prod.producto where prd_codigo = upper(p_codigo);
  if not found then raise exception 'No se pudo borrar el producto.'; end if;
  return true;
end $$;

/* Crea o actualiza un producto con sus tallas, fotos y stock.
   El stock de cada talla es el TOTAL: la diferencia se ajusta en la bodega de la matriz
   (Quicentro, B001); si hay que restar más de lo que tiene, se resta de las otras bodegas. */
create or replace function public.admin_guardar_producto(p jsonb, p_nuevo boolean) returns boolean
language plpgsql security definer set search_path = prod, public as $$
declare
  v_codigo varchar := upper(p->>'codigo');
  v_cat    varchar := case p->>'categoria' when 'calzado' then 'C001' when 'tecnologia' then 'C002' else 'C003' end;
  v_gen    char(1) := case p->>'publico' when 'Hombre' then 'H' when 'Mujer' then 'M' else 'U' end;
  t        jsonb;
  v_talla  varchar;
  v_meta   integer;
  v_actual integer;
  v_resta  integer;
  b        record;
  i        integer := 0;
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede guardar productos.'; end if;
  if v_codigo !~ '^[A-Z0-9]{2,10}$' then raise exception 'El código debe tener de 2 a 10 letras minúsculas o números, sin espacios.'; end if;
  if p_nuevo and exists (select 1 from prod.producto where prd_codigo = v_codigo) then raise exception 'Ya existe un producto con ese código.'; end if;
  if exists (select 1 from prod.producto where prd_nombre = p->>'nombre' and prd_codigo <> v_codigo) then
    raise exception 'Ya existe un producto con ese nombre. Usa otro nombre.';
  end if;

  insert into prod.producto (prd_codigo, cat_codigo, prd_nombre, prd_descripcion, prd_genero, prd_precio_venta, prd_paga_iva,
                             prd_tiene_talla, prd_visible, prd_etiqueta, prd_caracteristicas, prd_ficha)
  values (v_codigo, v_cat, p->>'nombre', p->>'descripcion', v_gen, (p->>'precio')::numeric, 'S',
          case when (p->>'usaTalla')::boolean then 'S' else 'N' end, case when (p->>'activo')::boolean then 'S' else 'N' end,
          nullif(p->>'etiqueta', ''), nullif(p->>'caracteristicas', ''), nullif(p->>'ficha', ''))
  on conflict (prd_codigo) do update set cat_codigo = excluded.cat_codigo, prd_nombre = excluded.prd_nombre,
     prd_descripcion = excluded.prd_descripcion, prd_genero = excluded.prd_genero, prd_precio_venta = excluded.prd_precio_venta,
     prd_tiene_talla = excluded.prd_tiene_talla, prd_visible = excluded.prd_visible, prd_etiqueta = excluded.prd_etiqueta,
     prd_caracteristicas = excluded.prd_caracteristicas, prd_ficha = excluded.prd_ficha;

  -- Tallas que ya no están (sus existencias y kardex se borran en cascada)
  delete from prod.producto_talla where prd_codigo = v_codigo
     and pta_talla not in (select upper(x->>'talla') from jsonb_array_elements(p->'tallas') x);

  for t in select * from jsonb_array_elements(p->'tallas') loop
    v_talla := upper(t->>'talla');
    v_meta  := greatest(0, (t->>'stock')::integer);
    insert into prod.producto_talla values (v_codigo, v_talla) on conflict do nothing;
    insert into prod.prod_bodga select v_codigo, v_talla, bod_codigo, 0 from prod.bodega on conflict do nothing;
    v_actual := prod.fn_existencia_total(v_codigo, v_talla);
    if v_meta > v_actual then
      update prod.prod_bodga set prb_existencia = prb_existencia + (v_meta - v_actual)
       where prd_codigo = v_codigo and pta_talla = v_talla and bod_codigo = 'B001';
    elsif v_meta < v_actual then
      v_resta := v_actual - v_meta;
      for b in select bod_codigo, prb_existencia from prod.prod_bodga where prd_codigo = v_codigo and pta_talla = v_talla
                order by (bod_codigo = 'B001') desc, bod_codigo loop
        exit when v_resta = 0;
        update prod.prod_bodga set prb_existencia = prb_existencia - least(b.prb_existencia, v_resta)
         where prd_codigo = v_codigo and pta_talla = v_talla and bod_codigo = b.bod_codigo;
        v_resta := v_resta - least(b.prb_existencia, v_resta);
      end loop;
    end if;
  end loop;

  -- Fotos en el orden del formulario
  delete from prod.producto_imagen where prd_codigo = v_codigo;
  for t in select * from jsonb_array_elements(coalesce(p->'fotos', '[]')) loop
    i := i + 1;
    exit when i > 6;
    insert into prod.producto_imagen values (v_codigo, i, t->>'url', left(coalesce(t->>'descripcion', ''), 80));
  end loop;
  return true;
end $$;

/*==============================================================*/
/* Permisos: la página (anon = visitante, authenticated =        */
/* cliente con sesión) solo puede ejecutar estas funciones.      */
/*==============================================================*/
revoke execute on all functions in schema public from public, anon, authenticated;
grant execute on function public.catalogo(), public.sucursales(), public.calificaciones(), public.resenas_producto(text),
                          public.cedula_registrada(text), public.celular_registrado(text), public.correo_registrado(text),
                          public.es_admin(), public.mi_cedula()
   to anon, authenticated;
grant execute on function public.mis_resenas(), public.guardar_resena(text, integer, text), public.borrar_resena(text),
                          public.mi_perfil(), public.crear_cliente(text, text, text, text, text, text), public.actualizar_cliente(text, text, text, text),
                          public.mis_tarjetas(), public.guardar_tarjeta(text, text, text, integer, integer), public.borrar_tarjeta(integer),
                          public.mi_carrito(), public.guardar_carrito(jsonb), public.vaciar_carrito(), public.mis_favoritos(), public.guardar_favoritos(jsonb),
                          public.mis_pedidos(), public.un_pedido(integer), public.compro_producto(text),
                          public.crear_pedido(jsonb, uuid, smallint, integer), public.guardar_dato_factura(integer, text, text, text, text, text, text),
                          public.pedidos_nuevos(), public.pedidos_admin(), public.cambiar_estado_pedido(integer, varchar),
                          public.detalles_pedidos(integer[]), public.admin_pagos(), public.admin_stock(),
                          public.admin_activar(text, boolean), public.admin_borrar_producto(text), public.admin_guardar_producto(jsonb, boolean)
   to authenticated;
grant execute on function public.cedula_valida(text) to anon, authenticated;

/* Comprobación */
select routine_name from information_schema.routines where routine_schema = 'public' and routine_type = 'FUNCTION' order by 1;
