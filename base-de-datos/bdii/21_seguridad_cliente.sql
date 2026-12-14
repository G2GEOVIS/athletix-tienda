/*==============================================================*/
/* PROYECTO FINAL BASE DE DATOS II - E-COMMERCE ATHLETIX         */
/* Seguridad en los datos: cada cliente ve solo lo suyo          */
/* El usuario de base del cliente (U_CLIENTE) ve el catálogo y   */
/* SOLO sus pedidos, pagos y facturas. No lo controla la página: */
/* lo controla la base con ROW LEVEL SECURITY (RLS), así que     */
/* aunque consulte la tabla completa, la base le devuelve solo   */
/* sus filas. Se hace en los dos servidores, porque los pedidos  */
/* de Mall del Sol viven en Guayaquil.                           */
/*                                                              */
/*  - USUARIO_BD_CLIENTE: qué usuario de base es qué cliente.    */
/*    El original está en Quito y se replica a Guayaquil.       */
/*  - FN_CEDULA_USUARIO_BD: la cédula del usuario conectado.     */
/*  - Políticas: el personal (y los links) ven todas las filas;  */
/*    ROL_CLIENTE solo las de su cédula.                         */
/*  - QUITO.V_MIS_FACTURAS: sus facturas de las tres tiendas.    */
/* Las funciones de la página son SECURITY DEFINER del dueño de  */
/* las tablas, por eso la tienda sigue funcionando igual.       */
/*==============================================================*/


/*==============================================================*/
/* PARTE A - SERVIDOR QUITO                                      */
/*==============================================================*/

/* Qué usuario de base corresponde a qué cliente */
create table if not exists QUITO.USUARIO_BD_CLIENTE (
   UBC_USUARIO          VARCHAR(63)          not null
      constraint CKC_UBC_USUARIO_USUARIO_ check (UBC_USUARIO = lower(UBC_USUARIO)),
   CLI_CEDULA           VARCHAR(20)          not null,
   UBC_FECHA            TIMESTAMPTZ          not null default now(),
   constraint PK_USUARIO_BD_CLIENTE primary key (UBC_USUARIO),
   constraint FK_USUARIO__REFERENCE_CLIENTE foreign key (CLI_CEDULA)
      references QUITO.CLIENTE (CLI_CEDULA)
);
comment on table QUITO.USUARIO_BD_CLIENTE is
'Usuario de la base (login) que corresponde a cada cliente. Las políticas RLS lo usan para mostrarle solo sus pedidos y facturas. Se replica a Guayaquil';
revoke all on QUITO.USUARIO_BD_CLIENTE from public, anon, authenticated;

/* U_CLIENTE es la cuenta de cliente de Geovanny Morocho (cédula 1723614481) */
insert into QUITO.USUARIO_BD_CLIENTE (UBC_USUARIO, CLI_CEDULA) values ('u_cliente', '1723614481')
    on conflict (UBC_USUARIO) do update set CLI_CEDULA = excluded.CLI_CEDULA;

create or replace function QUITO.FN_CEDULA_USUARIO_BD (v_usuario text)
returns varchar language sql stable security definer set search_path = QUITO, public as $$
  select CLI_CEDULA from QUITO.USUARIO_BD_CLIENTE where UBC_USUARIO = lower(v_usuario);
$$;
revoke all on function QUITO.FN_CEDULA_USUARIO_BD(text) from public, anon, authenticated;
grant execute on function QUITO.FN_CEDULA_USUARIO_BD(text) to ROL_CLIENTE;

/* RLS en los datos del pedido */
alter table QUITO.PEDIDO         enable row level security;
alter table QUITO.DETALLE_PEDIDO enable row level security;
alter table QUITO.PAGO           enable row level security;
alter table QUITO.DATO_FACTURA   enable row level security;

/* El personal de la empresa y el link de Guayaquil ven todas las filas
   (sus GRANT siguen decidiendo si pueden leer o cambiar) */
drop policy if exists POL_PEDIDO_PERSONAL on QUITO.PEDIDO;
create policy POL_PEDIDO_PERSONAL on QUITO.PEDIDO for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_LECTURA_QUITO
    using (true) with check (true);
drop policy if exists POL_DETALLE_PERSONAL on QUITO.DETALLE_PEDIDO;
create policy POL_DETALLE_PERSONAL on QUITO.DETALLE_PEDIDO for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_LECTURA_QUITO
    using (true) with check (true);
drop policy if exists POL_PAGO_PERSONAL on QUITO.PAGO;
create policy POL_PAGO_PERSONAL on QUITO.PAGO for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_LECTURA_QUITO
    using (true) with check (true);
