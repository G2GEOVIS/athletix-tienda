/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Roles del negocio                                             */
/*  1. Roles de la TIENDA (quienes entran a la página):          */
/*     CLIENTE (toda cuenta sin rol), ADMINISTRADOR,             */
/*     ENCARGADO_SUCURSAL, GESTOR_INVENTARIO y FINANCIERO.       */
/*     Se guardan en ROL y EMPLEADO (servidor Quito) y cada      */
/*     función del panel revisa el rol antes de mostrar o        */
/*     cambiar algo. Un empleado con sucursal solo trabaja con   */
/*     los datos de su tienda (su fragmento).                    */
/*  2. Roles de la BASE (como en clase, CREATE ROLE y GRANT) para*/
/*     quien entra con pgAdmin o SQL Developer: uno por cada rol  */
/*     de la tienda, con un usuario de ejemplo cada uno.          */
/* Se ejecuta después del archivo 16. Reemplaza la tabla         */
/* ADMINISTRADOR por EMPLEADO y las funciones del panel del 12 y */
/* del 16 por versiones que revisan el rol.                      */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO                                      */
/*==============================================================*/
set search_path = QUITO, public;

/*==============================================================*/
/* Table: ROL                                                   */
/*==============================================================*/
create table ROL (
   ROL_CODIGO           VARCHAR(20)          not null
      constraint CKC_ROL_CODIGO_ROL check (ROL_CODIGO = upper(ROL_CODIGO)),
   ROL_DESCRIPCION      VARCHAR(120)         not null,
   constraint PK_ROL primary key (ROL_CODIGO)
);

comment on table ROL is
'Roles del personal de la tienda. Quien tiene cuenta y no está en EMPLEADO es CLIENTE';
comment on column ROL.ROL_CODIGO is
'Código del rol';
comment on column ROL.ROL_DESCRIPCION is
'Qué puede hacer el rol';

/*==============================================================*/
/* Table: EMPLEADO                                              */
/*==============================================================*/
create table EMPLEADO (
   EML_USUARIO          UUID                 not null,
   ROL_CODIGO           VARCHAR(20)          not null,
   SUC_CODIGO           VARCHAR(8)           null,
   EML_NOMBRE           VARCHAR(121)         not null,
   EML_CORREO           VARCHAR(120)         not null,
   EML_ACTIVO           CHAR(1)              not null default 'S'
      constraint CKC_EML_ACTIVO_EMPLEADO check (EML_ACTIVO in ('S','N')),
   EML_FECHA_ALTA       TIMESTAMPTZ          not null default now(),
   constraint PK_EMPLEADO primary key (EML_USUARIO),
   constraint CKC_SUC_CODIGO_EMPLEADO check (
      (ROL_CODIGO = 'ENCARGADO_SUCURSAL' and SUC_CODIGO is not null) or
      (ROL_CODIGO in ('ADMINISTRADOR', 'FINANCIERO') and SUC_CODIGO is null) or
      (ROL_CODIGO = 'GESTOR_INVENTARIO'))
);

comment on table EMPLEADO is
'Personal de la tienda: la cuenta con la que entra a la página, su rol y, si trabaja en una sola tienda, su sucursal';
comment on column EMPLEADO.EML_USUARIO is
'Cuenta de la persona (la misma de CLIENTE.CLI_USUARIO)';
comment on column EMPLEADO.ROL_CODIGO is
'Rol que tiene en la tienda';
comment on column EMPLEADO.SUC_CODIGO is
'Sucursal donde trabaja (obligatoria para ENCARGADO_SUCURSAL; vacía = todas las tiendas)';
comment on column EMPLEADO.EML_NOMBRE is
'Nombre completo';
comment on column EMPLEADO.EML_CORREO is
'Correo de la cuenta';
comment on column EMPLEADO.EML_ACTIVO is
'S = puede entrar al panel, N = dado de baja';
comment on column EMPLEADO.EML_FECHA_ALTA is
'Fecha en que se le dio el rol';

create index ROL_EMPLEADO_FK on EMPLEADO (ROL_CODIGO ASC);
create index SUCURSAL_EMPLEADO_FK on EMPLEADO (SUC_CODIGO ASC);

alter table EMPLEADO
   add constraint FK_EMPLEADO_ROL foreign key (ROL_CODIGO)
      references ROL (ROL_CODIGO);

alter table EMPLEADO
   add constraint FK_EMPLEADO_SUCURSAL foreign key (SUC_CODIGO)
      references SUCURSAL (SUC_CODIGO);

revoke all on QUITO.ROL, QUITO.EMPLEADO from public, anon, authenticated;

/*==============================================================*/
/* Datos: roles y paso de los administradores a EMPLEADO         */
/*==============================================================*/
insert into QUITO.ROL values ('ADMINISTRADOR', 'Todo el panel: pedidos, productos, stock, pagos, reportes y equipo');
insert into QUITO.ROL values ('ENCARGADO_SUCURSAL', 'Atiende los pedidos de su tienda y ve su stock y sus reportes');
insert into QUITO.ROL values ('GESTOR_INVENTARIO', 'Crea y edita productos y ajusta el stock (de su bodega o de todas)');
insert into QUITO.ROL values ('FINANCIERO', 'Ve pedidos, pagos y reportes de ventas, sin cambiar nada');

