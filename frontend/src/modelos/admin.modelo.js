/* ATHLETIX · Modelo del administrador: pedidos, productos, stock y pagos */
'use strict';

const AdminModelo = (() => {
  const { sb, ejecutar, mapear, codigoPedido } = Conexion;

  /* ---------- Administrador: productos y pagos ---------- */
    const admin = {
    /* Stock de cada talla (suma de las 3 bodegas) y los últimos movimientos del KARDEX (lo llena un disparador) */
    async stock() {
      const r = await ejecutar(sb.rpc('admin_stock'));
      if (r.error) return r;
      const d = r.datos || {};
      return {
        datos: {
          tallas: (d.tallas || []).map((t) => ({ producto: t.prd_codigo, talla: t.pta_talla === 'U' ? null : t.pta_talla, cantidad: t.pta_cantidad, bodegas: t.bodegas || {} })),
          movimientos: (d.movimientos || []).map((m) => ({
            id: m.mst_codigo, producto: m.prd_codigo, talla: m.pta_talla === 'U' ? null : m.pta_talla, motivo: m.mst_motivo, bodega: m.mst_bodega, cantidad: m.mst_cantidad,
            antes: m.mst_stock_anterior, despues: m.mst_stock_nuevo, fecha: m.mst_fecha,
            pedido: m.ped_numero ? { id: m.ped_numero, numero: codigoPedido(m.ped_numero, m.pedido ? m.pedido.ped_fecha : m.mst_fecha) } : null
          }))
        }
      };
    },
    activar(codigo, activo) { return ejecutar(sb.rpc('admin_activar', { p_codigo: codigo, p_activo: activo })); },
    borrarProducto(codigo) { return ejecutar(sb.rpc('admin_borrar_producto', { p_codigo: codigo })); },
    /* Crea o actualiza el producto con sus tallas, stock y fotos (PROD del servidor Quito) */
    guardarProducto(d, nuevo) {
      return ejecutar(sb.rpc('admin_guardar_producto', { p: {
        codigo: d.codigo, categoria: d.categoria, nombre: d.nombre, descripcion: d.descripcion, publico: d.publico, precio: d.precio,
        usaTalla: d.usaTalla, activo: d.activo, etiqueta: d.etiqueta || '', caracteristicas: d.caracteristicas || '', ficha: d.ficha || '',
        tallas: d.tallas.map((t) => ({ talla: t.talla, stock: t.stock })),
        fotos: d.fotos.slice(0, 6).map((f) => ({ url: f.url, descripcion: (f.descripcion || '').slice(0, 80) }))
      }, p_nuevo: !!nuevo }));
    },
    async subirFoto(archivo, codigo) {
      if (!sb) return { error: 'La tienda no pudo conectarse con el servidor.' };
      const ext = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' }[archivo.type] || 'jpg';
      const ruta = `${codigo}/${Date.now()}.${ext}`;
      const r = await ejecutar(sb.storage.from('productos').upload(ruta, archivo, { contentType: archivo.type, upsert: false }));
      if (r.error) return r;
      return { datos: sb.storage.from('productos').getPublicUrl(ruta).data.publicUrl };
    },
    /* Dashboard: lo arma la función admin_reportes con el DWH (servidor Guayaquil, por el link LK_DWH) */
    reportes(tienda) { return ejecutar(sb.rpc('admin_reportes', tienda ? { p_tienda: tienda } : {})); },
    /* Entra mercadería a la bodega de una tienda (AJUSTE ENTRADA en el kardex de su servidor) */
    agregarStock(codigo, talla, tienda, cantidad) { return ejecutar(sb.rpc('admin_agregar_stock', { p_codigo: codigo, p_talla: talla, p_tienda: tienda, p_cantidad: cantidad })); },
    /* Equipo: roles del personal (tabla EMPLEADO) */
    equipo() { return ejecutar(sb.rpc('admin_equipo')); },
    clientes() { return ejecutar(sb.rpc('admin_clientes')); },
    asignarRol(correo, rol, tienda) { return ejecutar(sb.rpc('admin_asignar_rol', { p_correo: correo, p_rol: rol, p_tienda: tienda || null })); },
    quitarRol(usuario) { return ejecutar(sb.rpc('admin_quitar_rol', { p_usuario: usuario })); },
    async pagos() {
      const r = await ejecutar(sb.rpc('admin_pagos'));
      return mapear(r, (g) => ({
        codigo: g.pag_codigo, pedido: g.ped_numero, numeroPedido: codigoPedido(g.ped_numero, g.pedido ? g.pedido.ped_fecha : g.pag_fecha),
        cliente: g.pedido && g.pedido.cliente ? `${g.pedido.cliente.cli_nombres} ${g.pedido.cliente.cli_apellidos}` : '',
        detalle: g.pag_forma === 'En tienda' ? 'Efectivo en la tienda al retirar' : `${g.pag_marca} •••• ${g.pag_ultimos4}`,
        monto: g.pag_monto, fecha: g.pag_fecha, estado: g.pag_estado
      }));
    }
  };

  return admin;
})();