drop policy if exists POL_FACTURA_PERSONAL on QUITO.DATO_FACTURA;
create policy POL_FACTURA_PERSONAL on QUITO.DATO_FACTURA for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_LECTURA_QUITO
    using (true) with check (true);

/* El cliente: solo lo suyo, y solo leer */
drop policy if exists POL_PEDIDO_CLIENTE on QUITO.PEDIDO;
create policy POL_PEDIDO_CLIENTE on QUITO.PEDIDO for select to ROL_CLIENTE
    using (CLI_CEDULA = QUITO.FN_CEDULA_USUARIO_BD(current_user));
drop policy if exists POL_DETALLE_CLIENTE on QUITO.DETALLE_PEDIDO;
create policy POL_DETALLE_CLIENTE on QUITO.DETALLE_PEDIDO for select to ROL_CLIENTE
    using (exists (select 1 from QUITO.PEDIDO p where p.PED_NUMERO = DETALLE_PEDIDO.PED_NUMERO));
drop policy if exists POL_PAGO_CLIENTE on QUITO.PAGO;
create policy POL_PAGO_CLIENTE on QUITO.PAGO for select to ROL_CLIENTE
    using (exists (select 1 from QUITO.PEDIDO p where p.PED_NUMERO = PAGO.PED_NUMERO));
drop policy if exists POL_FACTURA_CLIENTE on QUITO.DATO_FACTURA;
create policy POL_FACTURA_CLIENTE on QUITO.DATO_FACTURA for select to ROL_CLIENTE
    using (exists (select 1 from QUITO.PEDIDO p where p.PED_NUMERO = DATO_FACTURA.PED_NUMERO));

grant select on QUITO.PEDIDO, QUITO.DETALLE_PEDIDO, QUITO.PAGO, QUITO.DATO_FACTURA to ROL_CLIENTE;

/* Sus facturas de las tres tiendas (Quito y, por el link, Guayaquil) */
create or replace view QUITO.V_MIS_FACTURAS as
select case when p.SUC_CODIGO = 'SUC003' then 'GUAYAQUIL' else 'QUITO' end as SERVIDOR,
       p.PED_NUMERO, p.PED_FACTURA, p.PED_FECHA, s.SUC_DESCRIPCION as TIENDA, p.PED_ESTADO,
       p.PED_SUBTOTAL, p.PED_IVA, p.PED_TOTAL,
       coalesce(f.DFA_IDENTIFICACION, c.CLI_CEDULA) as FACTURA_A_IDENTIFICACION,
       coalesce(f.DFA_NOMBRE, c.CLI_NOMBRES || ' ' || c.CLI_APELLIDOS) as FACTURA_A_NOMBRE,
       g.PAG_FORMA, g.PAG_ESTADO
  from QUITO.V_PEDIDO p
  join QUITO.SUCURSAL s on s.SUC_CODIGO = p.SUC_CODIGO
  join QUITO.CLIENTE c on c.CLI_CEDULA = p.CLI_CEDULA
  left join QUITO.V_DATO_FACTURA f on f.PED_NUMERO = p.PED_NUMERO
  left join lateral (select x.PAG_FORMA, x.PAG_ESTADO from QUITO.V_PAGO x
                      where x.PED_NUMERO = p.PED_NUMERO order by x.PAG_CODIGO limit 1) g on true
 where p.CLI_CEDULA = QUITO.FN_CEDULA_USUARIO_BD(current_user);

comment on view QUITO.V_MIS_FACTURAS is
'Facturas del cliente conectado, de las tres tiendas. Filtra con el usuario de la conexión (current_user)';
revoke all on QUITO.V_MIS_FACTURAS from public, anon, authenticated;
grant select on QUITO.V_MIS_FACTURAS to ROL_CLIENTE;

/* Comprobación: la tabla tiene RLS y sus políticas */
select tablename, policyname, roles, cmd
  from pg_policies where schemaname = 'quito' order by tablename, policyname;


/*==============================================================*/
/* PARTE B - SERVIDOR GUAYAQUIL                                  */
/*==============================================================*/

create table if not exists GUAYAQUIL.USUARIO_BD_CLIENTE (
   UBC_USUARIO          VARCHAR(63)          not null,
   CLI_CEDULA           VARCHAR(20)          not null,
   UBC_FECHA            TIMESTAMPTZ          not null,
   constraint PK_USUARIO_BD_CLIENTE primary key (UBC_USUARIO),
   constraint FK_USUARIO__REFERENCE_CLIENTE foreign key (CLI_CEDULA)
      references GUAYAQUIL.CLIENTE (CLI_CEDULA)
);
comment on table GUAYAQUIL.USUARIO_BD_CLIENTE is
'Réplica de QUITO.USUARIO_BD_CLIENTE (la copia GUAYAQUIL.SP_REPLICACION cada minuto)';
revoke all on GUAYAQUIL.USUARIO_BD_CLIENTE from public, anon, authenticated;