insert into QUITO.EMPLEADO (EML_USUARIO, ROL_CODIGO, SUC_CODIGO, EML_NOMBRE, EML_CORREO, EML_FECHA_ALTA)
select a.ADM_USUARIO, 'ADMINISTRADOR', null, coalesce(c.CLI_NOMBRES || ' ' || c.CLI_APELLIDOS, a.ADM_NOMBRE),
       coalesce(c.CLI_CORREO, ''), a.ADM_FECHA_ALTA
  from QUITO.ADMINISTRADOR a left join QUITO.CLIENTE c on c.CLI_USUARIO = a.ADM_USUARIO;

drop table QUITO.ADMINISTRADOR;

/*==============================================================*/
/* Funciones del rol                                            */
/*==============================================================*/
-- Fila de EMPLEADO de quien está conectado (vacía si es cliente)
create or replace function QUITO.FN_EMPLEADO() returns QUITO.EMPLEADO
language sql stable security definer set search_path = QUITO, public as $$
  select * from QUITO.EMPLEADO where EML_USUARIO = auth.uid() and EML_ACTIVO = 'S';
$$;

-- ¿Quien está conectado trabaja con los datos de esta sucursal? (sin sucursal = todas)
create or replace function QUITO.FN_EN_ALCANCE(v_suc_codigo varchar) returns boolean
language sql stable security definer set search_path = QUITO, public as $$
  select exists (select 1 from QUITO.EMPLEADO where EML_USUARIO = auth.uid() and EML_ACTIVO = 'S'
                    and (SUC_CODIGO is null or SUC_CODIGO = v_suc_codigo));
$$;

-- ¿Tiene alguno de estos roles?
create or replace function public.tiene_rol(variadic p_roles text[]) returns boolean
language sql stable security definer set search_path = quito, public as $$
  select exists (select 1 from quito.empleado where eml_usuario = auth.uid() and eml_activo = 'S' and rol_codigo = any (p_roles));
$$;

-- Rol de quien está conectado (para que la página arme el menú)
create or replace function public.mi_rol() returns jsonb
language sql stable security definer set search_path = quito, public as $$
  select jsonb_build_object('rol', e.rol_codigo, 'descripcion', r.rol_descripcion,
           'tienda', case when e.suc_codigo is null then null else public.api_sucursal_numero(e.suc_codigo) end,
           'tienda_nombre', s.suc_descripcion)
    from quito.empleado e join quito.rol r on r.rol_codigo = e.rol_codigo
    left join quito.sucursal s on s.suc_codigo = e.suc_codigo
   where e.eml_usuario = auth.uid() and e.eml_activo = 'S';
$$;

-- Sigue devolviendo boolean: la usan las políticas de las fotos y el job que mantiene activa la base
create or replace function public.es_admin() returns boolean
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if auth.uid() is null then return false; end if;
  return public.tiene_rol('ADMINISTRADOR');
end $$;

-- Quién puede crear y editar productos (y subir sus fotos)
create or replace function public.puede_editar_productos() returns boolean
language sql stable security definer set search_path = quito, public as $$
  select public.tiene_rol('ADMINISTRADOR', 'GESTOR_INVENTARIO');
$$;

/*==============================================================*/
/* Funciones del panel con el control de rol                     */
/*==============================================================*/
create or replace function public.catalogo() returns jsonb
language plpgsql stable security definer set search_path = quito, public as $$
declare
  v_admin boolean := public.puede_editar_productos();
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
                                 'pta_cantidad', quito.fn_existencia_total(t.prd_codigo, t.pta_talla))), '[]')
                           from quito.producto_talla t where t.prd_codigo = p.prd_codigo),
      'producto_imagen', (select coalesce(jsonb_agg(jsonb_build_object('pim_orden', i.pim_orden, 'pim_url', i.pim_url,
                                 'pim_descripcion', i.pim_descripcion) order by i.pim_orden), '[]')
                            from quito.producto_imagen i where i.prd_codigo = p.prd_codigo)) order by p.prd_codigo)
      from quito.producto p
     where p.prd_visible = 'S' or v_admin), '[]');
end $$;

create or replace function public.un_pedido(p_numero integer) returns jsonb
language sql stable security definer set search_path = quito, public as $$
  select public.api_pedido_json(p, true) from quito.v_pedido p
   where p.ped_numero = p_numero and (p.cli_cedula = public.mi_cedula() or quito.fn_en_alcance(p.suc_codigo));
$$;

create or replace function public.pedidos_nuevos() returns integer
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if not public.tiene_rol('ADMINISTRADOR', 'ENCARGADO_SUCURSAL') then return 0; end if;
  return (select count(*) from quito.v_pedido where ped_estado = 'RECIBIDO' and quito.fn_en_alcance(suc_codigo));
end $$;

