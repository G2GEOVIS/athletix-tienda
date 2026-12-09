/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Disparadores (triggers)                                       */
/*  - Locales: hora de retiro del pedido dentro del horario de   */
/*    la sucursal y números de los registros.                    */
/*  - Distribuidos: revisan en el OTRO servidor, por el link,    */
/*    que exista el padre antes de crear el hijo (integridad     */
/*    referencial distribuida, como TIB_PEDIDOCLIENTE del 6.2).  */
/*    El padre debe estar confirmado (COMMIT) en su servidor.    */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO (esquema QUITO)                      */
/*==============================================================*/
set search_path = QUITO, public;

/*--------------------------------------------------------------*/
/* TIB_PEDIDO: la hora de retiro siempre cae con la sucursal    */
/* abierta; si no alcanza antes del cierre, sigue al día        */
/* siguiente desde la apertura (hora de Ecuador).               */
/*--------------------------------------------------------------*/
create or replace function QUITO.TIB_PEDIDO() returns trigger
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_apertura QUITO.SUCURSAL.SUC_HORA_APERTURA%TYPE;
  v_cierre   QUITO.SUCURSAL.SUC_HORA_CIERRE%TYPE;
  v_ahora    timestamp;
  v_dia      date;
  v_minutos  numeric;
  v_hechos   numeric;
  v_listo    timestamp;
begin
  new.PED_FECHA  := coalesce(new.PED_FECHA, now());
  new.PED_ESTADO := coalesce(new.PED_ESTADO, 'RECIBIDO');

  select SUC_HORA_APERTURA, SUC_HORA_CIERRE into v_apertura, v_cierre
    from QUITO.SUCURSAL where SUC_CODIGO = new.SUC_CODIGO;
  if not found then
    raise exception 'LA SUCURSAL % NO EXISTE. NO SE PUEDE CREAR EL PEDIDO', new.SUC_CODIGO;
  end if;

  v_ahora   := new.PED_FECHA at time zone 'America/Guayaquil';
  v_dia     := v_ahora::date;
  v_minutos := greatest(0, extract(epoch from (new.PED_HORA_RETIRO - new.PED_FECHA)) / 60);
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

drop trigger if exists TIB_PEDIDO on QUITO.PEDIDO;
create trigger TIB_PEDIDO before insert on QUITO.PEDIDO
   for each row execute function QUITO.TIB_PEDIDO();

/*--------------------------------------------------------------*/
/* TIB_RESENA (DISTRIBUIDO): solo reseña quien compró el        */
/* producto. La compra puede estar en el fragmento Quito (local)*/
/* o en el fragmento Guayaquil (por el link LK_GUAYAQUIL).      */
/*--------------------------------------------------------------*/
create or replace function QUITO.TIB_RESENA() returns trigger
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_compras integer;
begin
  select count(*) into v_compras
    from QUITO.PEDIDO p join QUITO.DETALLE_PEDIDO d on d.PED_NUMERO = p.PED_NUMERO
   where p.CLI_CEDULA = new.CLI_CEDULA and d.PRD_CODIGO = new.PRD_CODIGO and p.PED_ESTADO <> 'CANCELADO';

  if v_compras = 0 then
    select count(*) into v_compras
      from LK_GUAYAQUIL.PEDIDO p join LK_GUAYAQUIL.DETALLE_PEDIDO d on d.PED_NUMERO = p.PED_NUMERO
     where p.CLI_CEDULA = new.CLI_CEDULA and d.PRD_CODIGO = new.PRD_CODIGO and p.PED_ESTADO <> 'CANCELADO';
  end if;

  if v_compras = 0 then
    raise exception 'Solo puedes reseñar productos que compraste.'
      using errcode = 'P0001', detail = 'NO EXISTE UNA COMPRA DEL PRODUCTO ' || new.PRD_CODIGO || ' EN NINGUNO DE LOS DOS SERVIDORES';
  end if;
  new.RES_FECHA := now();
  return new;
