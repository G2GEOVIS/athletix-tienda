/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: QUITO - Procedimientos del negocio (esquema PROD)   */
/*  sp_registrar_pedido : la compra (transacción distribuida)    */
/*  sp_cambiar_estado   : flujo del pedido en la sucursal        */
/*  sp_cancelar_pedido  : devuelve el stock y anula el pago      */
/*  sp_ajustar_stock    : el administrador corrige existencias   */
/* Se prueban con CALL (ver archivo 12) y los usa la página.     */
/*==============================================================*/
set search_path = PROD, public;

/*==============================================================*/
/* sp_registrar_pedido                                          */
/* 1. Valida sucursal, tarjeta (en Guayaquil por LK_COMELE) y   */
/*    productos.                                                */
/* 2. Crea el PEDIDO con su DETALLE y el PAGO.                  */
/* 3. Descuenta el stock de la bodega de la sucursal con        */
/*    FOR UPDATE en orden fijo (2PL: el bloqueo es la expansión,*/
/*    el COMMIT la contracción); cada salida queda en el KARDEX.*/
/* 4. Vacía el carrito del cliente en COMELE (Guayaquil).       */
/* Si algo falla se deshace TODO (también en Guayaquil).        */
/*==============================================================*/
create or replace procedure PROD.SP_REGISTRAR_PEDIDO (
   v_cli_cedula   in    PROD.PEDIDO.CLI_CEDULA%TYPE,
   v_suc_codigo   in    PROD.PEDIDO.SUC_CODIGO%TYPE,
   v_items        in    jsonb,
   v_clave_pago   in    PROD.PEDIDO.PED_CLAVE_PAGO%TYPE,
   v_mtp_codigo   in    PROD.PAGO.MTP_CODIGO%TYPE,
   v_ped_numero   inout PROD.PEDIDO.PED_NUMERO%TYPE)
language plpgsql security definer set search_path = PROD, public as $$
declare
  v_bod_codigo   PROD.BODEGA.BOD_CODIGO%TYPE;
  v_suc_nombre   PROD.SUCURSAL.SUC_DESCRIPCION%TYPE;
  v_iva          PROD.EMPRESA.EMP_IVA%TYPE;
  v_subtotal     PROD.PEDIDO.PED_SUBTOTAL%TYPE := 0;
  v_valor_iva    PROD.PEDIDO.PED_IVA%TYPE;
  v_mtp_marca    PROD.PAGO.PAG_MARCA%TYPE;
  v_mtp_ultimos4 PROD.PAGO.PAG_ULTIMOS4%TYPE;
  v_existencia   PROD.PROD_BODGA.PRB_EXISTENCIA%TYPE;
  v_unidades     integer := 0;
  v_productos    integer := 0;
  v_calzado      boolean := false;
  v_tecnologia   boolean := false;
  v_minutos      integer;
  r              record;