create or replace function public.pedidos_admin()
returns table (ped_numero integer, ped_codigo text, ped_estado varchar, ped_total numeric, ped_fecha timestamptz,
               cliente text, cli_correo varchar, cli_celular varchar, cli_cedula varchar,
               tie_nombre varchar, tie_horario varchar, productos text,
               ped_codigo_retiro char(6), ped_hora_estimada timestamptz, pago text)
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if not public.tiene_rol('ADMINISTRADOR', 'ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO', 'FINANCIERO') then
    raise exception 'Tu rol no puede ver los pedidos.';
  end if;
  return query
  select p.ped_numero, public.api_codigo_pedido(p.ped_numero, p.ped_fecha), public.api_estado(p.ped_estado), p.ped_total, p.ped_fecha,
         (c.cli_nombres || ' ' || c.cli_apellidos)::text, c.cli_correo, c.cli_celular, c.cli_cedula,
         s.suc_descripcion, s.suc_horario,
         (select string_agg(d.dpe_cantidad || ' × ' || r.prd_nombre || case when d.dpe_talla = 'U' then '' else ' (talla ' || d.dpe_talla || ')' end, ', ')
            from quito.v_detalle_pedido d join quito.producto r on r.prd_codigo = d.prd_codigo where d.ped_numero = p.ped_numero),
         p.ped_codigo_retiro, p.ped_hora_retiro,
         (select case when g.pag_forma = 'EN TIENDA' then 'Efectivo en la tienda al retirar' else g.pag_marca || ' •••• ' || g.pag_ultimos4 end
                 || case g.pag_estado when 'N' then ' (anulado)' when 'P' then ' (pendiente)' else '' end
            from quito.v_pago g where g.ped_numero = p.ped_numero)
    from quito.v_pedido p join quito.cliente c on c.cli_cedula = p.cli_cedula join quito.sucursal s on s.suc_codigo = p.suc_codigo
   where quito.fn_en_alcance(p.suc_codigo)
   order by p.ped_fecha desc;
end $$;

create or replace function public.cambiar_estado_pedido(p_numero integer, p_estado varchar) returns void
language plpgsql security definer set search_path = quito, public as $$
begin
  if not public.tiene_rol('ADMINISTRADOR', 'ENCARGADO_SUCURSAL') then raise exception 'Tu rol no puede cambiar el estado de los pedidos.'; end if;
  if not exists (select 1 from quito.v_pedido where ped_numero = p_numero and quito.fn_en_alcance(suc_codigo)) then
    raise exception 'Este pedido es de otra tienda: solo puedes atender los pedidos de tu tienda.';
  end if;
  call quito.sp_cambiar_estado(p_numero, upper(p_estado));
end $$;

create or replace function public.detalles_pedidos(p_numeros integer[]) returns jsonb
language sql stable security definer set search_path = quito, public as $$
  select coalesce(jsonb_agg(jsonb_build_object('ped_numero', d.ped_numero, 'prd_codigo', lower(d.prd_codigo), 'dpe_talla', d.dpe_talla,
           'dpe_cantidad', d.dpe_cantidad, 'dpe_precio', d.dpe_precio_uni)), '[]')
    from quito.v_detalle_pedido d join quito.v_pedido p on p.ped_numero = d.ped_numero
   where d.ped_numero = any (p_numeros) and quito.fn_en_alcance(p.suc_codigo);
$$;

create or replace function public.admin_pagos() returns jsonb
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if not public.tiene_rol('ADMINISTRADOR', 'FINANCIERO') then raise exception 'Tu rol no puede ver los pagos.'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('pag_codigo', g.pag_codigo, 'ped_numero', g.ped_numero,
           'pag_forma', public.api_forma(g.pag_forma), 'pag_marca', g.pag_marca, 'pag_ultimos4', g.pag_ultimos4, 'pag_monto', g.pag_monto,
           'pag_fecha', g.pag_fecha, 'pag_estado', public.api_pago_estado(g.pag_estado),
           'pedido', jsonb_build_object('ped_fecha', p.ped_fecha, 'cliente', jsonb_build_object('cli_nombres', c.cli_nombres, 'cli_apellidos', c.cli_apellidos)))
           order by g.pag_fecha desc)
      from quito.v_pago g join quito.v_pedido p on p.ped_numero = g.ped_numero join quito.cliente c on c.cli_cedula = p.cli_cedula
     where quito.fn_en_alcance(p.suc_codigo)), '[]');
end $$;

