/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Servidor: QUITO - Historial de compras de prueba              */
/* Crea pedidos para los clientes que YA tienen cuenta en la     */
/* tienda, en las tres sucursales y con fechas desde el día en   */
/* que cada cliente se registró. Cada pedido se crea con         */
/* SP_REGISTRAR_PEDIDO, por lo que el stock baja en la bodega de */
/* la sucursal y la venta queda en el KARDEX de su servidor (los */
/* de Mall del Sol se guardan en GUAYAQUIL por el link).         */
/* Después se ponen la fecha y el estado de cada pedido:         */
/* RETIRADO (con el pago aprobado), CANCELADO (con el stock      */
/* devuelto y el pago anulado) o, los más recientes, RECIBIDO,   */
/* PREPARANDO o LISTO.                                           */
/* No se toca ninguna tabla de la empresa ni los carritos.       */
/*==============================================================*/
set search_path = QUITO, public;

DO $$
declare
  v_total       integer := 55;     -- pedidos a crear
  v_hoy         timestamptz := now();
  v_ped_numero  QUITO.PEDIDO.PED_NUMERO%TYPE;
  v_cli         record;
  v_suc_codigo  QUITO.SUCURSAL.SUC_CODIGO%TYPE;
  v_bod_codigo  QUITO.BODEGA.BOD_CODIGO%TYPE;
  v_esquema     varchar;
  v_fecha       timestamptz;
  v_desde       timestamptz;
  v_items       jsonb;
  v_lineas      integer;
  v_prod        record;
  v_mtp_codigo  QUITO.METODO_PAGO.MTP_CODIGO%TYPE;
  v_estado      varchar;
  v_r           double precision;
  v_hechos      integer := 0;
  i             integer;
