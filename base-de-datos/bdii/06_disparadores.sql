/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Disparadores (triggers)                                       */
/*  - Locales: KARDEX automático y hora de retiro del pedido.    */
/*  - Distribuidos: revisan en el OTRO servidor, por el link,    */
/*    que exista el padre antes de crear el hijo (integridad     */
/*    referencial distribuida, como TIB_PEDIDOCLIENTE del 6.2).  */
/*    El padre debe estar confirmado (COMMIT) en su servidor.    */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO (esquema PROD)                       */
/*==============================================================*/
set search_path = PROD, public;

/*--------------------------------------------------------------*/
/* TIA_PROD_BODGA: cada cambio de existencia queda en el KARDEX */
/* El tipo de transacción lo indica el procedimiento que hace el*/
/* cambio con set_config('athletix.transaccion', ...); si nadie */
/* lo indica es un INGRESO (alta) o un AJUSTE del administrador.*/
/*--------------------------------------------------------------*/
create or replace function PROD.TIA_PROD_BODGA() returns trigger
language plpgsql security definer set search_path = PROD, public as $$
declare
  v_anterior   PROD.KARDEX.KRD_SALDO_ANTERIOR%TYPE;
  v_cantidad   PROD.KARDEX.KRD_CANTIDAD%TYPE;
  v_trn_codigo PROD.KARDEX.TRN_CODIGO%TYPE;
  v_ped_numero PROD.KARDEX.PED_NUMERO%TYPE;
begin
  --PUNTO 1: existencia anterior (0 si la fila es nueva)
  if tg_op = 'INSERT' then v_anterior := 0; else v_anterior := old.PRB_EXISTENCIA; end if;
  v_cantidad := abs(new.PRB_EXISTENCIA - v_anterior);
  if v_cantidad = 0 then return new; end if;

  --PUNTO 2: tipo de movimiento
  v_trn_codigo := nullif(current_setting('athletix.transaccion', true), '');
  if v_trn_codigo is null then
    if tg_op = 'INSERT' then v_trn_codigo := 'INGRESO';
    elsif new.PRB_EXISTENCIA > v_anterior then v_trn_codigo := 'AJUSTE ENTRADA';
    else v_trn_codigo := 'AJUSTE SALIDA';
    end if;
  end if;
  v_ped_numero := nullif(current_setting('athletix.pedido', true), '')::integer;

  --PUNTO 3: registro en el kardex
  insert into PROD.KARDEX (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, PED_NUMERO, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO)
  values (new.BOD_CODIGO, new.PRD_CODIGO, new.PTA_TALLA, v_trn_codigo, v_ped_numero, v_cantidad, v_anterior, new.PRB_EXISTENCIA);
  return new;
end $$;

drop trigger if exists TIA_PROD_BODGA on PROD.PROD_BODGA;
create trigger TIA_PROD_BODGA after insert or update of PRB_EXISTENCIA on PROD.PROD_BODGA
   for each row execute function PROD.TIA_PROD_BODGA();

/*--------------------------------------------------------------*/
/* TIB_PEDIDO: la hora de retiro siempre cae con la sucursal    */
/* abierta; si no alcanza antes del cierre, sigue al día        */
/* siguiente desde la apertura (hora de Ecuador).               */
/*--------------------------------------------------------------*/
create or replace function PROD.TIB_PEDIDO() returns trigger
language plpgsql security definer set search_path = PROD, public as $$
declare
  v_apertura PROD.SUCURSAL.SUC_HORA_APERTURA%TYPE;
  v_cierre   PROD.SUCURSAL.SUC_HORA_CIERRE%TYPE;
  v_ahora    timestamp;
  v_dia      date;
  v_minutos  numeric;
  v_hechos   numeric;
  v_listo    timestamp;