create or replace function public.admin_stock() returns jsonb
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if not public.tiene_rol('ADMINISTRADOR', 'ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO', 'FINANCIERO') then
    raise exception 'Tu rol no puede ver el stock.';
  end if;
  return jsonb_build_object(
    'tallas', (select coalesce(jsonb_agg(jsonb_build_object('prd_codigo', lower(t.prd_codigo), 'pta_talla', t.pta_talla,
                 'pta_cantidad', (select coalesce(sum(e.prb_existencia), 0) from quito.v_existencia e
                                   where e.prd_codigo = t.prd_codigo and e.pta_talla = t.pta_talla
                                     and quito.fn_en_alcance('SUC' || substr(e.bod_codigo, 2))),
                 'bodegas', (select jsonb_object_agg(s.suc_descripcion, e.prb_existencia) from quito.v_existencia e
                               join quito.sucursal s on s.suc_codigo = 'SUC' || substr(e.bod_codigo, 2)
                              where e.prd_codigo = t.prd_codigo and e.pta_talla = t.pta_talla
                                and quito.fn_en_alcance(s.suc_codigo)))), '[]')
                 from quito.producto_talla t),
    'movimientos', (select coalesce(jsonb_agg(jsonb_build_object('mst_codigo', k.krd_numero, 'prd_codigo', lower(k.prd_codigo), 'pta_talla', k.pta_talla,
                 'mst_motivo', case k.trn_codigo when 'VENTA' then 'Venta' when 'CANCELACION' then 'Cancelación' when 'INGRESO' then 'Alta' else 'Ajuste' end,
                 'mst_bodega', s.suc_descripcion,
                 'mst_cantidad', case when t.trn_tipo = 'S' then -k.krd_cantidad else k.krd_cantidad end,
                 'mst_stock_anterior', k.krd_saldo_anterior, 'mst_stock_nuevo', k.krd_saldo, 'ped_numero', k.ped_numero, 'mst_fecha', k.krd_fecha,
                 'pedido', case when k.ped_numero is null then null else jsonb_build_object('ped_fecha', p.ped_fecha) end) order by k.krd_fecha desc, k.krd_numero desc), '[]')
                 from (select * from quito.v_kardex where quito.fn_en_alcance('SUC' || substr(bod_codigo, 2))
                        order by krd_fecha desc, krd_numero desc limit 400) k
                 join quito.transaccion t on t.trn_codigo = k.trn_codigo
                 join quito.sucursal s on s.suc_codigo = 'SUC' || substr(k.bod_codigo, 2)
                 left join quito.v_pedido p on p.ped_numero = k.ped_numero));
end $$;

create or replace function public.admin_activar(p_codigo text, p_activo boolean) returns boolean
language plpgsql security definer set search_path = quito, public as $$
begin
  if not public.puede_editar_productos() then raise exception 'Tu rol no puede cambiar productos.'; end if;
  update quito.producto set prd_visible = case when p_activo then 'S' else 'N' end where prd_codigo = upper(p_codigo);
  return true;
end $$;

create or replace function public.admin_borrar_producto(p_codigo text) returns boolean
language plpgsql security definer set search_path = quito, public as $$
begin
  if not public.puede_editar_productos() then raise exception 'Tu rol no puede cambiar productos.'; end if;
  if exists (select 1 from quito.v_detalle_pedido where prd_codigo = upper(p_codigo)) then
    raise exception 'Este producto ya tiene ventas registradas: no se puede borrar. Ocúltalo para que no se muestre en la tienda.';
  end if;
  -- Primero su stock y kardex en el servidor Guayaquil (borrado distribuido), después el producto en Quito
  delete from lk_guayaquil.kardex where prd_codigo = upper(p_codigo);
  delete from lk_guayaquil.prod_bodga where prd_codigo = upper(p_codigo);
  delete from quito.producto where prd_codigo = upper(p_codigo);
  if not found then raise exception 'No se pudo borrar el producto.'; end if;
  return true;
end $$;

create or replace function public.admin_guardar_producto(p jsonb, p_nuevo boolean) returns boolean
language plpgsql security definer set search_path = quito, public as $$
declare
  v_codigo varchar := upper(p->>'codigo');
  v_cat    varchar := case p->>'categoria' when 'calzado' then 'C001' when 'tecnologia' then 'C002' else 'C003' end;
  v_gen    char(1) := case p->>'publico' when 'Hombre' then 'H' when 'Mujer' then 'M' else 'U' end;
  t        jsonb;
  v_talla  varchar;
  v_meta   integer;
  v_actual integer;
  v_resta  integer;
  v_nueva  boolean;
  b        record;
  i        integer := 0;
  v_suc    varchar := (quito.fn_empleado()).suc_codigo;
  v_bod    varchar := coalesce('B' || substr((quito.fn_empleado()).suc_codigo, 4), 'B001');
