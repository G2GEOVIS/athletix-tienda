/* ATHLETIX · Conexión con Supabase y traducción de las columnas de la base (CLI_, PRD_, PED_…) a la interfaz */
'use strict';

const Conexion = (() => {
  let sb = null;
  try {
    if (window.supabase && CONFIG.supabase.url && CONFIG.supabase.clave) {
      // La sesión vive solo mientras la tienda está abierta
      try { Object.keys(localStorage).filter((k) => /^sb-.*-auth-token/.test(k)).forEach((k) => localStorage.removeItem(k)); } catch (e) {}
      let almacen;
      try {
        sessionStorage.setItem('athletix-prueba', '1'); sessionStorage.removeItem('athletix-prueba');
        const canal = 'BroadcastChannel' in window ? new BroadcastChannel('athletix-sesion') : null;
        const preguntas = {};
        if (canal) {
          canal.onmessage = ({ data }) => {
            if (!data || !/^sb-.*-auth-token/.test(data.clave || '')) return;
            if (data.tipo === 'pedir') { const v = sessionStorage.getItem(data.clave); if (v) canal.postMessage({ tipo: 'dar', clave: data.clave, valor: v }); }
            else if (data.tipo === 'dar' || data.tipo === 'guardar') sessionStorage.setItem(data.clave, data.valor);
            else if (data.tipo === 'borrar') sessionStorage.removeItem(data.clave);
          };
        }
        almacen = {
          getItem(clave) {
            const v = sessionStorage.getItem(clave);
            if (v || !canal || !/^sb-.*-auth-token$/.test(clave)) return v;
            // Pestaña nueva: pregunta una sola vez a las otras pestañas abiertas si ya hay una sesión
            if (!preguntas[clave]) {
              canal.postMessage({ tipo: 'pedir', clave });
              preguntas[clave] = new Promise((ok) => setTimeout(ok, 250));
            }
            return preguntas[clave].then(() => sessionStorage.getItem(clave));
          },
          setItem(clave, valor) { sessionStorage.setItem(clave, valor); if (canal) canal.postMessage({ tipo: 'guardar', clave, valor }); },
          removeItem(clave) { sessionStorage.removeItem(clave); if (canal) canal.postMessage({ tipo: 'borrar', clave }); }
        };
      } catch (e) { almacen = undefined; }
      sb = window.supabase.createClient(CONFIG.supabase.url, CONFIG.supabase.clave, {
        auth: { persistSession: true, storage: almacen, autoRefreshToken: true, detectSessionInUrl: true, flowType: 'implicit' }
      });
    }
  } catch (e) { sb = null; }

  const disponible = () => !!sb;

  /* Traduce los errores técnicos a mensajes claros */
  function traducir(error) {
    const m = String((error && (error.message || error.error_description || error)) || '').toLowerCase();
    if (!navigator.onLine || m.includes('failed to fetch') || m.includes('network') || m.includes('tiempo de espera')) {
      return 'No hay conexión con la tienda. Revisa tu internet e inténtalo de nuevo.';
    }
    if (m.includes('invalid login credentials')) return 'Correo o contraseña incorrectos.';
    if (m.includes('email not confirmed')) return 'Todavía no confirmas tu correo. Revisa tu bandeja de entrada (y la carpeta de spam).';
    if (m.includes('user already registered') || m.includes('already been registered')) return 'Ya existe una cuenta con este correo. Inicia sesión.';
    if (m.includes('pk_cliente') || (m.includes('duplicate') && m.includes('cedula'))) return 'Ya existe una cuenta con esta cédula.';
    if (m.includes('ak_cliente_correo') || m.includes('ak_cliente_usuario')) return 'Ya existe una cuenta con este correo.';
    if (m.includes('ak_cliente_celular')) return 'Este celular ya está registrado en otra cuenta.';
    if (m.includes('cedula_valida') || m.includes('ckc_cli_cedula')) return 'La cédula no es válida.';
    if (m.includes('rate limit') || m.includes('too many') || m.includes('security purposes')) return 'Hiciste demasiados intentos seguidos. Espera un minuto y vuelve a intentarlo.';
    if (m.includes('password should be') || m.includes('weak')) return 'La contraseña es muy débil. Usa al menos 8 caracteres con letras y números.';
    if (m.includes('same password') || m.includes('should be different')) return 'La nueva contraseña debe ser diferente a la actual.';
    if (m.includes('jwt') || m.includes('not authenticated') || m.includes('inicia sesión') || m.includes('iniciar sesión')) return 'Tu sesión terminó. Vuelve a iniciar sesión.';
    if (m.includes('ak_metodo_pago_cliente')) return 'Ya tienes guardada esta tarjeta.';
    if (m.includes('ckc_prd_genero_categoria')) return 'El calzado debe ser de Hombre o de Mujer; tecnología y entrenamiento son Unisex (para todos).';
    if (m.includes('fk_producto_detallepedido') || (m.includes('foreign key') && m.includes('detalle_pedido'))) return 'Este producto ya tiene ventas registradas: no se puede borrar. Ocúltalo para que no se muestre en la tienda.';
    if (m.includes('pk_producto') && m.includes('duplicate')) return 'Ya existe un producto con ese código.';
    if (m.includes('row-level security') && m.includes('storage')) return 'Solo el administrador puede subir fotos.';
    if (m.includes('payload too large') || m.includes('exceeded the maximum')) return 'La foto pesa demasiado (máximo 3 MB).';
    if (m.includes('pk_resena')) return 'Ya dejaste una reseña de este producto. Puedes editarla.';
    if (m.includes('ak_producto_nombre')) return 'Ya existe un producto con ese nombre. Usa otro nombre.';
    if (m.includes('ak_cliente_correo_minusculas')) return 'Ya existe una cuenta con este correo.';
    if (m.includes('ckc_prd_codigo')) return 'El código debe tener de 2 a 10 letras minúsculas o números, sin espacios.';
    if (m.includes('ckc_prd_nombre')) return 'Escribe el nombre del producto (mínimo 3 caracteres).';
    if (m.includes('ckc_prd_descripcion')) return 'La descripción debe tener entre 20 y 600 caracteres.';
    if (m.includes('ckc_prd_precio_max')) return 'El precio debe ser menor a $100.000.';
    if (m.includes('ckc_pim_url')) return 'Cada foto necesita una dirección.';
    if (m.includes('ckc_res_comentario_max')) return 'Tu reseña puede tener hasta 1000 caracteres.';
    if (m.includes('ckc_res_estrellas')) return 'Elige de 1 a 5 estrellas.';
    if (m.includes('ckc_pta_cantidad')) return 'El stock debe ser un número entre 0 y 100000.';
    if (m.includes('ckc_cli_nombres') || m.includes('ckc_cli_apellidos')) return 'Escribe nombres y apellidos solo con letras.';
    if (m.includes('ckc_cli_celular')) return 'El número de celular no es válido.';
    // Mensajes propios de la base de datos (ya vienen en español)
    const propio = String((error && error.message) || '');
    // P0001 = mensaje escrito por las funciones de la tienda (raise exception)
    if (error && error.code === 'P0001' && propio) return propio;
    if (/^[A-ZÁÉÍÓÚ¿¡]/.test(propio) && /[áéíóúñ]|\b(el|la|de|para|debes|no)\b/i.test(propio)) return propio;
    return 'No pudimos completar la acción. Inténtalo de nuevo en unos segundos.';
  }

  /* Ejecuta una consulta con tiempo límite y errores traducidos */
  async function ejecutar(promesa) {
    if (!sb) return { error: 'La tienda no pudo conectarse con el servidor. Recarga la página.' };
    let temporizador;
    const limite = new Promise((_, rechazar) => { temporizador = setTimeout(() => rechazar(new Error('tiempo de espera')), CONFIG.tiempoEsperaMs); });
    try {
      const r = await Promise.race([promesa, limite]);
      if (r && r.error) return { error: traducir(r.error), tecnico: r.error };
      return { datos: r ? r.data : null };
    } catch (e) {
      return { error: traducir(e), tecnico: e };
    } finally {
      clearTimeout(temporizador);
    }
  }

  // Los enlaces de los correos (confirmar cuenta, recuperar clave) siempre regresan a la página de inicio
  const urlRegreso = () => location.origin + location.pathname.replace(/[^/]*$/, '') + 'index.html';

  /* ---------- Traducción entre la base (columnas CLI_, PRD_, PED_...) y la interfaz ---------- */
  const mapear = (r, fn) => (r.error || !r.datos ? r : { datos: Array.isArray(r.datos) ? r.datos.map(fn) : fn(r.datos) });
  const codigoPedido = (numero, fecha) => `AX-${new Date(fecha).getFullYear()}-${String(numero).padStart(5, '0')}`;
  const aCliente = (c) => ({ id: c.cli_usuario, cedula: c.cli_cedula, pais: c.cli_pais || 'Ecuador', tipoDocumento: c.cli_tipo_documento || 'Cédula', nombres: c.cli_nombres, apellidos: c.cli_apellidos, telefono: c.cli_celular, direccion: c.cli_direccion || '', correo: c.cli_correo, creado_en: c.cli_fecha_registro });
  const aTarjeta = (t) => ({ id: t.mtp_codigo, marca: t.mtp_marca, ultimos4: t.mtp_ultimos4, titular: t.mtp_titular, mes_vence: t.mtp_mes_vence, anio_vence: t.mtp_anio_vence });
  const CAMPOS_PEDIDO = 'ped_numero, ped_factura, ped_estado, ped_subtotal, ped_iva, ped_total, ped_fecha, ped_codigo_retiro, ped_hora_estimada, '
    + 'tienda(tie_nombre, tie_direccion, tie_horario, tie_ciudad), pago(pag_forma, pag_marca, pag_ultimos4, pag_monto, pag_fecha, pag_estado), '
    + 'detalle_pedido(prd_codigo, dpe_talla, dpe_cantidad, dpe_precio), dato_factura(dfa_tipo, dfa_identificacion, dfa_nombre, dfa_direccion, dfa_correo, dfa_telefono)';
  const textoDePago = (g) => (!g ? 'Sin registro de pago' : g.pag_forma === 'En tienda' ? `Efectivo en la tienda al retirar${g.pag_estado === 'Pendiente' ? ' (pendiente)' : ''}` : `Tarjeta ${g.pag_marca} •••• ${g.pag_ultimos4}`);
  const aPedido = (p) => {
    const g = Array.isArray(p.pago) ? p.pago[0] : p.pago;
    const c = p.cliente;
    return {
      id: p.ped_numero, factura: p.ped_factura || p.ped_numero, numero: codigoPedido(p.ped_numero, p.ped_fecha), estado: p.ped_estado,
      subtotal: p.ped_subtotal, iva: p.ped_iva, total: p.ped_total, creado_en: p.ped_fecha,
      codigoRetiro: p.ped_codigo_retiro, horaEstimada: p.ped_hora_estimada,
      tiendas: p.tienda ? { nombre: p.tienda.tie_nombre, direccion: p.tienda.tie_direccion, horario: p.tienda.tie_horario, ciudad: p.tienda.tie_ciudad } : null,
      pago: g ? { estado: g.pag_estado, fecha: g.pag_fecha, monto: g.pag_monto } : null,
      pagoTexto: textoDePago(g),
      cliente: c ? { id: c.cli_usuario, cedula: c.cli_cedula, nombres: c.cli_nombres, apellidos: c.cli_apellidos, telefono: c.cli_celular, direccion: c.cli_direccion || '', correo: c.cli_correo } : null,
      facturaA: (() => { const f = Array.isArray(p.dato_factura) ? p.dato_factura[0] : p.dato_factura; return f ? { tipo: f.dfa_tipo, identificacion: f.dfa_identificacion, nombre: f.dfa_nombre, direccion: f.dfa_direccion, correo: f.dfa_correo, telefono: f.dfa_telefono || '' } : null; })(),
      detalle_pedido: (p.detalle_pedido || []).map((d) => ({ producto_id: d.prd_codigo, talla: d.dpe_talla === 'U' ? null : d.dpe_talla, cantidad: d.dpe_cantidad, precio_unitario: d.dpe_precio }))
    };
  };
  const SLUG_CATEGORIA = { 1: 'calzado', 2: 'tecnologia', 3: 'entrenamiento' };
  const lineas = (t) => String(t || '').split('\n').map((x) => x.trim()).filter(Boolean);
  const aProducto = (p) => ({
    id: p.prd_codigo, codigo: p.prd_codigo, categoria: SLUG_CATEGORIA[p.cat_codigo] || 'entrenamiento', cat_codigo: p.cat_codigo,
    nombre: p.prd_nombre, descripcion: p.prd_descripcion, publico: p.prd_genero,
    precio: p.prd_precio, activo: p.prd_visible, usa_talla: p.prd_tiene_talla, etiqueta: p.prd_etiqueta || '',
    caracteristicas: lineas(p.prd_caracteristicas),
    ficha: lineas(p.prd_ficha).map((l) => { const i = l.indexOf(':'); return i > 0 ? [l.slice(0, i).trim(), l.slice(i + 1).trim()] : [l, '']; }),
    producto_tallas: (p.producto_talla || []).map((t) => ({ talla: t.pta_talla, stock: t.pta_cantidad })),
    imagenes: (p.producto_imagen || []).slice().sort((x, y) => x.pim_orden - y.pim_orden).map((i) => ({ orden: i.pim_orden, url: i.pim_url, descripcion: i.pim_descripcion }))
  });
  const aTienda = (t) => ({ id: t.tie_codigo, nombre: t.tie_nombre, direccion: t.tie_direccion, ciudad: t.tie_ciudad, horario: t.tie_horario, apertura: t.tie_apertura || '', cierre: t.tie_cierre || '' });
  const aResena = (r) => ({ id: r.prd_codigo, mia: !!r.es_mia, autor: r.autor, estrellas: r.res_estrellas, comentario: r.res_comentario, creado_en: r.res_fecha });

  return { sb, disponible, traducir, ejecutar, urlRegreso, mapear, codigoPedido, aCliente, aTarjeta, CAMPOS_PEDIDO, textoDePago, aPedido, SLUG_CATEGORIA, lineas, aProducto, aTienda, aResena };
})();
