/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Funciones para ejecutar desde SQL Developer                   */
/* SQL Developer está hecho para Oracle: con PostgreSQL no       */
/* siempre manda bien un CALL ni un bloque DO $$ ... $$ (lo corta*/
/* en cada punto y coma). Por eso cada acción de la demostración */
/* queda en una función que se ejecuta con un SELECT normal:     */
/*    select dwh.fn_cargar_dwh();                               */
/* Las funciones de prueba hacen la operación dentro de un       */
/* bloque con EXCEPTION (un savepoint): muestran lo que pasó y   */
/* la deshacen en los dos servidores, así no queda nada guardado.*/
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

-- Carga el DWH al momento (lo mismo que hacen los jobs cada hora)
create or replace function DWH.FN_CARGAR_DWH() returns text
language plpgsql security definer set search_path = DWH, public as $$
begin
  call DWH.SP_CARGA_INVENTARIO();
  call DWH.SP_CARGA_DW();
  return 'DWH CARGADO: ' || (select count(*) from DWH.HEC_VENTAS) || ' FILAS EN HEC_VENTAS Y '
      || (select count(*) from DWH.HEC_INVENTARIO where FECHA = (select max(FECHA) from DWH.HEC_INVENTARIO))
      || ' FILAS EN LA FOTO DE INVENTARIO DE HOY';
end $$;

-- Replica al momento el catálogo, las sucursales y los clientes de Quito (lo mismo que job_replicacion)
create or replace function GUAYAQUIL.FN_REPLICAR_AHORA() returns text
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
begin
  call GUAYAQUIL.SP_REPLICACION();
  return 'REPLICACION HECHA: ' || (select count(*) from GUAYAQUIL.PRODUCTO) || ' PRODUCTOS, '
      || (select count(*) from GUAYAQUIL.PRODUCTO_TALLA) || ' TALLAS Y '
      || (select count(*) from GUAYAQUIL.CLIENTE) || ' CLIENTES EN LAS REPLICAS';
end $$;

revoke all on function DWH.FN_CARGAR_DWH(), GUAYAQUIL.FN_REPLICAR_AHORA() from public, anon, authenticated;
grant execute on function DWH.FN_CARGAR_DWH() to ROL_ADMINISTRADOR;
grant execute on function GUAYAQUIL.FN_REPLICAR_AHORA() to ROL_ADMINISTRADOR;

select dwh.fn_cargar_dwh();


/*==============================================================*/
/* PARTE B - SERVIDOR QUITO                                      */
/*==============================================================*/

-- Replica al momento las existencias de Mall del Sol (lo mismo que job_existencias)
create or replace function QUITO.FN_REPLICAR_EXISTENCIAS_AHORA() returns text
language plpgsql security definer set search_path = QUITO, public as $$
begin
  call QUITO.SP_REPLICAR_EXISTENCIAS();
  return 'REPLICACION HECHA: ' || (select count(*) from QUITO.EXISTENCIA_GUAYAQUIL) || ' TALLAS DE B003 CON '
      || (select sum(PRB_EXISTENCIA) from QUITO.EXISTENCIA_GUAYAQUIL) || ' UNIDADES';
end $$;

-- Ajusta la existencia de una talla en una bodega (deja AJUSTE en el kardex de su servidor)
create or replace function QUITO.FN_AJUSTAR_STOCK(v_prd_codigo varchar, v_pta_talla varchar, v_bod_codigo varchar, v_existencia integer)
returns text language plpgsql security definer set search_path = QUITO, public as $$
begin
  call QUITO.SP_AJUSTAR_STOCK(v_prd_codigo, v_pta_talla, v_bod_codigo, v_existencia);
  return 'STOCK DE ' || upper(v_prd_codigo) || ' TALLA ' || upper(v_pta_talla) || ' EN ' || upper(v_bod_codigo) || ' = '
      || (select PRB_EXISTENCIA from QUITO.V_EXISTENCIA
           where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = upper(v_bod_codigo));
end $$;

-- Cambia el estado de un pedido de cualquiera de los dos servidores
create or replace function QUITO.FN_CAMBIAR_ESTADO(v_ped_numero integer, v_estado varchar) returns text
language plpgsql security definer set search_path = QUITO, public as $$
begin
  call QUITO.SP_CAMBIAR_ESTADO(v_ped_numero, v_estado);
  return 'PEDIDO ' || v_ped_numero || ' AHORA ESTA ' || (select PED_ESTADO from QUITO.V_PEDIDO where PED_NUMERO = v_ped_numero)
      || ' (SERVIDOR ' || upper(replace(QUITO.FN_FRAGMENTO_PEDIDO(v_ped_numero), 'lk_', '')) || ')';
end $$;

/*--------------------------------------------------------------*/
/* PRUEBA de la transacción distribuida: compra 1 unidad con    */
/* retiro en Mall del Sol, muestra el pedido creado en Guayaquil */
/* y el stock de B003, y DESHACE TODO en los dos servidores.     */
/*--------------------------------------------------------------*/
create or replace function QUITO.FN_PRUEBA_COMPRA_MALL_DEL_SOL(v_prd_codigo varchar, v_pta_talla varchar) returns text
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_cedula  QUITO.CLIENTE.CLI_CEDULA%TYPE;
  v_numero  integer;
  v_antes   integer;
  v_despues integer;
  v_kardex  text;
