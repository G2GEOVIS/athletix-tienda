/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Auditoría                                                     */
/* Cada servidor guarda en su tabla AUDITORIA quién insertó,     */
/* cambió o borró pedidos, pagos, facturas, stock (y en Quito    */
/* también precios, clientes y roles del personal), cuándo, y    */
/* qué valores tenía antes y después. Si el cambio viene de la   */
/* tienda se guarda también el correo de la cuenta.              */
/* Solo el administrador la puede leer y nadie la puede cambiar  */
/* ni borrar.                                                    */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO                                      */
/*==============================================================*/

create table if not exists QUITO.AUDITORIA (
   AUD_CODIGO           BIGINT               generated always as identity,
   AUD_FECHA            TIMESTAMPTZ          not null default now(),
   AUD_USUARIO_BD       VARCHAR(63)          not null,
   AUD_USUARIO_PAGINA   VARCHAR(120)         null,
   AUD_TABLA            VARCHAR(40)          not null,
   AUD_OPERACION        VARCHAR(6)           not null
      constraint CKC_AUD_OPERACION_AUDITORI check (AUD_OPERACION in ('INSERT','UPDATE','DELETE')),
   AUD_LLAVE            VARCHAR(80)          not null,
   AUD_ANTES            JSONB                null,
   AUD_DESPUES          JSONB                null,
   constraint PK_AUDITORIA primary key (AUD_CODIGO)
);
comment on table QUITO.AUDITORIA is
'Registro de quién cambió qué y cuándo. AUD_USUARIO_BD es el usuario de la conexión (SQL Developer, el link o la página); AUD_USUARIO_PAGINA es el correo de la cuenta cuando el cambio viene de la tienda. En UPDATE solo se guardan las columnas que cambiaron';
create index if not exists IDX_AUDITORIA_TABLA on QUITO.AUDITORIA (AUD_TABLA, AUD_FECHA desc);

revoke all on QUITO.AUDITORIA from public, anon, authenticated;
grant select on QUITO.AUDITORIA to ROL_ADMINISTRADOR;

/* Nadie puede cambiar ni borrar la auditoría, ni el administrador */
create or replace function QUITO.FN_TRG_AUDITORIA_FIJA() returns trigger language plpgsql as $$
begin
  raise exception 'LA AUDITORIA NO SE PUEDE MODIFICAR NI BORRAR';
end $$;
drop trigger if exists TRG_AUDITORIA_FIJA on QUITO.AUDITORIA;
create trigger TRG_AUDITORIA_FIJA before update or delete on QUITO.AUDITORIA
  for each row execute function QUITO.FN_TRG_AUDITORIA_FIJA();

create or replace function QUITO.FN_TRG_AUDITORIA() returns trigger
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_antes   jsonb := case when TG_OP <> 'INSERT' then to_jsonb(OLD) end;
  v_despues jsonb := case when TG_OP <> 'DELETE' then to_jsonb(NEW) end;
  v_fila    jsonb := coalesce(v_despues, v_antes);
  v_llave   text;
  v_correo  text;
  k         text;
begin
  /* En UPDATE solo quedan las columnas que cambiaron */
  if TG_OP = 'UPDATE' then
    for k in select jsonb_object_keys(v_despues) loop
      if v_antes -> k = v_despues -> k then
        v_antes := v_antes - k; v_despues := v_despues - k;
      end if;
    end loop;
    if v_despues = '{}'::jsonb then return null; end if;
  end if;
  /* La llave del registro: columnas que vienen como argumento del disparador */
  select string_agg(coalesce(v_fila ->> lower(trim(c)), ''), '/') into v_llave
    from unnest(string_to_array(TG_ARGV[0], ',')) as c;
  /* El correo de la cuenta de la tienda, si el cambio viene de la página */
  begin
    v_correo := nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email';
  exception when others then v_correo := null;
  end;
  insert into QUITO.AUDITORIA (AUD_USUARIO_BD, AUD_USUARIO_PAGINA, AUD_TABLA, AUD_OPERACION, AUD_LLAVE, AUD_ANTES, AUD_DESPUES)
  values (session_user, v_correo, upper(TG_TABLE_NAME), TG_OP, left(coalesce(v_llave, ''), 80), v_antes, v_despues);
  return null;
