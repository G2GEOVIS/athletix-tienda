/* ATHLETIX · Modelo del administrador: pedidos, productos, stock y pagos */
'use strict';

const AdminModelo = (() => {
  const { sb, ejecutar, mapear, codigoPedido } = Conexion;

  /* ---------- Administrador: productos y pagos ---------- */
  const CATEGORIA_CODIGO = { calzado: 1, tecnologia: 2, entrenamiento: 3 };
  const admin = {
    /* Stock actual de cada talla y los últimos movimientos (tabla MOVIMIENTO_STOCK, la llena un trigger de la base) */
    async stock() {
      const [rt, rm] = await Promise.all([
        ejecutar(sb.from('producto_talla').select('prd_codigo, pta_talla, pta_cantidad')),
        ejecutar(sb.from('movimiento_stock').select('mst_codigo, prd_codigo, pta_talla, mst_motivo, mst_cantidad, mst_stock_anterior, mst_stock_nuevo, ped_numero, mst_fecha, pedido(ped_fecha)').order('mst_codigo', { ascending: false }).limit(400))
      ]);
      if (rt.error) return rt;
      return {
        datos: {
          tallas: (rt.datos || []).map((t) => ({ producto: t.prd_codigo, talla: t.pta_talla === 'U' ? null : t.pta_talla, cantidad: t.pta_cantidad })),
          movimientos: rm.error ? null : (rm.datos || []).map((m) => ({
            id: m.mst_codigo, producto: m.prd_codigo, talla: m.pta_talla === 'U' ? null : m.pta_talla, motivo: m.mst_motivo, cantidad: m.mst_cantidad,
            antes: m.mst_stock_anterior, despues: m.mst_stock_nuevo, fecha: m.mst_fecha,
            pedido: m.ped_numero ? { id: m.ped_numero, numero: codigoPedido(m.ped_numero, m.pedido ? m.pedido.ped_fecha : m.mst_fecha) } : null
          }))
        }
      };
    },
    activar(codigo, activo) { return ejecutar(sb.from('producto').update({ prd_visible: activo }).eq('prd_codigo', codigo)); },
    async borrarProducto(codigo) {
      const r = await ejecutar(sb.from('producto').delete().eq('prd_codigo', codigo).select('prd_codigo'));
      if (r.error) return r;
      return r.datos && r.datos.length ? r : { error: 'No se pudo borrar el producto.' };
    },
    /* Crea o actualiza el producto con sus tallas y fotos */
    async guardarProducto(d, nuevo) {
      const fila = {
        prd_codigo: d.codigo, cat_codigo: CATEGORIA_CODIGO[d.categoria], prd_nombre: d.nombre, prd_descripcion: d.descripcion,
        prd_genero: d.publico, prd_precio: d.precio, prd_tiene_talla: d.usaTalla, prd_visible: d.activo,
        prd_etiqueta: d.etiqueta || null, prd_caracteristicas: d.caracteristicas || null, prd_ficha: d.ficha || null
      };
      const rp = nuevo ? await ejecutar(sb.from('producto').insert(fila)) : await ejecutar(sb.from('producto').update(fila).eq('prd_codigo', d.codigo));
      if (rp.error) return rp;
      // Tallas: se guardan las nuevas y se quitan las que ya no están
      const rt = await ejecutar(sb.from('producto_talla').upsert(d.tallas.map((t) => ({ prd_codigo: d.codigo, pta_talla: t.talla, pta_cantidad: t.stock }))));
      if (rt.error) return rt;
      const nombres = d.tallas.map((t) => t.talla);
      const rq = await ejecutar(sb.from('producto_talla').delete().eq('prd_codigo', d.codigo).not('pta_talla', 'in', `(${nombres.map((n) => `"${n.replace(/"/g, '')}"`).join(',')})`));
      if (rq.error) return rq;
      // Fotos: se reemplazan en el orden del formulario
      const rb = await ejecutar(sb.from('producto_imagen').delete().eq('prd_codigo', d.codigo));
      if (rb.error) return rb;
      if (d.fotos.length) {
        const ri = await ejecutar(sb.from('producto_imagen').insert(d.fotos.slice(0, 6).map((f, i) => ({ prd_codigo: d.codigo, pim_orden: i + 1, pim_url: f.url, pim_descripcion: f.descripcion.slice(0, 80) }))));
        if (ri.error) return ri;
      }
      return { datos: true };
    },
    async subirFoto(archivo, codigo) {
      if (!sb) return { error: 'La tienda no pudo conectarse con el servidor.' };
      const ext = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' }[archivo.type] || 'jpg';
      const ruta = `${codigo}/${Date.now()}.${ext}`;
      const r = await ejecutar(sb.storage.from('productos').upload(ruta, archivo, { contentType: archivo.type, upsert: false }));
      if (r.error) return r;
      return { datos: sb.storage.from('productos').getPublicUrl(ruta).data.publicUrl };
    },
    async pagos() {
      const r = await ejecutar(sb.from('pago')
        .select('pag_codigo, ped_numero, pag_forma, pag_marca, pag_ultimos4, pag_monto, pag_fecha, pag_estado, pedido(ped_fecha, cliente(cli_nombres, cli_apellidos))')
        .order('pag_fecha', { ascending: false }).limit(500));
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