begin
  select CLI_CEDULA into v_cedula from QUITO.CLIENTE order by CLI_FECHA_REGISTRO limit 1;
  select PRB_EXISTENCIA into v_antes from LK_GUAYAQUIL.PROD_BODGA
   where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = 'B003';
  begin
    call QUITO.SP_REGISTRAR_PEDIDO(v_cedula, 'SUC003',
         jsonb_build_array(jsonb_build_object('producto', upper(v_prd_codigo), 'talla', upper(v_pta_talla), 'cantidad', 1)),
         gen_random_uuid(), null, v_numero);
    select PRB_EXISTENCIA into v_despues from LK_GUAYAQUIL.PROD_BODGA
     where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = 'B003';
    select string_agg(TRN_CODIGO || ' ' || KRD_SALDO_ANTERIOR || '->' || KRD_SALDO, ', ') into v_kardex
      from LK_GUAYAQUIL.KARDEX where PED_NUMERO = v_numero;
    raise exception using errcode = 'P0099', message =
      'PEDIDO ' || v_numero || ' CREADO EN GUAYAQUIL. STOCK B003: ' || v_antes || ' -> ' || v_despues || '. KARDEX GUAYAQUIL: ' || v_kardex || '.';
  exception
    when sqlstate 'P0099' then
      return sqlerrm || ' LUEGO SE DESHIZO TODO EN LOS DOS SERVIDORES: STOCK B003 = '
          || (select PRB_EXISTENCIA from LK_GUAYAQUIL.PROD_BODGA
               where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = 'B003');
    when others then
      return 'NO SE PUDO COMPRAR: ' || sqlerrm || ' (NO SE GUARDO NADA EN NINGUN SERVIDOR)';
  end;
end $$;

/*--------------------------------------------------------------*/
/* PRUEBA de la cancelación: compra 1 unidad en Mall del Sol, la */
/* cancela desde Quito y muestra el stock y el kardex de         */
/* Guayaquil. Al final DESHACE TODO.                             */
/*--------------------------------------------------------------*/
create or replace function QUITO.FN_PRUEBA_CANCELACION(v_prd_codigo varchar, v_pta_talla varchar) returns text
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_cedula QUITO.CLIENTE.CLI_CEDULA%TYPE;
  v_numero integer;
  v_antes  integer;
  v_venta  integer;
  v_final  integer;
  v_kardex text;
  v_pago   text;
begin
  select CLI_CEDULA into v_cedula from QUITO.CLIENTE order by CLI_FECHA_REGISTRO limit 1;
  select PRB_EXISTENCIA into v_antes from LK_GUAYAQUIL.PROD_BODGA
   where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = 'B003';
  begin
    call QUITO.SP_REGISTRAR_PEDIDO(v_cedula, 'SUC003',
         jsonb_build_array(jsonb_build_object('producto', upper(v_prd_codigo), 'talla', upper(v_pta_talla), 'cantidad', 1)),
         gen_random_uuid(), null, v_numero);
    select PRB_EXISTENCIA into v_venta from LK_GUAYAQUIL.PROD_BODGA
     where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = 'B003';
    call QUITO.SP_CAMBIAR_ESTADO(v_numero, 'CANCELADO');
    select PRB_EXISTENCIA into v_final from LK_GUAYAQUIL.PROD_BODGA
     where PRD_CODIGO = upper(v_prd_codigo) and PTA_TALLA = upper(v_pta_talla) and BOD_CODIGO = 'B003';
    select string_agg(TRN_CODIGO || ' ' || KRD_SALDO_ANTERIOR || '->' || KRD_SALDO, ', ' order by KRD_NUMERO) into v_kardex
      from LK_GUAYAQUIL.KARDEX where PED_NUMERO = v_numero;
    select PAG_ESTADO into v_pago from LK_GUAYAQUIL.PAGO where PED_NUMERO = v_numero;
    raise exception using errcode = 'P0099', message =
      'PEDIDO ' || v_numero || ' (GUAYAQUIL) CANCELADO DESDE QUITO. STOCK B003: ' || v_antes || ' -> ' || v_venta || ' (VENTA) -> '
      || v_final || ' (CANCELACION). KARDEX: ' || v_kardex || '. PAGO: ' || v_pago || ' (N = ANULADO).';
  exception
    when sqlstate 'P0099' then
      return sqlerrm || ' LUEGO SE DESHIZO TODO.';
    when others then
      return 'NO SE PUDO HACER LA PRUEBA: ' || sqlerrm;
  end;
end $$;

revoke all on function QUITO.FN_REPLICAR_EXISTENCIAS_AHORA(), QUITO.FN_AJUSTAR_STOCK(varchar, varchar, varchar, integer),
                       QUITO.FN_CAMBIAR_ESTADO(integer, varchar), QUITO.FN_PRUEBA_COMPRA_MALL_DEL_SOL(varchar, varchar),
                       QUITO.FN_PRUEBA_CANCELACION(varchar, varchar)
  from public, anon, authenticated;
grant execute on function QUITO.FN_REPLICAR_EXISTENCIAS_AHORA(), QUITO.FN_AJUSTAR_STOCK(varchar, varchar, varchar, integer),
                          QUITO.FN_CAMBIAR_ESTADO(integer, varchar)
  to ROL_ADMINISTRADOR;
grant execute on function QUITO.FN_CAMBIAR_ESTADO(integer, varchar) to ROL_ENCARGADO_SUCURSAL;

/* Comprobación */
select quito.fn_prueba_compra_mall_del_sol('LR', '40');