begin
  --PUNTO 1: sucursal y su bodega
  select s.SUC_DESCRIPCION, b.BOD_CODIGO into v_suc_nombre, v_bod_codigo
    from PROD.SUCURSAL s join PROD.BODEGA b on b.SUC_CODIGO = s.SUC_CODIGO
   where s.SUC_CODIGO = v_suc_codigo;
  if not found then
    raise exception 'Elige la tienda donde retirarás tu pedido.';
  end if;

  --PUNTO 2: tarjeta guardada del cliente (servidor Guayaquil); sin tarjeta = paga en la tienda
  if v_mtp_codigo is not null then
    select m.MTP_MARCA, m.MTP_ULTIMOS4 into v_mtp_marca, v_mtp_ultimos4
      from LK_COMELE.METODO_PAGO m
     where m.MTP_CODIGO = v_mtp_codigo and m.CLI_CEDULA = v_cli_cedula;
    if not found then
      raise exception 'Elige una tarjeta válida para pagar.';
    end if;
  end if;

  --PUNTO 3: productos del carrito (se agrupan por producto y talla)
  if v_items is null or jsonb_typeof(v_items) <> 'array' or jsonb_array_length(v_items) = 0 then
    raise exception 'El carrito está vacío.';
  end if;

  drop table if exists TMP_ITEMS;
  create temporary table TMP_ITEMS on commit drop as
  select p.PRD_CODIGO, p.PRD_NOMBRE, p.PRD_PRECIO_VENTA, p.PRD_TIENE_TALLA, p.PRD_VISIBLE, p.CAT_CODIGO,
         upper(coalesce(nullif(x->>'talla', ''), 'U')) as TALLA,
         sum((x->>'cantidad')::integer) as CANTIDAD
    from jsonb_array_elements(v_items) x
    left join PROD.PRODUCTO p on p.PRD_CODIGO = upper(x->>'producto')
   group by 1, 2, 3, 4, 5, 6, 7;

  for r in select * from TMP_ITEMS order by PRD_CODIGO, TALLA loop
    if r.PRD_CODIGO is null or r.PRD_VISIBLE = 'N' then
      raise exception 'Un producto del carrito ya no está disponible.';
    end if;
    if r.CANTIDAD is null or r.CANTIDAD < 1 then
      raise exception 'La cantidad de "%" no es válida.', r.PRD_NOMBRE;
    end if;
    if r.PRD_TIENE_TALLA = 'S' and r.TALLA = 'U' then
      raise exception 'Elige una talla para "%".', r.PRD_NOMBRE;
    end if;
    v_subtotal  := v_subtotal + r.PRD_PRECIO_VENTA * r.CANTIDAD;
    v_unidades  := v_unidades + r.CANTIDAD;
    v_productos := v_productos + 1;
    v_calzado    := v_calzado or r.CAT_CODIGO = 'C001';
    v_tecnologia := v_tecnologia or r.CAT_CODIGO = 'C002';
  end loop;

  --PUNTO 4: totales y tiempo de preparación (1 a 3 horas según lo que se pidió)
  select EMP_IVA into v_iva from PROD.EMPRESA limit 1;
  v_valor_iva := round(v_subtotal * v_iva, 2);
  v_minutos := 60 + 10 * greatest(v_unidades - 3, 0) + 15 * greatest(v_productos - 2, 0)
             + case when v_calzado then 20 else 0 end + case when v_tecnologia then 20 else 0 end;
  v_minutos := least(180, greatest(60, ceil(v_minutos / 5.0) * 5));

  --PUNTO 5: cabecera del pedido (el disparador TIB_PEDIDO ajusta la hora al horario de la sucursal)
  insert into PROD.PEDIDO (SUC_CODIGO, CLI_CEDULA, PED_SUBTOTAL, PED_IVA, PED_TOTAL, PED_CLAVE_PAGO, PED_CODIGO_RETIRO, PED_HORA_RETIRO)
  values (v_suc_codigo, v_cli_cedula, v_subtotal, v_valor_iva, v_subtotal + v_valor_iva, v_clave_pago,
          upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6)), now() + make_interval(mins => v_minutos))
  returning PED_NUMERO into v_ped_numero;

  --PUNTO 6: detalle del pedido
  insert into PROD.DETALLE_PEDIDO (PED_NUMERO, PRD_CODIGO, DPE_TALLA, DPE_CANTIDAD, DPE_PRECIO_UNI)
  select v_ped_numero, PRD_CODIGO, TALLA, CANTIDAD, PRD_PRECIO_VENTA from TMP_ITEMS;

  --PUNTO 7: stock de la bodega de la sucursal (bloqueo de fila y salida en el kardex)
  perform set_config('athletix.transaccion', 'VENTA', true);
  perform set_config('athletix.pedido', v_ped_numero::text, true);
  for r in select * from TMP_ITEMS order by PRD_CODIGO, TALLA loop
    select PRB_EXISTENCIA into v_existencia
      from PROD.PROD_BODGA
     where PRD_CODIGO = r.PRD_CODIGO and PTA_TALLA = r.TALLA and BOD_CODIGO = v_bod_codigo
       for update;
    if v_existencia is null or v_existencia < r.CANTIDAD then
      raise exception 'No hay stock suficiente de "%"% en %. Quedan % unidades: elige otra tienda o cambia la cantidad.',
        r.PRD_NOMBRE, case when r.TALLA = 'U' then '' else ' talla ' || r.TALLA end, v_suc_nombre, coalesce(v_existencia, 0);
    end if;
    update PROD.PROD_BODGA set PRB_EXISTENCIA = PRB_EXISTENCIA - r.CANTIDAD
     where PRD_CODIGO = r.PRD_CODIGO and PTA_TALLA = r.TALLA and BOD_CODIGO = v_bod_codigo;
  end loop;
  perform set_config('athletix.transaccion', '', true);
  perform set_config('athletix.pedido', '', true);

  --PUNTO 8: pago (simulado). Tarjeta = aprobado; en tienda = pendiente hasta retirar
  if v_mtp_codigo is not null then
    insert into PROD.PAGO (PED_NUMERO, MTP_CODIGO, PAG_FORMA, PAG_MARCA, PAG_ULTIMOS4, PAG_MONTO, PAG_ESTADO)
    values (v_ped_numero, v_mtp_codigo, 'TARJETA', v_mtp_marca, v_mtp_ultimos4, v_subtotal + v_valor_iva, 'A');
  else
    insert into PROD.PAGO (PED_NUMERO, PAG_FORMA, PAG_MONTO, PAG_ESTADO)
    values (v_ped_numero, 'EN TIENDA', v_subtotal + v_valor_iva, 'P');
  end if;

  --PUNTO 9: el carrito del cliente se vacía en el servidor Guayaquil
  delete from LK_COMELE.PROD_CARRITO where CLI_CEDULA = v_cli_cedula;