begin
  if not public.puede_editar_productos() then raise exception 'Tu rol no puede cambiar productos.'; end if;
  if v_codigo !~ '^[A-Z0-9]{2,10}$' then raise exception 'El código debe tener de 2 a 10 letras minúsculas o números, sin espacios.'; end if;
  if p_nuevo and exists (select 1 from quito.producto where prd_codigo = v_codigo) then raise exception 'Ya existe un producto con ese código.'; end if;
  if exists (select 1 from quito.producto where prd_nombre = p->>'nombre' and prd_codigo <> v_codigo) then
    raise exception 'Ya existe un producto con ese nombre. Usa otro nombre.';
  end if;

  insert into quito.producto (prd_codigo, cat_codigo, prd_nombre, prd_descripcion, prd_genero, prd_precio_venta, prd_paga_iva,
                              prd_tiene_talla, prd_visible, prd_etiqueta, prd_caracteristicas, prd_ficha)
  values (v_codigo, v_cat, p->>'nombre', p->>'descripcion', v_gen, (p->>'precio')::numeric, 'S',
          case when (p->>'usaTalla')::boolean then 'S' else 'N' end, case when (p->>'activo')::boolean then 'S' else 'N' end,
          nullif(p->>'etiqueta', ''), nullif(p->>'caracteristicas', ''), nullif(p->>'ficha', ''))
  on conflict (prd_codigo) do update set cat_codigo = excluded.cat_codigo, prd_nombre = excluded.prd_nombre,
     prd_descripcion = excluded.prd_descripcion, prd_genero = excluded.prd_genero, prd_precio_venta = excluded.prd_precio_venta,
     prd_tiene_talla = excluded.prd_tiene_talla, prd_visible = excluded.prd_visible, prd_etiqueta = excluded.prd_etiqueta,
     prd_caracteristicas = excluded.prd_caracteristicas, prd_ficha = excluded.prd_ficha;

  -- Tallas que ya no están: se borran en Guayaquil (link) y en Quito (sus existencias y kardex en cascada)
  delete from lk_guayaquil.kardex where prd_codigo = v_codigo
     and pta_talla not in (select upper(x->>'talla') from jsonb_array_elements(p->'tallas') x);
  delete from lk_guayaquil.prod_bodga where prd_codigo = v_codigo
     and pta_talla not in (select upper(x->>'talla') from jsonb_array_elements(p->'tallas') x);
  delete from quito.producto_talla where prd_codigo = v_codigo
     and pta_talla not in (select upper(x->>'talla') from jsonb_array_elements(p->'tallas') x);

  for t in select * from jsonb_array_elements(p->'tallas') loop
    v_talla := upper(t->>'talla');
    v_meta  := greatest(0, (t->>'stock')::integer);
    insert into quito.producto_talla values (v_codigo, v_talla) on conflict do nothing;
    v_nueva := found;
    v_actual := quito.fn_existencia_total(v_codigo, v_talla);
    if v_meta > v_actual then
      call quito.sp_movimiento_stock(case when v_bod = 'B003' then 'lk_guayaquil' else 'quito' end, v_bod, v_codigo, v_talla,
           case when v_nueva then 'INGRESO' else 'AJUSTE ENTRADA' end, v_meta - v_actual, null, p->>'nombre');
    elsif v_meta < v_actual then
      v_resta := v_actual - v_meta;
      for b in select bod_codigo, prb_existencia from quito.v_existencia
                where prd_codigo = v_codigo and pta_talla = v_talla and prb_existencia > 0
                  and (v_suc is null or bod_codigo = v_bod)
                order by (bod_codigo = v_bod) desc, bod_codigo loop
        exit when v_resta = 0;
        call quito.sp_movimiento_stock(case when b.bod_codigo = 'B003' then 'lk_guayaquil' else 'quito' end, b.bod_codigo,
             v_codigo, v_talla, 'AJUSTE SALIDA', -least(b.prb_existencia, v_resta), null, p->>'nombre');
        v_resta := v_resta - least(b.prb_existencia, v_resta);
      end loop;
      if v_resta > 0 then
        raise exception 'Solo puedes bajar el stock de la bodega de tu tienda: a la talla % le faltan % unidades para llegar a lo que pediste.', v_talla, v_resta;
      end if;
    end if;
  end loop;

  -- Fotos en el orden del formulario
  delete from quito.producto_imagen where prd_codigo = v_codigo;
  for t in select * from jsonb_array_elements(coalesce(p->'fotos', '[]')) loop
    i := i + 1;
    exit when i > 6;
    insert into quito.producto_imagen values (v_codigo, i, t->>'url', left(coalesce(t->>'descripcion', ''), 80));
  end loop;
  return true;
end $$;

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


/*--------------------------------------------------------------*/
/* ADMIN_AGREGAR_STOCK: entra mercadería a la bodega de una     */
/* tienda desde el dashboard (AJUSTE ENTRADA en el kardex del    */
/* servidor de esa bodega; B003 se guarda en Guayaquil por el    */
/* link). Solo administrador y gestor de inventario; un gestor  */
/* con tienda asignada solo carga stock en su bodega.           */
/*--------------------------------------------------------------*/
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

/*==============================================================*/
/* Equipo: el administrador da y quita roles                    */
/*==============================================================*/
create or replace function public.admin_equipo() returns jsonb
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede ver el equipo.'; end if;
  return jsonb_build_object(
    'roles', (select jsonb_agg(jsonb_build_object('codigo', rol_codigo, 'descripcion', rol_descripcion) order by rol_codigo) from quito.rol),
    'equipo', (select coalesce(jsonb_agg(jsonb_build_object('usuario', e.eml_usuario, 'nombre', e.eml_nombre, 'correo', e.eml_correo,
                 'rol', e.rol_codigo, 'tienda', case when e.suc_codigo is null then null else public.api_sucursal_numero(e.suc_codigo) end,
                 'tienda_nombre', s.suc_descripcion, 'alta', e.eml_fecha_alta, 'soy_yo', e.eml_usuario = auth.uid())
                 order by e.rol_codigo, e.eml_nombre), '[]')
                 from quito.empleado e left join quito.sucursal s on s.suc_codigo = e.suc_codigo
                where e.eml_activo = 'S'));
