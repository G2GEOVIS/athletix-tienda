/* ATHLETIX · Modelo de pedidos: crear el pedido, pagos, tiendas de retiro y Mis pedidos */
'use strict';

const PedidoModelo = (() => {
  const { sb, ejecutar, mapear, codigoPedido, CAMPOS_PEDIDO, aPedido } = Conexion;

  /* ---------- Pedidos ---------- */
  const pedidos = {
    // "clave" identifica el intento de pago
    async crear({ items, clave, tienda, tarjeta }) {
      const r = await ejecutar(sb.rpc('crear_pedido', { p_items: items, p_clave: clave, p_tienda: tienda, p_tarjeta: tarjeta }));
      if (r.error) return r;
      // La función devuelve una tabla (lista) con una sola fila
      const x = Array.isArray(r.datos) ? r.datos[0] : r.datos;
      if (!x || !x.ped_numero) return { error: 'No se pudo confirmar el pedido. Revisa "Mis pedidos" antes de intentar de nuevo.' };
      return { datos: { id: x.ped_numero, numero: x.ped_codigo, total: x.ped_total, codigoRetiro: x.ped_codigo_retiro, horaEstimada: x.ped_hora_estimada, factura: x.ped_factura || x.ped_numero } };
    },
    async nuevos() { const r = await ejecutar(sb.rpc('pedidos_nuevos')); return r.error ? 0 : Number(r.datos) || 0; },
    async mios() {
      const r = await ejecutar(sb.from('pedido').select(CAMPOS_PEDIDO).order('ped_fecha', { ascending: false }));
      return mapear(r, aPedido);
    },
    /* Un pedido con todos sus datos (confirmación y orden de pedido) */
    async uno(numero) {
      const r = await ejecutar(sb.from('pedido').select(CAMPOS_PEDIDO + ', cliente(cli_usuario, cli_cedula, cli_nombres, cli_apellidos, cli_celular, cli_direccion, cli_correo)').eq('ped_numero', numero).maybeSingle());
      return mapear(r, aPedido);
    },
    /* Verifica en la base si el cliente compró este producto (cualquier pedido que no esté cancelado) */
    async compro(codigo) {
      const r = await ejecutar(sb.from('detalle_pedido').select('ped_numero, pedido!inner(ped_estado, ped_fecha)')
        .eq('prd_codigo', codigo).neq('pedido.ped_estado', 'Cancelado').order('ped_numero', { ascending: false }).limit(1));
      if (r.error) return r;
      const f = r.datos[0];
      return { datos: f ? codigoPedido(f.ped_numero, f.pedido.ped_fecha) : null };
    },
    async todos() {
      return mapear(await ejecutar(sb.rpc('pedidos_admin')), (p) => ({
        id: p.ped_numero, numero: p.ped_codigo, estado: p.ped_estado, total: p.ped_total, creado_en: p.ped_fecha,
        cliente: p.cliente, correo: p.cli_correo, telefono: p.cli_celular, cedula: p.cli_cedula, tienda: p.tie_nombre, horario: p.tie_horario, productos: p.productos,
        codigoRetiro: p.ped_codigo_retiro, horaEstimada: p.ped_hora_estimada, pagoTexto: p.pago || ''
      }));
    },
    /* Productos de varios pedidos a la vez (para ver sus fotos en el panel del administrador) */
    async detalles(numeros) {
      if (!numeros.length) return { datos: {} };
      const r = await ejecutar(sb.from('detalle_pedido').select('ped_numero, prd_codigo, dpe_talla, dpe_cantidad, dpe_precio').in('ped_numero', numeros));
      if (r.error) return r;
      const porPedido = {};
      (r.datos || []).forEach((d) => { (porPedido[d.ped_numero] = porPedido[d.ped_numero] || []).push({ producto_id: d.prd_codigo, talla: d.dpe_talla === 'U' ? null : d.dpe_talla, cantidad: d.dpe_cantidad, precio_unitario: Number(d.dpe_precio) }); });
      return { datos: porPedido };
    },
    cambiarEstado(numero, estado) { return ejecutar(sb.rpc('cambiar_estado_pedido', { p_numero: numero, p_estado: estado })); },
    // Factura a nombre de otra persona o empresa (tabla DATO_FACTURA); la base revisa cada dato otra vez
    guardarFactura(numero, f) {
      return ejecutar(sb.rpc('guardar_dato_factura', { p_numero: numero, p_tipo: f.tipo, p_identificacion: f.identificacion, p_nombre: f.nombre,
        p_direccion: f.direccion, p_correo: f.correo, p_telefono: f.telefono || '' }));
    }
  };

  return pedidos;
})();