end $$;

drop trigger if exists TRG_AUDITORIA on QUITO.PEDIDO;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.PEDIDO
  for each row execute function QUITO.FN_TRG_AUDITORIA('PED_NUMERO');
drop trigger if exists TRG_AUDITORIA on QUITO.PAGO;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.PAGO
  for each row execute function QUITO.FN_TRG_AUDITORIA('PAG_CODIGO');
drop trigger if exists TRG_AUDITORIA on QUITO.DATO_FACTURA;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.DATO_FACTURA
  for each row execute function QUITO.FN_TRG_AUDITORIA('PED_NUMERO');
drop trigger if exists TRG_AUDITORIA on QUITO.PROD_BODGA;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.PROD_BODGA
  for each row execute function QUITO.FN_TRG_AUDITORIA('BOD_CODIGO,PRD_CODIGO,PTA_TALLA');
drop trigger if exists TRG_AUDITORIA on QUITO.PRODUCTO;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.PRODUCTO
  for each row execute function QUITO.FN_TRG_AUDITORIA('PRD_CODIGO');
drop trigger if exists TRG_AUDITORIA on QUITO.CLIENTE;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.CLIENTE
  for each row execute function QUITO.FN_TRG_AUDITORIA('CLI_CEDULA');
drop trigger if exists TRG_AUDITORIA on QUITO.EMPLEADO;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.EMPLEADO
  for each row execute function QUITO.FN_TRG_AUDITORIA('EML_CORREO');
drop trigger if exists TRG_AUDITORIA on QUITO.USUARIO_BD_CLIENTE;
create trigger TRG_AUDITORIA after insert or update or delete on QUITO.USUARIO_BD_CLIENTE
  for each row execute function QUITO.FN_TRG_AUDITORIA('UBC_USUARIO');

/* Comprobación: tablas auditadas */
select event_object_table as tabla, string_agg(distinct event_manipulation, ', ') as operaciones
  from information_schema.triggers
 where trigger_schema = lower('QUITO') and trigger_name = 'trg_auditoria'
 group by 1 order by 1;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

create table if not exists GUAYAQUIL.AUDITORIA (
   AUD_CODIGO           BIGINT               generated always as identity,
   AUD_FECHA            TIMESTAMPTZ          not null default now(),
   AUD_USUARIO_BD       VARCHAR(63)          not null,
   AUD_USUARIO_PAGINA   VARCHAR(120)         null,
   AUD_TABLA            VARCHAR(40)          not null,
   AUD_OPERACION        VARCHAR(6)           not null
      constraint CKC_AUD_OPERACION_AUDITORI check (AUD_OPERACION in ('INSERT','UPDATE','DELETE')),
   AUD_LLAVE            VARCHAR(80)          not null,
   AUD_ANTES            JSONB                null,
   AUD_DESPUES          JSONB                null,
   constraint PK_AUDITORIA primary key (AUD_CODIGO)
);
comment on table GUAYAQUIL.AUDITORIA is
'Registro de quién cambió qué y cuándo. AUD_USUARIO_BD es el usuario de la conexión (SQL Developer, el link o la página); AUD_USUARIO_PAGINA es el correo de la cuenta cuando el cambio viene de la tienda. En UPDATE solo se guardan las columnas que cambiaron';
create index if not exists IDX_AUDITORIA_TABLA on GUAYAQUIL.AUDITORIA (AUD_TABLA, AUD_FECHA desc);

revoke all on GUAYAQUIL.AUDITORIA from public, anon, authenticated;
grant select on GUAYAQUIL.AUDITORIA to ROL_ADMINISTRADOR;

