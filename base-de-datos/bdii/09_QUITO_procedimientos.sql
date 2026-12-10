/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: QUITO - Procedimientos del negocio (esquema QUITO)  */
/*  fn_fragmento        : en qué servidor están los datos de una */
/*                        sucursal (QUITO o LK_GUAYAQUIL)        */
/*  sp_registrar_pedido : la compra; si se retira en Mall del Sol*/
/*                        es una TRANSACCIÓN DISTRIBUIDA         */
/*  sp_cambiar_estado   : flujo del pedido en la sucursal        */
/*  sp_cancelar_pedido  : devuelve el stock y anula el pago      */
/*  sp_ajustar_stock    : el administrador corrige existencias   */
/* Todos registran cada movimiento de stock en el KARDEX del     */
/* servidor de la bodega. Se prueban con CALL (archivo 14).      */
/*==============================================================*/
set search_path = QUITO, public;

/*==============================================================*/
/* fn_fragmento: esquema donde están los pedidos, el stock y el */
/* kardex de una sucursal (fragmentación horizontal por ciudad) */
/*   Quito (UIO)     -> QUITO        (local)                    */
/*   Guayaquil (GYE) -> LK_GUAYAQUIL (servidor Guayaquil)       */
/*==============================================================*/
create or replace function QUITO.FN_FRAGMENTO (v_suc_codigo varchar) returns varchar
language sql stable set search_path = QUITO, public as $$
  select case c.CIU_CODIGO when 'UIO' then 'quito' else 'lk_guayaquil' end
    from QUITO.SUCURSAL s join QUITO.CIUDAD c on c.CIU_CODIGO = s.CIU_CODIGO
   where s.SUC_CODIGO = upper(v_suc_codigo);
$$;

-- Fragmento donde está un pedido (por su número)
create or replace function QUITO.FN_FRAGMENTO_PEDIDO (v_ped_numero integer) returns varchar
language plpgsql stable security definer set search_path = QUITO, public as $$
begin
  if exists (select 1 from QUITO.PEDIDO where PED_NUMERO = v_ped_numero) then return 'quito'; end if;
  if exists (select 1 from LK_GUAYAQUIL.PEDIDO where PED_NUMERO = v_ped_numero) then return 'lk_guayaquil'; end if;
  return null;
end $$;

/*==============================================================*/
/* fn_existencia_total: unidades de una talla en las 3 bodegas  */
/* (Quito local + réplica de Guayaquil)                         */
/*==============================================================*/
create or replace function QUITO.FN_EXISTENCIA_TOTAL (v_prd_codigo varchar, v_pta_talla varchar)
returns integer language sql stable set search_path = QUITO, public as $$
  select (select coalesce(sum(PRB_EXISTENCIA), 0) from QUITO.PROD_BODGA
           where PRD_CODIGO = v_prd_codigo and PTA_TALLA = v_pta_talla)
       + (select coalesce(sum(PRB_EXISTENCIA), 0) from QUITO.EXISTENCIA_GUAYAQUIL
           where PRD_CODIGO = v_prd_codigo and PTA_TALLA = v_pta_talla)::integer;
$$;

/*==============================================================*/
/* sp_movimiento_stock: cambia la existencia de una talla en una*/
/* bodega (local o remota) con bloqueo de fila y deja el        */
/* movimiento en el KARDEX de ese servidor.                     */
/*==============================================================*/
create or replace procedure QUITO.SP_MOVIMIENTO_STOCK (
   v_esquema    in varchar,
   v_bod_codigo in QUITO.KARDEX.BOD_CODIGO%TYPE,
   v_prd_codigo in QUITO.KARDEX.PRD_CODIGO%TYPE,
   v_pta_talla  in QUITO.KARDEX.PTA_TALLA%TYPE,
   v_trn_codigo in QUITO.KARDEX.TRN_CODIGO%TYPE,
   v_cambio     in integer,
   v_ped_numero in QUITO.KARDEX.PED_NUMERO%TYPE,
   v_nombre     in varchar default null)
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_anterior QUITO.PROD_BODGA.PRB_EXISTENCIA%TYPE;
  v_nuevo    QUITO.PROD_BODGA.PRB_EXISTENCIA%TYPE;