begin
  select SUC_HORA_APERTURA, SUC_HORA_CIERRE into v_apertura, v_cierre
    from PROD.SUCURSAL where SUC_CODIGO = new.SUC_CODIGO;
  if not found then
    raise exception 'LA SUCURSAL % NO EXISTE. NO SE PUEDE CREAR EL PEDIDO', new.SUC_CODIGO;
  end if;

  v_ahora   := coalesce(new.PED_FECHA, now()) at time zone 'America/Guayaquil';
  v_dia     := v_ahora::date;
  v_minutos := greatest(0, extract(epoch from (new.PED_HORA_RETIRO - coalesce(new.PED_FECHA, now()))) / 60);

  if v_ahora::time < v_apertura then
    v_listo := v_dia + v_apertura + make_interval(mins => v_minutos::int);
  elsif v_ahora::time >= v_cierre then
    v_listo := v_dia + 1 + v_apertura + make_interval(mins => v_minutos::int);
  else
    v_listo := v_ahora + make_interval(mins => v_minutos::int);
    if v_listo > v_dia + v_cierre then
      v_hechos := extract(epoch from ((v_dia + v_cierre) - v_ahora)) / 60;
      v_listo  := v_dia + 1 + v_apertura + make_interval(mins => ceil(v_minutos - v_hechos)::int);
    end if;
  end if;

  new.PED_HORA_RETIRO := v_listo at time zone 'America/Guayaquil';
  return new;
end $$;

drop trigger if exists TIB_PEDIDO on PROD.PEDIDO;
create trigger TIB_PEDIDO before insert on PROD.PEDIDO
   for each row execute function PROD.TIB_PEDIDO();

/*--------------------------------------------------------------*/
/* TIB_PAGO (DISTRIBUIDO): si el pago es con una tarjeta        */
/* guardada, esa tarjeta (padre) debe existir en                */
/* COMELE.METODO_PAGO del servidor Guayaquil y ser del mismo    */
/* cliente del pedido.                                          */
/*--------------------------------------------------------------*/
create or replace function PROD.TIB_PAGO() returns trigger
language plpgsql security definer set search_path = PROD, public as $$
declare
  v_cli_cedula PROD.PEDIDO.CLI_CEDULA%TYPE;
  v_existe     integer;
begin
  if new.MTP_CODIGO is null then return new; end if;

  select CLI_CEDULA into v_cli_cedula from PROD.PEDIDO where PED_NUMERO = new.PED_NUMERO;

  select count(*) into v_existe
    from LK_COMELE.METODO_PAGO m
   where m.MTP_CODIGO = new.MTP_CODIGO and m.CLI_CEDULA = v_cli_cedula;

  if v_existe = 0 then
    raise exception 'EL PADRE NO EXISTE EN "METODO_PAGO" DEL SERVIDOR GUAYAQUIL. NO SE PUEDE CREAR EL HIJO EN "PAGO" (TARJETA %)', new.MTP_CODIGO
      using errcode = '23503';
  end if;
  return new;
end $$;

drop trigger if exists TIB_PAGO on PROD.PAGO;
create trigger TIB_PAGO before insert or update of MTP_CODIGO on PROD.PAGO
   for each row execute function PROD.TIB_PAGO();


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL (esquema COMELE)                 */
/* Todas leen al padre en PROD del servidor Quito por LK_PROD.   */
/*==============================================================*/
set search_path = COMELE, public;

/*--------------------------------------------------------------*/
/* Función de apoyo: el cliente (padre) existe en Quito         */
/*--------------------------------------------------------------*/
create or replace function COMELE.FN_EXISTE_CLIENTE_QUITO(v_cli_cedula varchar) returns boolean
language plpgsql security definer set search_path = COMELE, public as $$
declare
  v_existe integer;
begin
  select count(*) into v_existe from LK_PROD.CLIENTE where CLI_CEDULA = v_cli_cedula;
  return v_existe > 0;
end $$;

/*--------------------------------------------------------------*/
/* TIB_METODO_PAGO y TIB_CARRITO: el cliente debe existir en    */
/* PROD.CLIENTE (Quito)                                         */
/*--------------------------------------------------------------*/
create or replace function COMELE.TIB_CLIENTE_EN_QUITO() returns trigger
language plpgsql security definer set search_path = COMELE, public as $$
begin
  if not COMELE.FN_EXISTE_CLIENTE_QUITO(new.CLI_CEDULA) then
    raise exception 'EL PADRE NO EXISTE EN "CLIENTE" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "%" (CLIENTE %)', upper(tg_table_name), new.CLI_CEDULA
      using errcode = '23503';
  end if;
  return new;
end $$;

drop trigger if exists TIB_METODO_PAGO on COMELE.METODO_PAGO;
create trigger TIB_METODO_PAGO before insert on COMELE.METODO_PAGO
   for each row execute function COMELE.TIB_CLIENTE_EN_QUITO();

drop trigger if exists TIB_CARRITO on COMELE.CARRITO;
create trigger TIB_CARRITO before insert on COMELE.CARRITO
   for each row execute function COMELE.TIB_CLIENTE_EN_QUITO();