/* Nadie puede cambiar ni borrar la auditoría, ni el administrador */
create or replace function GUAYAQUIL.FN_TRG_AUDITORIA_FIJA() returns trigger language plpgsql as $$
begin
  raise exception 'LA AUDITORIA NO SE PUEDE MODIFICAR NI BORRAR';
end $$;
drop trigger if exists TRG_AUDITORIA_FIJA on GUAYAQUIL.AUDITORIA;
create trigger TRG_AUDITORIA_FIJA before update or delete on GUAYAQUIL.AUDITORIA
  for each row execute function GUAYAQUIL.FN_TRG_AUDITORIA_FIJA();

create or replace function GUAYAQUIL.FN_TRG_AUDITORIA() returns trigger
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
declare
  v_antes   jsonb := case when TG_OP <> 'INSERT' then to_jsonb(OLD) end;
  v_despues jsonb := case when TG_OP <> 'DELETE' then to_jsonb(NEW) end;
  v_fila    jsonb := coalesce(v_despues, v_antes);
  v_llave   text;
  v_correo  text;
  k         text;
begin
  /* En UPDATE solo quedan las columnas que cambiaron */
  if TG_OP = 'UPDATE' then
    for k in select jsonb_object_keys(v_despues) loop
      if v_antes -> k = v_despues -> k then
        v_antes := v_antes - k; v_despues := v_despues - k;
      end if;
    end loop;
    if v_despues = '{}'::jsonb then return null; end if;
  end if;
  /* La llave del registro: columnas que vienen como argumento del disparador */
  select string_agg(coalesce(v_fila ->> lower(trim(c)), ''), '/') into v_llave
    from unnest(string_to_array(TG_ARGV[0], ',')) as c;
  /* El correo de la cuenta de la tienda, si el cambio viene de la página */
  begin
    v_correo := nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email';
  exception when others then v_correo := null;
  end;
  insert into GUAYAQUIL.AUDITORIA (AUD_USUARIO_BD, AUD_USUARIO_PAGINA, AUD_TABLA, AUD_OPERACION, AUD_LLAVE, AUD_ANTES, AUD_DESPUES)
  values (session_user, v_correo, upper(TG_TABLE_NAME), TG_OP, left(coalesce(v_llave, ''), 80), v_antes, v_despues);
  return null;
end $$;

drop trigger if exists TRG_AUDITORIA on GUAYAQUIL.PEDIDO;
create trigger TRG_AUDITORIA after insert or update or delete on GUAYAQUIL.PEDIDO
  for each row execute function GUAYAQUIL.FN_TRG_AUDITORIA('PED_NUMERO');
drop trigger if exists TRG_AUDITORIA on GUAYAQUIL.PAGO;
create trigger TRG_AUDITORIA after insert or update or delete on GUAYAQUIL.PAGO
  for each row execute function GUAYAQUIL.FN_TRG_AUDITORIA('PAG_CODIGO');
drop trigger if exists TRG_AUDITORIA on GUAYAQUIL.DATO_FACTURA;
create trigger TRG_AUDITORIA after insert or update or delete on GUAYAQUIL.DATO_FACTURA
  for each row execute function GUAYAQUIL.FN_TRG_AUDITORIA('PED_NUMERO');
drop trigger if exists TRG_AUDITORIA on GUAYAQUIL.PROD_BODGA;
create trigger TRG_AUDITORIA after insert or update or delete on GUAYAQUIL.PROD_BODGA
  for each row execute function GUAYAQUIL.FN_TRG_AUDITORIA('BOD_CODIGO,PRD_CODIGO,PTA_TALLA');

/* Comprobación: tablas auditadas */
select event_object_table as tabla, string_agg(distinct event_manipulation, ', ') as operaciones
  from information_schema.triggers
 where trigger_schema = lower('GUAYAQUIL') and trigger_name = 'trg_auditoria'
 group by 1 order by 1;