insert into GUAYAQUIL.USUARIO_BD_CLIENTE (UBC_USUARIO, CLI_CEDULA, UBC_FECHA) values ('u_cliente', '1723614481', now())
    on conflict (UBC_USUARIO) do update set CLI_CEDULA = excluded.CLI_CEDULA;

create or replace function GUAYAQUIL.FN_CEDULA_USUARIO_BD (v_usuario text)
returns varchar language sql stable security definer set search_path = GUAYAQUIL, public as $$
  select CLI_CEDULA from GUAYAQUIL.USUARIO_BD_CLIENTE where UBC_USUARIO = lower(v_usuario);
$$;
revoke all on function GUAYAQUIL.FN_CEDULA_USUARIO_BD(text) from public, anon, authenticated;
grant execute on function GUAYAQUIL.FN_CEDULA_USUARIO_BD(text) to ROL_CLIENTE;

alter table GUAYAQUIL.PEDIDO         enable row level security;
alter table GUAYAQUIL.DETALLE_PEDIDO enable row level security;
alter table GUAYAQUIL.PAGO           enable row level security;
alter table GUAYAQUIL.DATO_FACTURA   enable row level security;

/* El personal y el link de Quito (que crea y cambia los pedidos de Mall del Sol) ven todo */
drop policy if exists POL_PEDIDO_PERSONAL on GUAYAQUIL.PEDIDO;
create policy POL_PEDIDO_PERSONAL on GUAYAQUIL.PEDIDO for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_FRAGMENTO_GUAYAQUIL
    using (true) with check (true);
drop policy if exists POL_DETALLE_PERSONAL on GUAYAQUIL.DETALLE_PEDIDO;
create policy POL_DETALLE_PERSONAL on GUAYAQUIL.DETALLE_PEDIDO for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_FRAGMENTO_GUAYAQUIL
    using (true) with check (true);
drop policy if exists POL_PAGO_PERSONAL on GUAYAQUIL.PAGO;
create policy POL_PAGO_PERSONAL on GUAYAQUIL.PAGO for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_FRAGMENTO_GUAYAQUIL
    using (true) with check (true);
drop policy if exists POL_FACTURA_PERSONAL on GUAYAQUIL.DATO_FACTURA;
create policy POL_FACTURA_PERSONAL on GUAYAQUIL.DATO_FACTURA for all
    to ROL_ADMINISTRADOR, ROL_ENCARGADO_SUCURSAL, ROL_FINANCIERO, ROL_GESTOR_INVENTARIO, ROL_FRAGMENTO_GUAYAQUIL
    using (true) with check (true);

drop policy if exists POL_PEDIDO_CLIENTE on GUAYAQUIL.PEDIDO;
create policy POL_PEDIDO_CLIENTE on GUAYAQUIL.PEDIDO for select to ROL_CLIENTE
    using (CLI_CEDULA = GUAYAQUIL.FN_CEDULA_USUARIO_BD(current_user));
drop policy if exists POL_DETALLE_CLIENTE on GUAYAQUIL.DETALLE_PEDIDO;
create policy POL_DETALLE_CLIENTE on GUAYAQUIL.DETALLE_PEDIDO for select to ROL_CLIENTE
    using (exists (select 1 from GUAYAQUIL.PEDIDO p where p.PED_NUMERO = DETALLE_PEDIDO.PED_NUMERO));
drop policy if exists POL_PAGO_CLIENTE on GUAYAQUIL.PAGO;
create policy POL_PAGO_CLIENTE on GUAYAQUIL.PAGO for select to ROL_CLIENTE
    using (exists (select 1 from GUAYAQUIL.PEDIDO p where p.PED_NUMERO = PAGO.PED_NUMERO));
drop policy if exists POL_FACTURA_CLIENTE on GUAYAQUIL.DATO_FACTURA;
create policy POL_FACTURA_CLIENTE on GUAYAQUIL.DATO_FACTURA for select to ROL_CLIENTE
    using (exists (select 1 from GUAYAQUIL.PEDIDO p where p.PED_NUMERO = DATO_FACTURA.PED_NUMERO));

grant select on GUAYAQUIL.PEDIDO, GUAYAQUIL.DETALLE_PEDIDO, GUAYAQUIL.PAGO, GUAYAQUIL.DATO_FACTURA to ROL_CLIENTE;

select tablename, policyname, roles, cmd
  from pg_policies where schemaname = 'guayaquil' order by tablename, policyname;
