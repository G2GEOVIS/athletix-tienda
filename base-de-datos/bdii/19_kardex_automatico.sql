/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Kardex siempre cuadrado con el stock                          */
/* Las compras, cancelaciones y ajustes de la tienda ya dejan su */
/* movimiento en el KARDEX (SP_MOVIMIENTO_STOCK). Pero un UPDATE */
/* hecho a mano en SQL Developer cambiaba PROD_BODGA sin dejar   */
/* rastro. Este disparador revisa al hacer COMMIT cada fila de   */
/* PROD_BODGA que cambió: si el último saldo del kardex no es    */
/* igual a la existencia, registra la diferencia como            */
/* AJUSTE ENTRADA o AJUSTE SALIDA.                               */
/* Es un CONSTRAINT TRIGGER diferido: se ejecuta al final de la  */
/* transacción, cuando el procedimiento ya escribió su kardex,   */
/* por eso los movimientos de la tienda no se duplican.          */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

create or replace function GUAYAQUIL.FN_TRG_KARDEX_MANUAL() returns trigger
language plpgsql security definer set search_path = GUAYAQUIL, public as $$
declare
  v_existencia integer;
  v_saldo      integer;
begin
  select PRB_EXISTENCIA into v_existencia from GUAYAQUIL.PROD_BODGA
   where PRD_CODIGO = NEW.PRD_CODIGO and PTA_TALLA = NEW.PTA_TALLA and BOD_CODIGO = NEW.BOD_CODIGO;
  if v_existencia is null then return null; end if;

  select KRD_SALDO into v_saldo from GUAYAQUIL.KARDEX
   where PRD_CODIGO = NEW.PRD_CODIGO and PTA_TALLA = NEW.PTA_TALLA and BOD_CODIGO = NEW.BOD_CODIGO
   order by KRD_NUMERO desc limit 1;
  v_saldo := coalesce(v_saldo, 0);

  if v_existencia <> v_saldo then
    insert into GUAYAQUIL.KARDEX (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, PED_NUMERO, KRD_FECHA, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO)
    values (NEW.BOD_CODIGO, NEW.PRD_CODIGO, NEW.PTA_TALLA,
            case when v_existencia > v_saldo then 'AJUSTE ENTRADA' else 'AJUSTE SALIDA' end,
            null, now(), abs(v_existencia - v_saldo), v_saldo, v_existencia);
  end if;
  return null;
end $$;

drop trigger if exists TRG_KARDEX_MANUAL on GUAYAQUIL.PROD_BODGA;
create constraint trigger TRG_KARDEX_MANUAL
  after insert or update of PRB_EXISTENCIA on GUAYAQUIL.PROD_BODGA
  deferrable initially deferred
  for each row execute function GUAYAQUIL.FN_TRG_KARDEX_MANUAL();

-- Las tallas que hoy no cuadran se registran ahora como ajuste
update GUAYAQUIL.PROD_BODGA b set PRB_EXISTENCIA = PRB_EXISTENCIA
 where PRB_EXISTENCIA <> coalesce((select k.KRD_SALDO from GUAYAQUIL.KARDEX k
                                    where k.PRD_CODIGO = b.PRD_CODIGO and k.PTA_TALLA = b.PTA_TALLA and k.BOD_CODIGO = b.BOD_CODIGO
                                    order by k.KRD_NUMERO desc limit 1), 0);
commit;

/* Comprobación: 0 tallas sin cuadrar */
select count(*) as TALLAS_SIN_CUADRAR
  from GUAYAQUIL.PROD_BODGA b
 where PRB_EXISTENCIA <> coalesce((select k.KRD_SALDO from GUAYAQUIL.KARDEX k
                                    where k.PRD_CODIGO = b.PRD_CODIGO and k.PTA_TALLA = b.PTA_TALLA and k.BOD_CODIGO = b.BOD_CODIGO
                                    order by k.KRD_NUMERO desc limit 1), 0);


/*==============================================================*/
/* PARTE B - SERVIDOR QUITO                                      */
/*==============================================================*/

create or replace function QUITO.FN_TRG_KARDEX_MANUAL() returns trigger
language plpgsql security definer set search_path = QUITO, public as $$
declare
  v_existencia integer;
  v_saldo      integer;