end $$;

create or replace function public.admin_asignar_rol(p_correo text, p_rol text, p_tienda smallint default null) returns boolean
language plpgsql security definer set search_path = quito, public as $$
declare
  v_cli  quito.cliente;
  v_rol  varchar := upper(trim(p_rol));
  v_suc  varchar := case when p_tienda is null then null else public.api_sucursal_codigo(p_tienda) end;
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede dar roles.'; end if;
  select * into v_cli from quito.cliente where cli_correo = lower(trim(p_correo));
  if v_cli.cli_cedula is null then
    raise exception 'No hay ninguna cuenta con ese correo. La persona primero debe registrarse en la tienda.';
  end if;
  if v_cli.cli_usuario = auth.uid() then raise exception 'No puedes cambiar tu propio rol.'; end if;
  if not exists (select 1 from quito.rol where rol_codigo = v_rol) then raise exception 'Elige un rol válido.'; end if;
  if v_rol = 'ENCARGADO_SUCURSAL' and v_suc is null then raise exception 'Elige la tienda del encargado.'; end if;
  if v_rol in ('ADMINISTRADOR', 'FINANCIERO') then v_suc := null; end if;
  if v_suc is not null and not exists (select 1 from quito.sucursal where suc_codigo = v_suc) then raise exception 'Elige una tienda válida.'; end if;

  insert into quito.empleado (eml_usuario, rol_codigo, suc_codigo, eml_nombre, eml_correo, eml_activo, eml_fecha_alta)
  values (v_cli.cli_usuario, v_rol, v_suc, v_cli.cli_nombres || ' ' || v_cli.cli_apellidos, v_cli.cli_correo, 'S', now())
  on conflict (eml_usuario) do update set rol_codigo = excluded.rol_codigo, suc_codigo = excluded.suc_codigo,
     eml_nombre = excluded.eml_nombre, eml_correo = excluded.eml_correo, eml_activo = 'S', eml_fecha_alta = now();
  return true;
end $$;

create or replace function public.admin_quitar_rol(p_usuario uuid) returns boolean
language plpgsql security definer set search_path = quito, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede quitar roles.'; end if;
  if p_usuario = auth.uid() then raise exception 'No puedes quitarte tu propio rol.'; end if;
  delete from quito.empleado where eml_usuario = p_usuario;
  return true;
end $$;

/*--------------------------------------------------------------*/
/* Clientes registrados: los usa la pestaña Clientes y la de    */
/* Equipo (para elegir a quién darle un rol)                     */
/*--------------------------------------------------------------*/
create or replace function public.admin_clientes() returns jsonb
language plpgsql stable security definer set search_path = quito, public as $$
begin
  if not public.es_admin() then raise exception 'Solo un administrador puede ver la lista de clientes.'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('cedula', c.cli_cedula, 'nombre', c.cli_nombres || ' ' || c.cli_apellidos,
           'correo', c.cli_correo, 'celular', c.cli_celular, 'direccion', c.cli_direccion, 'pais', c.cli_pais,
           'documento', case c.cli_tipo_documento when 'C' then 'Cédula' else 'Pasaporte' end, 'registro', c.cli_fecha_registro,
           'pedidos', coalesce(x.pedidos, 0), 'comprado', coalesce(x.total, 0),
           'rol', e.rol_codigo, 'soy_yo', c.cli_usuario = auth.uid()) order by c.cli_nombres, c.cli_apellidos)
      from quito.cliente c
      left join quito.empleado e on e.eml_usuario = c.cli_usuario and e.eml_activo = 'S'
      -- pedidos de los dos fragmentos (vista global): cuántos y cuánto compró, sin los cancelados
      left join (select cli_cedula, count(*) pedidos, sum(ped_total) total from quito.v_pedido
                  where ped_estado <> 'CANCELADO' group by cli_cedula) x on x.cli_cedula = c.cli_cedula), '[]');
end $$;

/*==============================================================*/
/* Fotos de productos: también las sube el gestor de inventario */
/*==============================================================*/
drop policy if exists "fotos productos subir" on storage.objects;
drop policy if exists "fotos productos cambiar" on storage.objects;
drop policy if exists "fotos productos borrar" on storage.objects;
create policy "fotos productos subir" on storage.objects for insert to authenticated
  with check (bucket_id = 'productos' and public.puede_editar_productos());
create policy "fotos productos cambiar" on storage.objects for update to authenticated
  using (bucket_id = 'productos' and public.puede_editar_productos());
create policy "fotos productos borrar" on storage.objects for delete to authenticated
  using (bucket_id = 'productos' and public.puede_editar_productos());

/*==============================================================*/
/* Permisos de la página                                        */
/*==============================================================*/
revoke execute on function QUITO.FN_EMPLEADO(), QUITO.FN_EN_ALCANCE(varchar) from public, anon, authenticated;
revoke execute on function public.tiene_rol(text[]), public.puede_editar_productos(), public.mi_rol(),
                           public.admin_equipo(), public.admin_asignar_rol(text, text, smallint), public.admin_quitar_rol(uuid),
                           public.admin_clientes(), public.admin_agregar_stock(text, text, smallint, integer)
  from public, anon;