/*--------------------------------------------------------------*/
/* TIB_PROD_CARRITO: el producto y su talla deben existir en    */
/* PROD.PRODUCTO_TALLA (Quito) y el producto debe estar visible */
/*--------------------------------------------------------------*/
create or replace function COMELE.TIB_PROD_CARRITO() returns trigger
language plpgsql security definer set search_path = COMELE, public as $$
declare
  v_existe integer;
begin
  select count(*) into v_existe
    from LK_PROD.PRODUCTO_TALLA t join LK_PROD.PRODUCTO p on p.PRD_CODIGO = t.PRD_CODIGO
   where t.PRD_CODIGO = new.PRD_CODIGO and t.PTA_TALLA = new.PCA_TALLA and p.PRD_VISIBLE = 'S';

  if v_existe = 0 then
    raise exception 'EL PADRE NO EXISTE EN "PRODUCTO_TALLA" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "PROD_CARRITO" (PRODUCTO % TALLA %)', new.PRD_CODIGO, new.PCA_TALLA
      using errcode = '23503';
  end if;
  return new;
end $$;

drop trigger if exists TIB_PROD_CARRITO on COMELE.PROD_CARRITO;
create trigger TIB_PROD_CARRITO before insert or update of PRD_CODIGO, PCA_TALLA on COMELE.PROD_CARRITO
   for each row execute function COMELE.TIB_PROD_CARRITO();

/*--------------------------------------------------------------*/
/* TIB_FAVORITO: el cliente y el producto deben existir en Quito*/
/*--------------------------------------------------------------*/
create or replace function COMELE.TIB_FAVORITO() returns trigger
language plpgsql security definer set search_path = COMELE, public as $$
declare
  v_existe integer;
begin
  if not COMELE.FN_EXISTE_CLIENTE_QUITO(new.CLI_CEDULA) then
    raise exception 'EL PADRE NO EXISTE EN "CLIENTE" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "FAVORITO" (CLIENTE %)', new.CLI_CEDULA
      using errcode = '23503';
  end if;
  select count(*) into v_existe from LK_PROD.PRODUCTO where PRD_CODIGO = new.PRD_CODIGO;
  if v_existe = 0 then
    raise exception 'EL PADRE NO EXISTE EN "PRODUCTO" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "FAVORITO" (PRODUCTO %)', new.PRD_CODIGO
      using errcode = '23503';
  end if;
  return new;
end $$;

drop trigger if exists TIB_FAVORITO on COMELE.FAVORITO;
create trigger TIB_FAVORITO before insert on COMELE.FAVORITO
   for each row execute function COMELE.TIB_FAVORITO();

/*--------------------------------------------------------------*/
/* TIB_RESENA: solo reseña quien compró el producto. Revisa en  */
/* PROD.PEDIDO y PROD.DETALLE_PEDIDO (Quito) que exista una     */
/* compra del cliente que no esté cancelada.                    */
/*--------------------------------------------------------------*/
create or replace function COMELE.TIB_RESENA() returns trigger
language plpgsql security definer set search_path = COMELE, public as $$
declare
  v_compras integer;
begin
  select count(*) into v_compras
    from LK_PROD.PEDIDO p join LK_PROD.DETALLE_PEDIDO d on d.PED_NUMERO = p.PED_NUMERO
   where p.CLI_CEDULA = new.CLI_CEDULA and d.PRD_CODIGO = new.PRD_CODIGO and p.PED_ESTADO <> 'CANCELADO';

  if v_compras = 0 then
    raise exception 'Solo puedes reseñar productos que compraste.'
      using errcode = 'P0001', detail = 'NO EXISTE UNA COMPRA DEL PRODUCTO ' || new.PRD_CODIGO || ' EN PROD.DETALLE_PEDIDO DEL SERVIDOR QUITO';
  end if;
  new.RES_FECHA := now();
  return new;
end $$;

drop trigger if exists TIB_RESENA on COMELE.RESENA;
create trigger TIB_RESENA before insert or update on COMELE.RESENA
   for each row execute function COMELE.TIB_RESENA();

/* Comprobación de los disparadores de cada servidor */
select event_object_schema, event_object_table, trigger_name, action_timing, event_manipulation
  from information_schema.triggers
 where event_object_schema in ('prod','comele')
 order by 1, 2, 3;