end $$;

drop trigger if exists TIB_RESENA on QUITO.RESENA;
create trigger TIB_RESENA before insert or update on QUITO.RESENA
   for each row execute function QUITO.TIB_RESENA();


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL (esquema GUAYAQUIL)              */
/* Los registros del fragmento Guayaquil los crea el servidor    */
/* Quito por el link; estos disparadores ponen sus números y     */
/* revisan que el padre exista en QUITO (LK_QUITO).              */
/*==============================================================*/
set search_path = GUAYAQUIL, public;

/*--------------------------------------------------------------*/
/* TIB_PEDIDO (DISTRIBUIDO): número de pedido y de factura      */
/* (desde 500001), hora de retiro dentro del horario de Mall    */
/* del Sol y el cliente (padre) debe existir en QUITO.CLIENTE.  */
/*--------------------------------------------------------------*/
create or replace function GUAYAQUIL.TIB_PEDIDO() returns trigger
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
declare
  v_existe   integer;
  v_apertura GUAYAQUIL.SUCURSAL.SUC_HORA_APERTURA%TYPE;
  v_cierre   GUAYAQUIL.SUCURSAL.SUC_HORA_CIERRE%TYPE;
  v_ahora    timestamp;
  v_dia      date;
  v_minutos  numeric;
  v_hechos   numeric;
  v_listo    timestamp;
begin
  --PUNTO 1: integridad distribuida con el cliente
  select count(*) into v_existe from LK_QUITO.CLIENTE where CLI_CEDULA = new.CLI_CEDULA;
  if v_existe = 0 then
    raise exception 'EL PADRE NO EXISTE EN "CLIENTE" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "PEDIDO" (CLIENTE %)', new.CLI_CEDULA
      using errcode = '23503';
  end if;

  --PUNTO 2: números y valores por defecto del fragmento Guayaquil
  new.PED_NUMERO  := coalesce(new.PED_NUMERO, nextval('GUAYAQUIL.SEQ_PEDIDO'));
  new.PED_FACTURA := coalesce(new.PED_FACTURA, nextval('GUAYAQUIL.SEQ_FACTURA'));
  new.PED_FECHA   := coalesce(new.PED_FECHA, now());
  new.PED_ESTADO  := coalesce(new.PED_ESTADO, 'RECIBIDO');

  --PUNTO 3: hora de retiro dentro del horario de la sucursal
  select SUC_HORA_APERTURA, SUC_HORA_CIERRE into v_apertura, v_cierre
    from GUAYAQUIL.SUCURSAL where SUC_CODIGO = new.SUC_CODIGO;
  if found and new.PED_HORA_RETIRO is not null then
    v_ahora   := new.PED_FECHA at time zone 'America/Guayaquil';
    v_dia     := v_ahora::date;
    v_minutos := greatest(0, extract(epoch from (new.PED_HORA_RETIRO - new.PED_FECHA)) / 60);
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
  end if;
  return new;
end $$;

drop trigger if exists TIB_PEDIDO on GUAYAQUIL.PEDIDO;
create trigger TIB_PEDIDO before insert on GUAYAQUIL.PEDIDO
   for each row execute function GUAYAQUIL.TIB_PEDIDO();

/*--------------------------------------------------------------*/
/* TIB_DETALLE_PEDIDO y TIB_PROD_BODGA (DISTRIBUIDOS): el       */
/* producto y su talla (padre) deben existir en                 */
/* QUITO.PRODUCTO_TALLA                                         */
/*--------------------------------------------------------------*/
create or replace function GUAYAQUIL.TIB_PRODUCTO_EN_QUITO() returns trigger
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
declare
  v_talla  varchar;
  v_existe integer;