grant execute on function public.tiene_rol(text[]), public.puede_editar_productos(), public.mi_rol(),
                          public.admin_equipo(), public.admin_asignar_rol(text, text, smallint), public.admin_quitar_rol(uuid),
                          public.admin_clientes(), public.admin_agregar_stock(text, text, smallint, integer)
  to authenticated;

/*==============================================================*/
/* Roles de la BASE para pgAdmin y SQL Developer (servidor Quito)*/
/*==============================================================*/
--ROL_GESTOR_INVENTARIO: catálogo y stock de las bodegas de Quito
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_GESTOR_INVENTARIO')) then create role ROL_GESTOR_INVENTARIO; end if; end $$;
grant usage on schema QUITO to ROL_GESTOR_INVENTARIO;
grant select on QUITO.CATEGORIA, QUITO.SUCURSAL, QUITO.BODEGA, QUITO.TRANSACCION, QUITO.EXISTENCIA_GUAYAQUIL to ROL_GESTOR_INVENTARIO;
grant select, insert, update on QUITO.PRODUCTO, QUITO.PRODUCTO_TALLA, QUITO.PRODUCTO_IMAGEN, QUITO.PROD_BODGA to ROL_GESTOR_INVENTARIO;
grant select, insert on QUITO.KARDEX to ROL_GESTOR_INVENTARIO;
grant usage on sequence QUITO.SEQ_KARDEX to ROL_GESTOR_INVENTARIO;

--ROL_FINANCIERO: solo lectura de ventas, pagos y facturas
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_FINANCIERO')) then create role ROL_FINANCIERO; end if; end $$;
grant usage on schema QUITO to ROL_FINANCIERO;
grant select on QUITO.PEDIDO, QUITO.DETALLE_PEDIDO, QUITO.PAGO, QUITO.DATO_FACTURA, QUITO.CLIENTE, QUITO.SUCURSAL,
                QUITO.V_PEDIDO, QUITO.V_DETALLE_PEDIDO, QUITO.V_PAGO, QUITO.V_DATO_FACTURA to ROL_FINANCIERO;

--Usuarios de ejemplo (la clave la escribe el estudiante)
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_INVENTARIO')) then create role U_INVENTARIO login; end if; end $$;
alter role U_INVENTARIO with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_GESTOR_INVENTARIO to U_INVENTARIO;
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_FINANCIERO')) then create role U_FINANCIERO login; end if; end $$;
alter role U_FINANCIERO with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_FINANCIERO to U_FINANCIERO;

--ROL_ENCARGADO_SUCURSAL: atiende los pedidos del fragmento de este servidor (Quicentro y El Recreo)
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_ENCARGADO_SUCURSAL')) then create role ROL_ENCARGADO_SUCURSAL; end if; end $$;
grant usage on schema QUITO to ROL_ENCARGADO_SUCURSAL;
grant select on QUITO.PEDIDO, QUITO.DETALLE_PEDIDO, QUITO.PAGO, QUITO.DATO_FACTURA, QUITO.CLIENTE, QUITO.SUCURSAL,
                QUITO.BODEGA, QUITO.PROD_BODGA, QUITO.KARDEX, QUITO.PRODUCTO, QUITO.PRODUCTO_TALLA to ROL_ENCARGADO_SUCURSAL;
grant update (PED_ESTADO) on QUITO.PEDIDO to ROL_ENCARGADO_SUCURSAL;
grant update (PAG_ESTADO, PAG_FECHA) on QUITO.PAGO to ROL_ENCARGADO_SUCURSAL;
grant execute on procedure QUITO.SP_CAMBIAR_ESTADO(integer, varchar) to ROL_ENCARGADO_SUCURSAL;

--ROL_ADMINISTRADOR: todo sobre el esquema QUITO (como el dueño de la tienda)
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_ADMINISTRADOR')) then create role ROL_ADMINISTRADOR; end if; end $$;
grant usage on schema QUITO to ROL_ADMINISTRADOR;
grant select, insert, update, delete on all tables in schema QUITO to ROL_ADMINISTRADOR;
grant usage on all sequences in schema QUITO to ROL_ADMINISTRADOR;
grant execute on all procedures in schema QUITO to ROL_ADMINISTRADOR;

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_ENCARGADO')) then create role U_ENCARGADO login; end if; end $$;
alter role U_ENCARGADO with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_ENCARGADO_SUCURSAL to U_ENCARGADO;
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_ADMINISTRADOR')) then create role U_ADMINISTRADOR login; end if; end $$;
alter role U_ADMINISTRADOR with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_ADMINISTRADOR to U_ADMINISTRADOR;