begin
  perform setseed(0.2026);

  --PUNTO 1: los carritos de los clientes se guardan aparte (el procedimiento los vacía al comprar)
  create temporary table TMP_CARRITO on commit drop as select * from QUITO.PROD_CARRITO;

  --PUNTO 2: fechas de las compras en orden, desde el primer registro de un cliente hasta hoy
  create temporary table TMP_FECHAS on commit drop as
  select (select min(CLI_FECHA_REGISTRO) from QUITO.CLIENTE)
         + (v_hoy - (select min(CLI_FECHA_REGISTRO) from QUITO.CLIENTE)) * random() as FECHA
    from generate_series(1, v_total);

  for v_fecha in select FECHA from TMP_FECHAS order by FECHA loop
    --PUNTO 3: hora de compra en Ecuador (más en la tarde y noche)
    v_r := random();
    v_fecha := ((v_fecha at time zone 'America/Guayaquil')::date
                + make_interval(hours => case when v_r < 0.15 then 8 + floor(random() * 4)::int
                                              when v_r < 0.65 then 12 + floor(random() * 7)::int
                                              else 19 + floor(random() * 4)::int end,
                                mins => floor(random() * 60)::int)) at time zone 'America/Guayaquil';
    if v_fecha > v_hoy - interval '10 minutes' then
      v_fecha := v_hoy - interval '10 minutes' - random() * interval '6 hours';
    end if;

    --PUNTO 4: un cliente que ya estaba registrado ese día
    select CLI_CEDULA, (select min(MTP_CODIGO) from QUITO.METODO_PAGO m where m.CLI_CEDULA = c.CLI_CEDULA) as MTP
      into v_cli
      from QUITO.CLIENTE c where c.CLI_FECHA_REGISTRO <= v_fecha
     order by random() limit 1;
    continue when v_cli.CLI_CEDULA is null;

    --PUNTO 5: sucursal (Quicentro 45 %, Mall del Sol 30 %, El Recreo 25 %) y su bodega
    v_r := random();
    v_suc_codigo := case when v_r < 0.45 then 'SUC001' when v_r < 0.75 then 'SUC003' else 'SUC002' end;
    v_bod_codigo := 'B' || substr(v_suc_codigo, 4);
    v_esquema    := QUITO.FN_FRAGMENTO(v_suc_codigo);

    --PUNTO 6: de 1 a 3 productos que se venden y tienen stock en esa bodega
    v_lineas := case when random() < 0.6 then 1 when random() < 0.7 then 2 else 3 end;
    v_items  := '[]';
    for v_prod in
      select e.PRD_CODIGO, e.PTA_TALLA, e.PRB_EXISTENCIA
        from QUITO.V_EXISTENCIA e join QUITO.PRODUCTO p on p.PRD_CODIGO = e.PRD_CODIGO
       where e.BOD_CODIGO = v_bod_codigo and e.PRB_EXISTENCIA >= 3 and p.PRD_VISIBLE = 'S'
       order by random() limit v_lineas
    loop
      v_items := v_items || jsonb_build_array(jsonb_build_object('producto', v_prod.PRD_CODIGO, 'talla', v_prod.PTA_TALLA,
                                                                 'cantidad', case when random() < 0.85 then 1 else 2 end));
    end loop;
    continue when jsonb_array_length(v_items) = 0;

    --PUNTO 7: forma de pago: tarjeta guardada del cliente (si tiene) o en la tienda
    v_mtp_codigo := case when v_cli.MTP is not null and random() < 0.75 then v_cli.MTP end;

    --PUNTO 8: la compra (transacción distribuida si es en Mall del Sol)
    v_ped_numero := null;
    call QUITO.SP_REGISTRAR_PEDIDO(v_cli.CLI_CEDULA, v_suc_codigo, v_items, gen_random_uuid(), v_mtp_codigo, v_ped_numero);

    --PUNTO 9: estado según la fecha. Más de 3 días: retirado (88 %) o cancelado
    if v_fecha < v_hoy - interval '3 days' then
      v_estado := case when random() < 0.88 then 'RETIRADO' else 'CANCELADO' end;
    else
      v_r := random();
      v_estado := case when v_r < 0.4 then 'RECIBIDO' when v_r < 0.7 then 'PREPARANDO' else 'LISTO' end;
    end if;
    if v_estado = 'CANCELADO' then
      call QUITO.SP_CANCELAR_PEDIDO(v_ped_numero);
    else
      execute format('update %I.PEDIDO set PED_ESTADO = $1 where PED_NUMERO = $2', v_esquema) using v_estado, v_ped_numero;
      if v_estado = 'RETIRADO' then
        execute format('update %I.PAGO set PAG_ESTADO = ''A'' where PED_NUMERO = $1', v_esquema) using v_ped_numero;
      end if;
    end if;

    --PUNTO 10: fechas reales del pedido, del pago y de los movimientos del kardex
    execute format('update %I.PEDIDO set PED_FECHA = $1, PED_HORA_RETIRO = $1 + interval ''90 minutes'' where PED_NUMERO = $2', v_esquema)
      using v_fecha, v_ped_numero;
    execute format('update %I.PAGO set PAG_FECHA = case when PAG_FORMA = ''EN TIENDA'' and PAG_ESTADO = ''A''
                                                       then $1 + interval ''2 hours'' else $1 end where PED_NUMERO = $2', v_esquema)
      using v_fecha, v_ped_numero;
    execute format('update %I.KARDEX set KRD_FECHA = case TRN_CODIGO when ''VENTA'' then $1 else $1 + interval ''1 day'' end
                     where PED_NUMERO = $2', v_esquema)
      using v_fecha, v_ped_numero;

    --PUNTO 11: algunos clientes piden factura con sus datos
    if random() < 0.35 then
      execute format('insert into %I.DATO_FACTURA (PED_NUMERO, DFA_TIPO, DFA_IDENTIFICACION, DFA_NOMBRE, DFA_DIRECCION, DFA_CORREO, DFA_TELEFONO)
                      select $1, ''CEDULA'', CLI_CEDULA, CLI_NOMBRES || '' '' || CLI_APELLIDOS,
                             coalesce(CLI_DIRECCION, ''Retiro en tienda ATHLETIX''), CLI_CORREO, CLI_CELULAR
                        from QUITO.CLIENTE where CLI_CEDULA = $2', v_esquema)
        using v_ped_numero, v_cli.CLI_CEDULA;
    end if;
    v_hechos := v_hechos + 1;
  end loop;

  --PUNTO 12: los carritos vuelven a quedar como estaban
  delete from QUITO.PROD_CARRITO;
  insert into QUITO.PROD_CARRITO select * from TMP_CARRITO;

  --PUNTO 13: la réplica del stock de Mall del Sol se actualiza
  call QUITO.SP_REPLICAR_EXISTENCIAS();

  raise notice 'PEDIDOS DE PRUEBA CREADOS: %', v_hechos;
end $$;

/* Comprobación por sucursal y estado */
select suc_codigo, ped_estado, count(*) pedidos, sum(ped_total) total
  from QUITO.V_PEDIDO group by suc_codigo, ped_estado order by 1, 2;

/* Para ver los datos en el DWH al momento, en el servidor GUAYAQUIL:
   call dwh.sp_carga_inventario();
   call dwh.sp_carga_dw();                                          */