end $$;

/*==============================================================*/
/* sp_cancelar_pedido: devuelve las unidades a la bodega de la  */
/* sucursal (CANCELACION en el kardex) y anula el pago          */
/*==============================================================*/
create or replace procedure PROD.SP_CANCELAR_PEDIDO (v_ped_numero in PROD.PEDIDO.PED_NUMERO%TYPE)
language plpgsql security definer set search_path = PROD, public as $$
declare
  v_estado     PROD.PEDIDO.PED_ESTADO%TYPE;
  v_bod_codigo PROD.BODEGA.BOD_CODIGO%TYPE;
begin
  --PUNTO 1: el pedido se bloquea mientras se cancela
  select p.PED_ESTADO, b.BOD_CODIGO into v_estado, v_bod_codigo
    from PROD.PEDIDO p join PROD.BODEGA b on b.SUC_CODIGO = p.SUC_CODIGO
   where p.PED_NUMERO = v_ped_numero
     for update of p;
  if not found then
    raise exception 'EL PEDIDO % NO EXISTE', v_ped_numero;
  end if;
  if v_estado in ('RETIRADO', 'CANCELADO') then
    raise exception 'EL PEDIDO % YA FUE %', v_ped_numero, v_estado;
  end if;

  --PUNTO 2: devolución del stock
  perform set_config('athletix.transaccion', 'CANCELACION', true);
  perform set_config('athletix.pedido', v_ped_numero::text, true);
  update PROD.PROD_BODGA b set PRB_EXISTENCIA = b.PRB_EXISTENCIA + d.DPE_CANTIDAD
    from PROD.DETALLE_PEDIDO d
   where d.PED_NUMERO = v_ped_numero and b.PRD_CODIGO = d.PRD_CODIGO
     and b.PTA_TALLA = d.DPE_TALLA and b.BOD_CODIGO = v_bod_codigo;
  perform set_config('athletix.transaccion', '', true);
  perform set_config('athletix.pedido', '', true);

  --PUNTO 3: pago anulado y pedido cancelado
  update PROD.PAGO set PAG_ESTADO = 'N' where PED_NUMERO = v_ped_numero;
  update PROD.PEDIDO set PED_ESTADO = 'CANCELADO' where PED_NUMERO = v_ped_numero;
end $$;