/* Comprobación */
select e.eml_nombre, e.rol_codigo, e.suc_codigo from QUITO.EMPLEADO e;
select r.rolname as rol, m.rolname as usuario from pg_auth_members a join pg_roles r on r.oid = a.roleid join pg_roles m on m.oid = a.member
 where r.rolname in ('rol_gestor_inventario', 'rol_financiero', 'rol_encargado_sucursal', 'rol_administrador', 'rol_admin_tienda', 'rol_lectura_quito');


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/
--El link LK_QUITO se vuelve a importar para que tenga ROL y EMPLEADO (y ya no ADMINISTRADOR)
drop schema if exists LK_QUITO cascade;
create schema LK_QUITO;
import foreign schema QUITO except (V_PEDIDO, V_DETALLE_PEDIDO, V_PAGO, V_DATO_FACTURA, V_BODEGA, V_KARDEX, V_EXISTENCIA)
   from server SRV_QUITO into LK_QUITO;
revoke all on schema LK_QUITO from public, anon, authenticated;

--Roles de la BASE en Guayaquil: el gestor mueve el stock de Mall del Sol, el financiero lee ventas y el DWH
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_GESTOR_INVENTARIO')) then create role ROL_GESTOR_INVENTARIO; end if; end $$;
grant usage on schema GUAYAQUIL to ROL_GESTOR_INVENTARIO;
grant select on GUAYAQUIL.PRODUCTO, GUAYAQUIL.PRODUCTO_TALLA, GUAYAQUIL.BODEGA, GUAYAQUIL.TRANSACCION to ROL_GESTOR_INVENTARIO;
grant select, insert, update on GUAYAQUIL.PROD_BODGA to ROL_GESTOR_INVENTARIO;
grant select, insert on GUAYAQUIL.KARDEX to ROL_GESTOR_INVENTARIO;
grant usage on sequence GUAYAQUIL.SEQ_KARDEX to ROL_GESTOR_INVENTARIO;

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_FINANCIERO')) then create role ROL_FINANCIERO; end if; end $$;
grant usage on schema GUAYAQUIL, DWH to ROL_FINANCIERO;
grant select on GUAYAQUIL.PEDIDO, GUAYAQUIL.DETALLE_PEDIDO, GUAYAQUIL.PAGO, GUAYAQUIL.DATO_FACTURA, GUAYAQUIL.CLIENTE to ROL_FINANCIERO;
grant select on all tables in schema DWH to ROL_FINANCIERO;

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_INVENTARIO')) then create role U_INVENTARIO login; end if; end $$;
alter role U_INVENTARIO with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_GESTOR_INVENTARIO to U_INVENTARIO;
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_FINANCIERO')) then create role U_FINANCIERO login; end if; end $$;
alter role U_FINANCIERO with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_FINANCIERO to U_FINANCIERO;

--ROL_ENCARGADO_SUCURSAL: atiende los pedidos del fragmento de este servidor (Mall del Sol)
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_ENCARGADO_SUCURSAL')) then create role ROL_ENCARGADO_SUCURSAL; end if; end $$;
grant usage on schema GUAYAQUIL to ROL_ENCARGADO_SUCURSAL;
grant select on GUAYAQUIL.PEDIDO, GUAYAQUIL.DETALLE_PEDIDO, GUAYAQUIL.PAGO, GUAYAQUIL.DATO_FACTURA, GUAYAQUIL.CLIENTE, GUAYAQUIL.SUCURSAL,
                GUAYAQUIL.BODEGA, GUAYAQUIL.PROD_BODGA, GUAYAQUIL.KARDEX, GUAYAQUIL.PRODUCTO, GUAYAQUIL.PRODUCTO_TALLA to ROL_ENCARGADO_SUCURSAL;
grant update (PED_ESTADO) on GUAYAQUIL.PEDIDO to ROL_ENCARGADO_SUCURSAL;
grant update (PAG_ESTADO, PAG_FECHA) on GUAYAQUIL.PAGO to ROL_ENCARGADO_SUCURSAL;

--ROL_ADMINISTRADOR: todo sobre el fragmento GUAYAQUIL y lectura del DWH
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('ROL_ADMINISTRADOR')) then create role ROL_ADMINISTRADOR; end if; end $$;
grant usage on schema GUAYAQUIL, DWH to ROL_ADMINISTRADOR;
grant select, insert, update, delete on all tables in schema GUAYAQUIL to ROL_ADMINISTRADOR;
grant usage on all sequences in schema GUAYAQUIL to ROL_ADMINISTRADOR;
grant select on all tables in schema DWH to ROL_ADMINISTRADOR;
grant execute on all procedures in schema DWH to ROL_ADMINISTRADOR;

do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_ENCARGADO')) then create role U_ENCARGADO login; end if; end $$;
alter role U_ENCARGADO with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_ENCARGADO_SUCURSAL to U_ENCARGADO;
do $$ begin if not exists (select 1 from pg_roles where rolname = lower('U_ADMINISTRADOR')) then create role U_ADMINISTRADOR login; end if; end $$;
alter role U_ADMINISTRADOR with password 'ESCRIBE_AQUI_LA_CLAVE';
grant ROL_ADMINISTRADOR to U_ADMINISTRADOR;

select foreign_table_name from information_schema.foreign_tables where foreign_table_schema = 'lk_quito' and foreign_table_name in ('rol', 'empleado');