begin
  if tg_table_name = 'detalle_pedido' then v_talla := new.DPE_TALLA; else v_talla := new.PTA_TALLA; end if;
  select count(*) into v_existe from LK_QUITO.PRODUCTO_TALLA
   where PRD_CODIGO = new.PRD_CODIGO and PTA_TALLA = v_talla;
  if v_existe = 0 then
    raise exception 'EL PADRE NO EXISTE EN "PRODUCTO_TALLA" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "%" (PRODUCTO % TALLA %)', upper(tg_table_name), new.PRD_CODIGO, v_talla
      using errcode = '23503';
  end if;
  return new;
end $$;

drop trigger if exists TIB_DETALLE_PEDIDO on GUAYAQUIL.DETALLE_PEDIDO;
create trigger TIB_DETALLE_PEDIDO before insert on GUAYAQUIL.DETALLE_PEDIDO
   for each row execute function GUAYAQUIL.TIB_PRODUCTO_EN_QUITO();

drop trigger if exists TIB_PROD_BODGA on GUAYAQUIL.PROD_BODGA;
create trigger TIB_PROD_BODGA before insert on GUAYAQUIL.PROD_BODGA
   for each row execute function GUAYAQUIL.TIB_PRODUCTO_EN_QUITO();

/*--------------------------------------------------------------*/
/* TIB_PAGO (DISTRIBUIDO): código del pago y, si se pagó con una*/
/* tarjeta guardada, la tarjeta (padre) debe existir en         */
/* QUITO.METODO_PAGO y ser del mismo cliente del pedido.        */
/*--------------------------------------------------------------*/
create or replace function GUAYAQUIL.TIB_PAGO() returns trigger
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
declare
  v_cli_cedula GUAYAQUIL.PEDIDO.CLI_CEDULA%TYPE;
  v_existe     integer;
begin
  new.PAG_CODIGO := coalesce(new.PAG_CODIGO, nextval('GUAYAQUIL.SEQ_PAGO'));
  new.PAG_FECHA  := coalesce(new.PAG_FECHA, now());
  if new.MTP_CODIGO is null then return new; end if;

  select CLI_CEDULA into v_cli_cedula from GUAYAQUIL.PEDIDO where PED_NUMERO = new.PED_NUMERO;
  select count(*) into v_existe from LK_QUITO.METODO_PAGO
   where MTP_CODIGO = new.MTP_CODIGO and CLI_CEDULA = v_cli_cedula;
  if v_existe = 0 then
    raise exception 'EL PADRE NO EXISTE EN "METODO_PAGO" DEL SERVIDOR QUITO. NO SE PUEDE CREAR EL HIJO EN "PAGO" (TARJETA %)', new.MTP_CODIGO
      using errcode = '23503';
  end if;
  return new;
end $$;

drop trigger if exists TIB_PAGO on GUAYAQUIL.PAGO;
create trigger TIB_PAGO before insert or update of MTP_CODIGO on GUAYAQUIL.PAGO
   for each row execute function GUAYAQUIL.TIB_PAGO();

/*--------------------------------------------------------------*/
/* TIB_KARDEX: número y fecha del movimiento                    */
/*--------------------------------------------------------------*/
create or replace function GUAYAQUIL.TIB_KARDEX() returns trigger
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
begin
  new.KRD_NUMERO := coalesce(new.KRD_NUMERO, nextval('GUAYAQUIL.SEQ_KARDEX'));
  new.KRD_FECHA  := coalesce(new.KRD_FECHA, now());
  return new;
end $$;

drop trigger if exists TIB_KARDEX on GUAYAQUIL.KARDEX;
create trigger TIB_KARDEX before insert on GUAYAQUIL.KARDEX
   for each row execute function GUAYAQUIL.TIB_KARDEX();

/* Comprobación de los disparadores de cada servidor */
select event_object_schema, event_object_table, trigger_name, action_timing, event_manipulation
  from information_schema.triggers
 where event_object_schema in ('quito','guayaquil')
 order by 1, 2, 3;