/*==============================================================*/
/* sp_cambiar_estado: RECIBIDO -> PREPARANDO -> LISTO ->        */
/* RETIRADO (o CANCELADO antes de retirar). Al retirar se cobra */
/* el pago en la tienda.                                        */
/*==============================================================*/
create or replace procedure PROD.SP_CAMBIAR_ESTADO (
   v_ped_numero in PROD.PEDIDO.PED_NUMERO%TYPE,
   v_estado     in PROD.PEDIDO.PED_ESTADO%TYPE)
language plpgsql security definer set search_path = PROD, public as $$
declare
  v_actual PROD.PEDIDO.PED_ESTADO%TYPE;
  v_nuevo  PROD.PEDIDO.PED_ESTADO%TYPE := upper(v_estado);
begin
  select PED_ESTADO into v_actual from PROD.PEDIDO where PED_NUMERO = v_ped_numero for update;
  if not found then
    raise exception 'EL PEDIDO % NO EXISTE', v_ped_numero;
  end if;

  if not (v_nuevo = any (case v_actual
        when 'RECIBIDO'   then array['PREPARANDO','LISTO','CANCELADO']
        when 'PREPARANDO' then array['LISTO','CANCELADO']
        when 'LISTO'      then array['RETIRADO','CANCELADO']
        else array[]::text[] end)) then
    raise exception 'No se puede pasar un pedido de "%" a "%".', initcap(v_actual), initcap(v_nuevo);
  end if;

  if v_nuevo = 'CANCELADO' then
    call PROD.SP_CANCELAR_PEDIDO(v_ped_numero);
    return;
  end if;
  if v_nuevo = 'RETIRADO' then
    update PROD.PAGO set PAG_ESTADO = 'A', PAG_FECHA = now()
     where PED_NUMERO = v_ped_numero and PAG_FORMA = 'EN TIENDA';
  end if;
  update PROD.PEDIDO set PED_ESTADO = v_nuevo where PED_NUMERO = v_ped_numero;
end $$;

/*==============================================================*/
/* sp_ajustar_stock: el administrador deja la existencia de una */
/* talla en una bodega (AJUSTE ENTRADA o AJUSTE SALIDA)         */
/*==============================================================*/
create or replace procedure PROD.SP_AJUSTAR_STOCK (
   v_prd_codigo in PROD.PROD_BODGA.PRD_CODIGO%TYPE,
   v_pta_talla  in PROD.PROD_BODGA.PTA_TALLA%TYPE,
   v_bod_codigo in PROD.PROD_BODGA.BOD_CODIGO%TYPE,
   v_existencia in PROD.PROD_BODGA.PRB_EXISTENCIA%TYPE)
language plpgsql security definer set search_path = PROD, public as $$
begin
  if v_existencia < 0 then
    raise exception 'LA EXISTENCIA NO PUEDE SER NEGATIVA';
  end if;
  insert into PROD.PROD_BODGA (PRD_CODIGO, PTA_TALLA, BOD_CODIGO, PRB_EXISTENCIA)
  values (upper(v_prd_codigo), upper(v_pta_talla), upper(v_bod_codigo), v_existencia)
  on conflict (PRD_CODIGO, PTA_TALLA, BOD_CODIGO) do update set PRB_EXISTENCIA = excluded.PRB_EXISTENCIA;
end $$;

/*==============================================================*/
/* fn_existencia_total: unidades de una talla en las 3 bodegas  */
/*==============================================================*/
create or replace function PROD.FN_EXISTENCIA_TOTAL (v_prd_codigo varchar, v_pta_talla varchar)
returns integer language sql stable set search_path = PROD, public as $$
  select coalesce(sum(PRB_EXISTENCIA), 0)::integer from PROD.PROD_BODGA
   where PRD_CODIGO = v_prd_codigo and PTA_TALLA = v_pta_talla;
$$;

revoke all on procedure PROD.SP_REGISTRAR_PEDIDO, PROD.SP_CANCELAR_PEDIDO, PROD.SP_CAMBIAR_ESTADO, PROD.SP_AJUSTAR_STOCK from public, anon, authenticated;

/* Comprobación */
select routine_name, routine_type from information_schema.routines where routine_schema = 'prod' order by 1;