begin
  select PRB_EXISTENCIA into v_existencia from QUITO.PROD_BODGA
   where PRD_CODIGO = NEW.PRD_CODIGO and PTA_TALLA = NEW.PTA_TALLA and BOD_CODIGO = NEW.BOD_CODIGO;
  if v_existencia is null then return null; end if;

  select KRD_SALDO into v_saldo from QUITO.KARDEX
   where PRD_CODIGO = NEW.PRD_CODIGO and PTA_TALLA = NEW.PTA_TALLA and BOD_CODIGO = NEW.BOD_CODIGO
   order by KRD_NUMERO desc limit 1;
  v_saldo := coalesce(v_saldo, 0);

  if v_existencia <> v_saldo then
    insert into QUITO.KARDEX (BOD_CODIGO, PRD_CODIGO, PTA_TALLA, TRN_CODIGO, PED_NUMERO, KRD_FECHA, KRD_CANTIDAD, KRD_SALDO_ANTERIOR, KRD_SALDO)
    values (NEW.BOD_CODIGO, NEW.PRD_CODIGO, NEW.PTA_TALLA,
            case when v_existencia > v_saldo then 'AJUSTE ENTRADA' else 'AJUSTE SALIDA' end,
            null, now(), abs(v_existencia - v_saldo), v_saldo, v_existencia);
  end if;
  return null;
end $$;

drop trigger if exists TRG_KARDEX_MANUAL on QUITO.PROD_BODGA;
create constraint trigger TRG_KARDEX_MANUAL
  after insert or update of PRB_EXISTENCIA on QUITO.PROD_BODGA
  deferrable initially deferred
  for each row execute function QUITO.FN_TRG_KARDEX_MANUAL();

update QUITO.PROD_BODGA b set PRB_EXISTENCIA = PRB_EXISTENCIA
 where PRB_EXISTENCIA <> coalesce((select k.KRD_SALDO from QUITO.KARDEX k
                                    where k.PRD_CODIGO = b.PRD_CODIGO and k.PTA_TALLA = b.PTA_TALLA and k.BOD_CODIGO = b.BOD_CODIGO
                                    order by k.KRD_NUMERO desc limit 1), 0);
commit;

/*--------------------------------------------------------------*/
/* Catálogo de la tienda: además del total, cuánto hay de cada  */
/* talla en cada tienda (1 Quicentro, 2 El Recreo, 3 Mall del   */
/* Sol), para avisar antes de pagar si la tienda elegida no     */
/* tiene suficiente.                                            */
/*--------------------------------------------------------------*/
create or replace function QUITO.FN_EXISTENCIA_TIENDAS (v_prd_codigo varchar, v_pta_talla varchar)
returns jsonb language sql stable set search_path = QUITO, public as $$
  select jsonb_build_object(
    '1', coalesce((select PRB_EXISTENCIA from QUITO.PROD_BODGA where PRD_CODIGO = v_prd_codigo and PTA_TALLA = v_pta_talla and BOD_CODIGO = 'B001'), 0),
    '2', coalesce((select PRB_EXISTENCIA from QUITO.PROD_BODGA where PRD_CODIGO = v_prd_codigo and PTA_TALLA = v_pta_talla and BOD_CODIGO = 'B002'), 0),
    '3', coalesce((select PRB_EXISTENCIA from QUITO.EXISTENCIA_GUAYAQUIL where PRD_CODIGO = v_prd_codigo and PTA_TALLA = v_pta_talla and BOD_CODIGO = 'B003'), 0));
$$;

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
                                 'pta_cantidad', quito.fn_existencia_total(t.prd_codigo, t.pta_talla),
                                 'pta_tiendas', quito.fn_existencia_tiendas(t.prd_codigo, t.pta_talla))), '[]')
                           from quito.producto_talla t where t.prd_codigo = p.prd_codigo),
      'producto_imagen', (select coalesce(jsonb_agg(jsonb_build_object('pim_orden', i.pim_orden, 'pim_url', i.pim_url,
                                 'pim_descripcion', i.pim_descripcion) order by i.pim_orden), '[]')
                            from quito.producto_imagen i where i.prd_codigo = p.prd_codigo)) order by p.prd_codigo)
      from quito.producto p
     where p.prd_visible = 'S' or v_admin), '[]');
end $$;

/* Comprobación: 0 tallas sin cuadrar en las tres bodegas */
select count(*) as TALLAS_SIN_CUADRAR
  from (select distinct on (BOD_CODIGO, PRD_CODIGO, PTA_TALLA) BOD_CODIGO, PRD_CODIGO, PTA_TALLA, KRD_SALDO
          from QUITO.V_KARDEX order by BOD_CODIGO, PRD_CODIGO, PTA_TALLA, KRD_NUMERO desc) k
  join QUITO.V_EXISTENCIA e using (BOD_CODIGO, PRD_CODIGO, PTA_TALLA)
 where e.PRB_EXISTENCIA <> k.KRD_SALDO;