begin
  if v_cambio = 0 then return; end if;

  --PUNTO 1: bloqueo de la fila (2PL: el bloqueo es la expansión, el COMMIT la contracción)
  execute format('select PRB_EXISTENCIA from %I.PROD_BODGA where PRD_CODIGO = $1 and PTA_TALLA = $2 and BOD_CODIGO = $3 for update', v_esquema)
     into v_anterior using v_prd_codigo, v_pta_talla, v_bod_codigo;
  if v_anterior is null then
    if v_cambio < 0 then
      raise exception 'No hay stock de "%"% en esta tienda.', coalesce(v_nombre, v_prd_codigo), case when v_pta_talla = 'U' then '' else ' talla ' || v_pta_talla end;
    end if;
    execute format('insert into %I.PROD_BODGA (PRD_CODIGO, PTA_TALLA, BOD_CODIGO, PRB_EXISTENCIA) values ($1, $2, $3, 0)', v_esquema)
      using v_prd_codigo, v_pta_talla, v_bod_codigo;
    v_anterior := 0;
  end if;

  v_nuevo := v_anterior + v_cambio;
  if v_nuevo < 0 then
    raise exception 'No hay stock suficiente de "%"% en esta tienda. Quedan % unidades: elige otra tienda o cambia la cantidad.',
      coalesce(v_nombre, v_prd_codigo), case when v_pta_talla = 'U' then '' else ' talla ' || v_pta_talla end, v_anterior;
  end if;

  --PUNTO 2: nueva existencia y movimiento en el kardex del mismo servidor
  execute format('update %I.PROD_BODGA set PRB_EXISTENCIA = $1 where PRD_CODIGO = $2 and PTA_TALLA = $3 and BOD_CODIGO = $4', v_esquema)
    using v_nuevo, v_prd_codigo, v_pta_talla, v_bod_codigo;
  execute format('insert into %I.KARDEX (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, PED_NUMERO, KRD_FECHA, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO)
                  values ($1, $2, $3, $4, $5, now(), $6, $7, $8)', v_esquema)
    using v_bod_codigo, v_prd_codigo, v_pta_talla, v_trn_codigo, v_ped_numero, abs(v_cambio), v_anterior, v_nuevo;

  --PUNTO 3: si la bodega es de Guayaquil, la réplica de Quito se actualiza al momento
  if v_esquema = 'lk_guayaquil' then
    insert into QUITO.EXISTENCIA_GUAYAQUIL (PRD_CODIGO, PTA_TALLA, BOD_CODIGO, PRB_EXISTENCIA, EXG_FECHA_REPLICA)
    values (v_prd_codigo, v_pta_talla, v_bod_codigo, v_nuevo, now())
    on conflict (PRD_CODIGO, PTA_TALLA, BOD_CODIGO) do update set PRB_EXISTENCIA = excluded.PRB_EXISTENCIA, EXG_FECHA_REPLICA = now();
  end if;
end $$;

/*==============================================================*/
/* sp_registrar_pedido                                          */
/* 1. Valida la sucursal, la tarjeta y los productos.           */
/* 2. Crea el PEDIDO, su DETALLE y el PAGO en el servidor de la */
/*    sucursal: Quito (local) o Guayaquil (por LK_GUAYAQUIL).   */
/* 3. Descuenta el stock de la bodega de esa sucursal (VENTA en */
/*    el KARDEX).                                               */
/* 4. Vacía el carrito del cliente.                             */
/* Si algo falla se deshace TODO en los dos servidores.         */
/*==============================================================*/
create or replace procedure QUITO.SP_REGISTRAR_PEDIDO (
   v_cli_cedula   in    QUITO.PEDIDO.CLI_CEDULA%TYPE,
   v_suc_codigo   in    QUITO.PEDIDO.SUC_CODIGO%TYPE,
   v_items        in    jsonb,
   v_clave_pago   in    QUITO.PEDIDO.PED_CLAVE_PAGO%TYPE,
   v_mtp_codigo   in    QUITO.PAGO.MTP_CODIGO%TYPE,
   v_ped_numero   inout QUITO.PEDIDO.PED_NUMERO%TYPE)
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_esquema      varchar;
  v_bod_codigo   QUITO.BODEGA.BOD_CODIGO%TYPE;
  v_iva          QUITO.EMPRESA.EMP_IVA%TYPE;
  v_subtotal     QUITO.PEDIDO.PED_SUBTOTAL%TYPE := 0;
  v_valor_iva    QUITO.PEDIDO.PED_IVA%TYPE;
  v_mtp_marca    QUITO.PAGO.PAG_MARCA%TYPE;
  v_mtp_ultimos4 QUITO.PAGO.PAG_ULTIMOS4%TYPE;
  v_unidades     integer := 0;
  v_productos    integer := 0;
  v_calzado      boolean := false;
  v_tecnologia   boolean := false;
  v_minutos      integer;
  r              record;
begin
  --PUNTO 1: sucursal, servidor donde están sus datos y su bodega
  v_esquema := QUITO.FN_FRAGMENTO(v_suc_codigo);
  if v_esquema is null then
    raise exception 'Elige la tienda donde retirarás tu pedido.';
  end if;
  execute format('select BOD_CODIGO from %I.BODEGA where SUC_CODIGO = $1', v_esquema) into v_bod_codigo using v_suc_codigo;
  if v_bod_codigo is null then
    raise exception 'LA SUCURSAL % NO TIENE BODEGA', v_suc_codigo;
  end if;

  --PUNTO 2: tarjeta guardada del cliente; sin tarjeta = paga en la tienda al retirar
  if v_mtp_codigo is not null then
    select MTP_MARCA, MTP_ULTIMOS4 into v_mtp_marca, v_mtp_ultimos4
      from QUITO.METODO_PAGO where MTP_CODIGO = v_mtp_codigo and CLI_CEDULA = v_cli_cedula;
    if not found then
      raise exception 'Elige una tarjeta válida para pagar.';
    end if;
  end if;

  --PUNTO 3: productos del carrito (se agrupan por producto y talla)
  if v_items is null or jsonb_typeof(v_items) <> 'array' or jsonb_array_length(v_items) = 0 then
    raise exception 'El carrito está vacío.';
  end if;
  create temporary table if not exists TMP_ITEMS (PRD_CODIGO varchar, PRD_NOMBRE varchar, PRD_PRECIO_VENTA numeric,
         PRD_TIENE_TALLA char(1), PRD_VISIBLE char(1), CAT_CODIGO varchar, TALLA varchar, CANTIDAD integer) on commit drop;
  delete from TMP_ITEMS where true;  -- Supabase (pg_safeupdate) no acepta DELETE sin WHERE desde la página
  insert into TMP_ITEMS
  select p.PRD_CODIGO, p.PRD_NOMBRE, p.PRD_PRECIO_VENTA, p.PRD_TIENE_TALLA, p.PRD_VISIBLE, p.CAT_CODIGO,
         upper(coalesce(nullif(x->>'talla', ''), 'U')), sum((x->>'cantidad')::integer)
    from jsonb_array_elements(v_items) x
    left join QUITO.PRODUCTO p on p.PRD_CODIGO = upper(x->>'producto')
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
    v_subtotal   := v_subtotal + r.PRD_PRECIO_VENTA * r.CANTIDAD;
    v_unidades   := v_unidades + r.CANTIDAD;
    v_productos  := v_productos + 1;
    v_calzado    := v_calzado or r.CAT_CODIGO = 'C001';
    v_tecnologia := v_tecnologia or r.CAT_CODIGO = 'C002';
  end loop;

  --PUNTO 4: totales y tiempo de preparación (1 a 3 horas según lo que se pidió)
  select EMP_IVA into v_iva from QUITO.EMPRESA limit 1;
  v_valor_iva := round(v_subtotal * v_iva, 2);
  v_minutos := 60 + 10 * greatest(v_unidades - 3, 0) + 15 * greatest(v_productos - 2, 0)
             + case when v_calzado then 20 else 0 end + case when v_tecnologia then 20 else 0 end;
  v_minutos := least(180, greatest(60, ceil(v_minutos / 5.0) * 5));

  --PUNTO 5: cabecera del pedido en el servidor de la sucursal (TIB_PEDIDO ajusta la hora de retiro)
  execute format('insert into %I.PEDIDO (SUC_CODIGO, CLI_CEDULA, PED_FECHA, PED_ESTADO, PED_SUBTOTAL, PED_IVA, PED_TOTAL,
                                         PED_CLAVE_PAGO, PED_CODIGO_RETIRO, PED_HORA_RETIRO)
                  values ($1, $2, now(), ''RECIBIDO'', $3, $4, $5, $6, $7, $8) returning PED_NUMERO', v_esquema)
     into v_ped_numero
    using v_suc_codigo, v_cli_cedula, v_subtotal, v_valor_iva, v_subtotal + v_valor_iva, v_clave_pago,
          upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6)), now() + make_interval(mins => v_minutos);

  --PUNTO 6: detalle del pedido
  for r in select * from TMP_ITEMS order by PRD_CODIGO, TALLA loop
    execute format('insert into %I.DETALLE_PEDIDO (PED_NUMERO, PRD_CODIGO, DPE_TALLA, DPE_CANTIDAD, DPE_PRECIO_UNI) values ($1, $2, $3, $4, $5)', v_esquema)
      using v_ped_numero, r.PRD_CODIGO, r.TALLA, r.CANTIDAD, r.PRD_PRECIO_VENTA;
  end loop;

  --PUNTO 7: salida de stock de la bodega de la sucursal (VENTA en el kardex)
  for r in select * from TMP_ITEMS order by PRD_CODIGO, TALLA loop
    call QUITO.SP_MOVIMIENTO_STOCK(v_esquema, v_bod_codigo, r.PRD_CODIGO, r.TALLA, 'VENTA', -r.CANTIDAD, v_ped_numero, r.PRD_NOMBRE);
  end loop;

  --PUNTO 8: pago (simulado). Tarjeta = aprobado (A); en tienda = pendiente (P) hasta retirar
  if v_mtp_codigo is not null then
    execute format('insert into %I.PAGO (PED_NUMERO, MTP_CODIGO, PAG_FORMA, PAG_MARCA, PAG_ULTIMOS4, PAG_MONTO, PAG_FECHA, PAG_ESTADO)
                    values ($1, $2, ''TARJETA'', $3, $4, $5, now(), ''A'')', v_esquema)
      using v_ped_numero, v_mtp_codigo, v_mtp_marca, v_mtp_ultimos4, v_subtotal + v_valor_iva;
  else
    execute format('insert into %I.PAGO (PED_NUMERO, PAG_FORMA, PAG_MONTO, PAG_FECHA, PAG_ESTADO)
                    values ($1, ''EN TIENDA'', $2, now(), ''P'')', v_esquema)
      using v_ped_numero, v_subtotal + v_valor_iva;
  end if;

  --PUNTO 9: el carrito del cliente se vacía
  delete from QUITO.PROD_CARRITO where CLI_CEDULA = v_cli_cedula;
end $$;

/*==============================================================*/
/* sp_cancelar_pedido: devuelve las unidades a la bodega de la  */
/* sucursal (CANCELACION en el kardex) y anula el pago          */
/*==============================================================*/
create or replace procedure QUITO.SP_CANCELAR_PEDIDO (v_ped_numero in QUITO.PEDIDO.PED_NUMERO%TYPE)
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_esquema    varchar := QUITO.FN_FRAGMENTO_PEDIDO(v_ped_numero);
  v_estado     QUITO.PEDIDO.PED_ESTADO%TYPE;
  v_suc_codigo QUITO.PEDIDO.SUC_CODIGO%TYPE;
  v_bod_codigo QUITO.BODEGA.BOD_CODIGO%TYPE;
  r            record;
begin
  --PUNTO 1: el pedido se bloquea mientras se cancela
  if v_esquema is null then
    raise exception 'EL PEDIDO % NO EXISTE', v_ped_numero;
  end if;
  execute format('select PED_ESTADO, SUC_CODIGO from %I.PEDIDO where PED_NUMERO = $1 for update', v_esquema)
     into v_estado, v_suc_codigo using v_ped_numero;
  if v_estado in ('RETIRADO', 'CANCELADO') then
    raise exception 'EL PEDIDO % YA FUE %', v_ped_numero, v_estado;
  end if;
  execute format('select BOD_CODIGO from %I.BODEGA where SUC_CODIGO = $1', v_esquema) into v_bod_codigo using v_suc_codigo;

  --PUNTO 2: devolución del stock a la bodega
  for r in execute format('select PRD_CODIGO, DPE_TALLA, DPE_CANTIDAD from %I.DETALLE_PEDIDO where PED_NUMERO = $1', v_esquema) using v_ped_numero loop
    call QUITO.SP_MOVIMIENTO_STOCK(v_esquema, v_bod_codigo, r.PRD_CODIGO, r.DPE_TALLA, 'CANCELACION', r.DPE_CANTIDAD, v_ped_numero);
  end loop;

  --PUNTO 3: pago anulado (N) y pedido cancelado
  execute format('update %I.PAGO set PAG_ESTADO = ''N'' where PED_NUMERO = $1', v_esquema) using v_ped_numero;
  execute format('update %I.PEDIDO set PED_ESTADO = ''CANCELADO'' where PED_NUMERO = $1', v_esquema) using v_ped_numero;
end $$;

/*==============================================================*/
/* sp_cambiar_estado: RECIBIDO -> PREPARANDO -> LISTO ->        */
/* RETIRADO (o CANCELADO antes de retirar). Al retirar se cobra */
/* el pago en la tienda.                                        */
/*==============================================================*/
create or replace procedure QUITO.SP_CAMBIAR_ESTADO (
   v_ped_numero in QUITO.PEDIDO.PED_NUMERO%TYPE,
   v_estado     in QUITO.PEDIDO.PED_ESTADO%TYPE)
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_esquema varchar := QUITO.FN_FRAGMENTO_PEDIDO(v_ped_numero);
  v_actual  QUITO.PEDIDO.PED_ESTADO%TYPE;
  v_nuevo   QUITO.PEDIDO.PED_ESTADO%TYPE := upper(v_estado);
begin
  if v_esquema is null then
    raise exception 'EL PEDIDO % NO EXISTE', v_ped_numero;
  end if;
  execute format('select PED_ESTADO from %I.PEDIDO where PED_NUMERO = $1 for update', v_esquema) into v_actual using v_ped_numero;

  if not (v_nuevo = any (case v_actual
        when 'RECIBIDO'   then array['PREPARANDO','LISTO','CANCELADO']
        when 'PREPARANDO' then array['LISTO','CANCELADO']
        when 'LISTO'      then array['RETIRADO','CANCELADO']
        else array[]::text[] end)) then
    raise exception 'No se puede pasar un pedido de "%" a "%".', initcap(v_actual), initcap(v_nuevo);
  end if;

  if v_nuevo = 'CANCELADO' then
    call QUITO.SP_CANCELAR_PEDIDO(v_ped_numero);
    return;
  end if;
  if v_nuevo = 'RETIRADO' then
    execute format('update %I.PAGO set PAG_ESTADO = ''A'', PAG_FECHA = now() where PED_NUMERO = $1 and PAG_FORMA = ''EN TIENDA''', v_esquema)
      using v_ped_numero;
  end if;
  execute format('update %I.PEDIDO set PED_ESTADO = $1 where PED_NUMERO = $2', v_esquema) using v_nuevo, v_ped_numero;
end $$;

/*==============================================================*/
/* sp_ajustar_stock: el administrador deja la existencia de una */
/* talla en una bodega (AJUSTE ENTRADA o AJUSTE SALIDA)         */
/*==============================================================*/
create or replace procedure QUITO.SP_AJUSTAR_STOCK (
   v_prd_codigo in QUITO.PROD_BODGA.PRD_CODIGO%TYPE,
   v_pta_talla  in QUITO.PROD_BODGA.PTA_TALLA%TYPE,
   v_bod_codigo in QUITO.PROD_BODGA.BOD_CODIGO%TYPE,
   v_existencia in QUITO.PROD_BODGA.PRB_EXISTENCIA%TYPE)
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_esquema varchar := case when upper(v_bod_codigo) = 'B003' then 'lk_guayaquil' else 'quito' end;
  v_actual  integer;
begin
  if v_existencia < 0 then
    raise exception 'LA EXISTENCIA NO PUEDE SER NEGATIVA';
  end if;
  execute format('select PRB_EXISTENCIA from %I.PROD_BODGA where PRD_CODIGO = $1 and PTA_TALLA = $2 and BOD_CODIGO = $3', v_esquema)
     into v_actual using upper(v_prd_codigo), upper(v_pta_talla), upper(v_bod_codigo);
  call QUITO.SP_MOVIMIENTO_STOCK(v_esquema, upper(v_bod_codigo), upper(v_prd_codigo), upper(v_pta_talla),
       case when v_existencia >= coalesce(v_actual, 0) then 'AJUSTE ENTRADA' else 'AJUSTE SALIDA' end,
       v_existencia - coalesce(v_actual, 0), null);
end $$;

revoke all on procedure QUITO.SP_MOVIMIENTO_STOCK, QUITO.SP_REGISTRAR_PEDIDO, QUITO.SP_CANCELAR_PEDIDO,
                        QUITO.SP_CAMBIAR_ESTADO, QUITO.SP_AJUSTAR_STOCK from public, anon, authenticated;

/* Comprobación */
select routine_name, routine_type from information_schema.routines where routine_schema = 'quito' order by 1;
