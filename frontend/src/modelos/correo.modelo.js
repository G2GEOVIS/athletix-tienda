/* ATHLETIX · Modelo de correos: aviso de compra y de estado del pedido (Gmail de la tienda y EmailJS) */
'use strict';

const CorreoModelo = (() => {
  const { sb, ejecutar } = Conexion;

  /* ---------- Correos (EmailJS) ---------- */
  // EmailJS solo es el respaldo si falla el correo por Gmail
  let cargandoEmailjs = null;
  const cargarEmailjs = () => {
    if (window.emailjs) return Promise.resolve(window.emailjs);
    if (!cargandoEmailjs) {
      cargandoEmailjs = new Promise((ok, mal) => {
        const s = document.createElement('script');
        s.src = 'js/vendor/emailjs.min.js';
        s.onload = () => ok(window.emailjs);
        s.onerror = () => { cargandoEmailjs = null; mal(new Error('No se pudo cargar EmailJS.')); };
        document.head.appendChild(s);
      });
    }
    return cargandoEmailjs;
  };
  const enviar = async (plantilla, datos) => {
    if (!(CONFIG.emailjs.servicio && plantilla && CONFIG.emailjs.clavePublica)) return { error: 'El envío de correos no está configurado.' };
    try {
      await cargarEmailjs();
      await window.emailjs.send(CONFIG.emailjs.servicio, plantilla, datos, { publicKey: CONFIG.emailjs.clavePublica });
      return { datos: true };
    } catch (e) {
      return { error: 'No se pudo enviar el correo' + (e && e.text ? ` (${e.text})` : '') + '.' };
    }
  };
  /* ---------- Partes comunes de los correos al cliente ---------- */
  const BASE = () => location.origin + location.pathname.replace(/[^/]*$/, '');
  const enlaceOrden = (id) => `${BASE()}orden.html?pedido=${id}`;
  const h = (t) => String(t ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const plata = (n) => '$' + Number(n || 0).toFixed(2);
  const absoluta = (src) => { try { return new URL(src, BASE()).href; } catch (e) { return ''; } };
  const horaCorta = (iso) => (iso ? new Date(iso).toLocaleTimeString('es-EC', { hour: '2-digit', minute: '2-digit' }) : '');
  const CORREO_TIENDA = 'geovannymorocho621@gmail.com';
  const VERDE = '#0F766E', NARANJA = '#F97316', GRIS = '#DDE3EA', SUAVE = '#45556B';

  // Barra de avance del pedido (como en las tiendas en línea)
  const progreso = (paso) => {
    const pasos = ['Recibido', 'Preparando', 'Listo para retirar', 'Retirado'];
    return `<table role="presentation" cellpadding="0" cellspacing="0" style="width:100%;margin:4px 0 20px;table-layout:fixed"><tr>${pasos.map((t, i) => {
      const n = i + 1; const color = n < paso ? VERDE : n === paso ? NARANJA : GRIS;
      return `<td style="padding:0 3px;text-align:center;vertical-align:top"><div style="height:6px;border-radius:3px;background:${color}"></div><div style="margin-top:6px;font-size:11px;line-height:1.3;color:${n <= paso ? '#1E293B' : SUAVE};font-weight:${n === paso ? 'bold' : 'normal'}">${n < paso ? '✓ ' : ''}${t}</div></td>`;
    }).join('')}</tr></table>`;
  };

  // Detalle con foto de cada producto y totales
  const tablaDetalle = (items, t) => {
    const celda = `padding:10px 6px;border-bottom:1px solid ${GRIS};vertical-align:middle;`;
    const filas = items.map((it) => `<tr>
      <td style="${celda}width:60px">${it.foto ? `<img src="${it.foto}" alt="" width="56" height="56" style="display:block;width:56px;height:56px;object-fit:cover;border-radius:6px;background:#F3F5F7">` : ''}</td>
      <td style="${celda}font-size:14px"><b>${h(it.nombre)}</b><br><span style="color:${SUAVE};font-size:13px">${it.talla ? `Talla ${h(it.talla)} · ` : ''}${it.cantidad} × ${plata(it.precio * (1 + CONFIG.iva))} con IVA</span></td>
      <td style="${celda}text-align:right;font-size:14px;white-space:nowrap">${plata(it.precio * (1 + CONFIG.iva) * it.cantidad)}</td></tr>`).join('');
    return `<table role="presentation" cellpadding="0" cellspacing="0" style="width:100%;border-collapse:collapse;color:#1E293B">${filas}
      <tr><td></td><td style="padding:8px 6px 2px;text-align:right;font-size:14px">Subtotal sin IVA</td><td style="padding:8px 6px 2px;text-align:right;font-size:14px">${plata(t.subtotal)}</td></tr>
      <tr><td></td><td style="padding:2px 6px;text-align:right;font-size:14px">IVA 15 %</td><td style="padding:2px 6px;text-align:right;font-size:14px">${plata(t.iva)}</td></tr>
      <tr><td></td><td style="padding:2px 6px;text-align:right;font-size:14px">Retiro en tienda</td><td style="padding:2px 6px;text-align:right;font-size:14px;color:${VERDE}">Gratis</td></tr>
      <tr><td></td><td style="padding:8px 6px;text-align:right;font-size:17px;font-weight:bold">${t.pendiente ? 'Total a pagar en la tienda' : 'Total pagado'}</td><td style="padding:8px 6px;text-align:right;font-size:17px;font-weight:bold">${plata(t.total)}</td></tr></table>`;
  };

  // Datos del retiro
  const cajaRetiro = ({ numero, codigo, tienda, nota = '' }) => {
    return `<div style="margin:20px 0;padding:16px;background:#E6F4F2;border-left:4px solid ${VERDE};border-radius:6px;line-height:1.6;font-size:14px">
      <div style="font-size:15px;font-weight:bold;margin-bottom:6px">📍 Retiro en local físico</div>
      <b>${h(tienda.nombre)}</b>${tienda.direccion ? `<br>${h(tienda.direccion)}${tienda.ciudad ? `, ${h(tienda.ciudad)}` : ''}` : ''}
      ${tienda.horario ? `<br><b>Horario:</b> ${h(tienda.horario)}` : ''}
      <br><b>Número de pedido:</b> ${h(numero)}
      ${codigo ? `<br><b>Código de retiro:</b> <span style="font-size:20px;font-weight:bold;letter-spacing:3px;color:#0B1F3A">${h(codigo)}</span>` : ''}
      ${nota ? `<br>${nota}` : ''}
    </div>`;
  };
  const queLlevar = () => `<div style="margin:0 0 18px;font-size:14px;line-height:1.7"><b>Para retirar trae:</b><br>
    ✔ Tu <b>cédula o pasaporte</b> (el pedido está a tu nombre)<br>✔ Tu <b>número de pedido</b> o el <b>código de retiro</b> (puedes mostrar este correo)<br>✔ Revisa tus productos en el mostrador antes de irte</div>`;
  const ayuda = () => `<p style="margin:18px 0 0;font-size:13px;color:${SUAVE};line-height:1.5">¿Tienes dudas? Responde a este correo, escríbenos a <a href="mailto:${CORREO_TIENDA}" style="color:${VERDE}">${CORREO_TIENDA}</a> o visita nuestra <a href="${BASE()}ayuda.html" style="color:${VERDE}">sección de Ayuda</a>.</p>`;
  const botonHtml = ([texto, url], principal = true) => `<table role="presentation" cellpadding="0" cellspacing="0" style="margin:8px 8px 8px 0;display:inline-table"><tr><td style="background:${principal ? VERDE : '#ffffff'};border:2px solid ${VERDE};border-radius:6px"><a href="${url}" style="display:inline-block;color:${principal ? '#ffffff' : VERDE};text-decoration:none;padding:10px 20px;font-weight:bold;font-size:15px">${h(texto)}</a></td></tr></table>`;

  const plantillaCorreo = ({ nombre, titulo, parrafo, paso = 0, cuerpo = '', boton, boton2, pie = '', conAyuda = true }) => `<div style="background:#F3F5F7;padding:24px 12px;font-family:Arial,Helvetica,sans-serif;color:#1E293B">
<div style="max-width:620px;margin:0 auto;background:#ffffff;border-radius:10px;overflow:hidden;border:1px solid ${GRIS}">
  <div style="background:#0B1F3A;padding:20px 24px;color:#ffffff"><div style="font-size:24px;font-weight:bold;font-style:italic">ATHLETIX</div><div style="font-size:13px;opacity:.85">Tienda deportiva en línea</div></div>
  <div style="padding:24px">
    ${titulo ? `<h1 style="margin:0 0 14px;font-size:22px;line-height:1.3;color:#0B1F3A">${titulo}</h1>` : ''}
    ${paso ? progreso(paso) : ''}
    <p style="margin:0 0 12px;font-size:16px">Hola ${h(nombre)},</p>
    <p style="margin:0 0 16px;line-height:1.55">${parrafo}</p>
    ${cuerpo}
    ${boton ? `<div style="margin:6px 0 0">${botonHtml(boton)}${boton2 ? botonHtml(boton2, false) : ''}</div>
    <p style="margin:10px 0 0;font-size:12px;color:${SUAVE}">Si el botón no abre, copia este enlace en tu navegador: <a href="${boton[1]}" style="color:${VERDE}">${boton[1]}</a></p>` : ''}
    ${conAyuda ? ayuda() : ''}
  </div>
  <div style="padding:14px 24px;background:#F3F5F7;font-size:12px;color:${SUAVE};line-height:1.5">${pie || 'Te escribimos porque hiciste un pedido en ATHLETIX.'} Pago simulado, sin cobro real.</div>
</div></div>`;

  // Datos del pedido para los correos
  async function datosPedidoCorreo(numero) {
    const vacio = { items: [], tienda: {}, subtotal: 0, iva: 0, total: 0, horaEstimada: '' };
    if (!sb) return vacio;
    const [rp, rd] = await Promise.all([
      ejecutar(sb.from('pedido').select('ped_subtotal, ped_iva, ped_total, ped_hora_estimada, tienda(tie_nombre, tie_direccion, tie_ciudad, tie_horario), pago(pag_forma, pag_estado)').eq('ped_numero', numero).maybeSingle()),
      ejecutar(sb.from('detalle_pedido').select('prd_codigo, dpe_talla, dpe_cantidad, dpe_precio').eq('ped_numero', numero))
    ]);
    const p = rp.datos || {}; const t = p.tienda || {}; const g = Array.isArray(p.pago) ? p.pago[0] : p.pago;
    return {
      pendiente: !!(g && g.pag_forma === 'En tienda' && g.pag_estado === 'Pendiente'),
      subtotal: p.ped_subtotal, iva: p.ped_iva, total: p.ped_total, horaEstimada: p.ped_hora_estimada,
      tienda: { nombre: t.tie_nombre || '', direccion: t.tie_direccion || '', ciudad: t.tie_ciudad || '', horario: t.tie_horario || '' },
      items: (rd.datos || []).map((d) => {
        const pr = typeof productoPorDbId === 'function' ? productoPorDbId(d.prd_codigo) : null;
        return { id: pr ? pr.id : d.prd_codigo, nombre: pr ? pr.nombre : d.prd_codigo, foto: pr ? absoluta(fotoCorreo(img(pr))) : '', talla: d.dpe_talla === 'U' ? '' : d.dpe_talla, cantidad: d.dpe_cantidad, precio: Number(d.dpe_precio) };
      })
    };
  }
  // Envía por el Gmail de la tienda (función de Supabase)
  async function porGmail(cuerpo) {
    if (!sb) return null;
    try {
      const { data, error } = await Promise.race([
        sb.functions.invoke('correo-compra', { body: cuerpo }),
        new Promise((ok) => setTimeout(() => ok({ error: 'tiempo' }), 12000))
      ]);
      return !error && data && data.ok ? { datos: true } : null;
    } catch (e) { return null; }
  }
  // Tabla sencilla para el correo de respaldo de EmailJS
  const detalleRespaldo = (items, t) => tablaDetalle(items.map((x) => ({ ...x, foto: '' })), t);

  const correo = {
    configurado() { return !!(CONFIG.emailjs.servicio && CONFIG.emailjs.plantillaCliente && CONFIG.emailjs.clavePublica); },
    /* Al cliente, apenas paga */
    async compraConfirmada(p) {
      const enlace = enlaceOrden(p.id);
      const d = await datosPedidoCorreo(p.id);
      const items = (p.items || []).map((it) => { const pr = typeof productoPorDbId === 'function' ? productoPorDbId(it.codigo) : null; return { ...it, foto: pr ? absoluta(fotoCorreo(img(pr))) : '' }; });
      const totales = { subtotal: p.subtotal, iva: p.iva, total: p.total, pendiente: !!p.enTienda };
      const tienda = d.tienda.nombre ? d.tienda : { nombre: p.tienda, horario: p.horario };
      const listo = d.horaEstimada ? ` aprox. a las ${horaCorta(d.horaEstimada)}` : '';
      const asunto = `Pedido ${p.numero} confirmado · código de retiro ${p.codigo}`;
      const html = plantillaCorreo({
        nombre: p.nombre, titulo: '¡Gracias por tu compra! 🎉', paso: 1,
        parrafo: p.enTienda ? `Recibimos tu pedido <b>${h(p.numero)}</b> y ya reservamos tus productos. <b>Pagas ${plata(p.total)} en efectivo en la caja de la tienda</b> cuando lo retires. Este es el detalle:` : `Recibimos tu pedido <b>${h(p.numero)}</b> y tu pago con ${h(p.pagoTexto)} fue aprobado. Este es el detalle:`,
        cuerpo: `${tablaDetalle(items, totales)}
          ${cajaRetiro({ numero: p.numero, codigo: p.codigo, tienda, nota: `Estará listo${listo || ` ${h(ENTREGA.retiro)}`}. Te avisaremos por correo.` })}
          <div style="margin:0 0 18px;font-size:14px;line-height:1.7"><b>¿Qué sigue?</b><br>1. Preparamos tus productos.<br>2. Te escribimos cuando esté <b>listo para retirar</b>.<br>3. Vas a la tienda con tu cédula y tu número de pedido.</div>
          <p style="margin:0 0 16px;font-size:14px">📄 Adjuntamos tu <b>factura en PDF</b> (N.º ${h(p.numeroFactura)}).</p>`,
        boton: ['Ver mi orden de pedido', enlace], boton2: ['Mis pedidos', `${BASE()}pedidos.html`]
      });
      const r = await porGmail({ tipo: 'compra', pedido: p.id, asunto, html, pdf: p.factura || '', archivo: `Factura-${p.numeroFactura}.pdf` });
      if (r) return r;
      return enviar(CONFIG.emailjs.plantillaCliente, {
        to_email: p.correo, nombre: p.nombre, numero: p.numero, tienda: p.tienda, horario: p.horario, total: Number(p.total).toFixed(2),
        asunto, enlace,
        mensaje: `Gracias por tu compra. ${p.enTienda ? `Pagas $${Number(p.total).toFixed(2)} en efectivo en la tienda al retirar.` : `Tu pago con ${p.pagoTexto} fue aprobado.`} Retira tu pedido en ${p.tienda} con tu cédula y tu número de pedido ${p.numero} (código de retiro ${p.codigo}). Descarga tu factura en PDF desde tu orden de pedido.`,
        detalle_html: detalleRespaldo(items, totales)
      });
    },
    /* Al cliente, cada vez que el administrador cambia el estado de su pedido (desde el Gmail de la tienda) */
    async pedidoActualizado(p, estadoNuevo) {
      const enlace = enlaceOrden(p.id);
      const nombre = String(p.cliente || '').split(' ')[0];
      const d = await datosPedidoCorreo(p.id);
      const tienda = d.tienda.nombre ? d.tienda : { nombre: p.tienda, horario: p.horario };
      let asunto, html, texto, detalle = '';
      if (estadoNuevo === 'Preparando') {
        const hora = horaCorta(d.horaEstimada || p.horaEstimada);
        asunto = `Estamos preparando tu pedido ${p.numero}`;
        texto = `Ya empezamos a preparar tu pedido ${p.numero}${hora ? `; estará listo aprox. a las ${hora}` : ''}. Te avisaremos cuando puedas retirarlo.`;
        html = plantillaCorreo({
          nombre, titulo: 'Estamos preparando tu pedido 📦', paso: 2,
          parrafo: `Nuestro equipo ya está alistando tu pedido <b>${h(p.numero)}</b> en <b>${h(tienda.nombre)}</b>.`,
          cuerpo: `<div style="margin:0 0 18px;padding:14px 16px;background:#FFF7ED;border-left:4px solid ${NARANJA};border-radius:6px;font-size:14px;line-height:1.6">⏱️ ${hora ? `Estará listo aproximadamente a las <b>${hora}</b>.` : `Estará listo ${h(ENTREGA.retiro)}.`}<br>No necesitas hacer nada: te enviaremos otro correo cuando puedas retirarlo.</div>`,
          boton: ['Ver mi pedido', enlace]
        });
      } else if (estadoNuevo === 'Listo') {
        asunto = `Tu pedido ${p.numero} está listo para retirar`;
        texto = `Tu pedido ${p.numero} ya está listo. Retíralo en ${tienda.nombre} presentando tu cédula y tu número de pedido.`;
        detalle = d.items.length ? tablaDetalle(d.items, d) : '';
        html = plantillaCorreo({
          nombre, titulo: '¡Tu pedido está listo para retirar! ✅', paso: 3,
          parrafo: `Tu pedido <b>${h(p.numero)}</b> ya te espera en la tienda. Esto es lo que vas a retirar:`,
          cuerpo: `${detalle}${cajaRetiro({ numero: p.numero, codigo: p.codigoRetiro, tienda, nota: d.pendiente ? `💵 <b>Recuerda:</b> pagas ${plata(d.total)} en efectivo en la caja al retirar.` : '' })}${queLlevar()}`,
          boton: ['Ver mi orden de pedido', enlace]
        });
      } else if (estadoNuevo === 'Retirado') {
        asunto = `Gracias por retirar tu pedido ${p.numero} · cuéntanos qué te pareció`;
        texto = `Registramos el retiro de tu pedido ${p.numero}. ¡Gracias por comprar en ATHLETIX! Cuéntanos qué te pareció.`;
        const vistos = new Set(); const productos = d.items.filter((x) => !vistos.has(x.id) && vistos.add(x.id));
        const resenas = productos.length ? `<p style="margin:0 0 10px;font-weight:bold">⭐ ¿Qué te pareció? Califica tu compra:</p>${productos.map((x) => `<table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 10px;width:100%;border:1px solid ${GRIS};border-radius:8px"><tr>
            <td style="padding:8px;width:56px">${x.foto ? `<img src="${x.foto}" alt="" width="48" height="48" style="display:block;width:48px;height:48px;object-fit:cover;border-radius:6px">` : ''}</td>
            <td style="padding:8px;font-size:14px"><b>${h(x.nombre)}</b></td>
            <td style="padding:8px 12px;text-align:right"><a href="${BASE()}producto.html?id=${encodeURIComponent(x.id)}&resenar=1" style="display:inline-block;background:${NARANJA};color:#ffffff;text-decoration:none;padding:9px 14px;border-radius:6px;font-weight:bold;font-size:14px;white-space:nowrap">★ Dejar reseña</a></td></tr></table>`).join('')}
            <p style="margin:4px 0 18px;font-size:13px;color:${SUAVE}">Tu reseña aparece con la marca «Compra verificada» y ayuda a otros clientes a elegir.</p>` : '';
        html = plantillaCorreo({
          nombre, titulo: '¡Gracias por retirar tu pedido! 🙌', paso: 5,
          parrafo: `Registramos el retiro de tu pedido <b>${h(p.numero)}</b> en <b>${h(tienda.nombre)}</b>. ¡Esperamos que disfrutes tus productos!`,
          cuerpo: `${resenas}<p style="margin:0 0 16px;font-size:14px">📄 Tu factura sigue disponible en tu orden de pedido, por si la necesitas.</p>`,
          boton: productos.length ? ['Seguir comprando', `${BASE()}productos.html`] : ['Dejar mi reseña', `${BASE()}pedidos.html`],
          boton2: ['Ver mi orden de pedido', enlace]
        });
      } else if (estadoNuevo === 'Cancelado') {
        asunto = `Tu pedido ${p.numero} fue cancelado`;
        texto = `Tu pedido ${p.numero} fue cancelado y el pago simulado quedó anulado: no se realizó ningún cobro.`;
        html = plantillaCorreo({
          nombre, titulo: 'Tu pedido fue cancelado',
          parrafo: `Tu pedido <b>${h(p.numero)}</b> fue cancelado.`,
          cuerpo: `<div style="margin:0 0 18px;padding:14px 16px;background:#F3F5F7;border-left:4px solid ${SUAVE};border-radius:6px;font-size:14px;line-height:1.6">💳 El pago quedó <b>anulado</b>: no se realizó ningún cobro a tu tarjeta.<br>📦 Los productos volvieron a estar disponibles en la tienda, por si quieres pedirlos de nuevo.</div>`,
          boton: ['Volver a la tienda', `${BASE()}productos.html`], boton2: ['Ir a Ayuda', `${BASE()}ayuda.html`]
        });
      } else return {};
      const r = await porGmail({ tipo: 'estado', pedido: p.id, asunto, html });
      if (r) return r;
      return enviar(CONFIG.emailjs.plantillaCliente, {
        to_email: p.correo, nombre: p.cliente, numero: p.numero, total: Number(p.total).toFixed(2), tienda: p.tienda, horario: p.horario,
        asunto, mensaje: texto, enlace, detalle_html: detalle ? detalleRespaldo(d.items, d) : ''
      }).then((x) => (x.error ? { error: x.error + ' El estado sí se guardó.' } : x));
    },
    /* Al administrador (Gmail de la tienda), cada vez que un cliente hace un pedido */
    async nuevoPedido(p) {
      const d = await datosPedidoCorreo(p.id);
      const items = (p.items || []).map((it) => { const pr = typeof productoPorDbId === 'function' ? productoPorDbId(it.codigo) : null; return { ...it, foto: pr ? absoluta(fotoCorreo(img(pr))) : '' }; });
      const tienda = d.tienda.nombre ? d.tienda : { nombre: p.tienda };
      const hora = horaCorta(d.horaEstimada);
      const fila = (k, v) => `<tr><td style="padding:3px 10px 3px 0;color:${SUAVE};white-space:nowrap;vertical-align:top">${k}</td><td style="padding:3px 0"><b>${v}</b></td></tr>`;
      const html = plantillaCorreo({
        nombre: 'equipo ATHLETIX', titulo: `🛒 Nuevo pedido ${h(p.numero)}`,
        parrafo: `Llegó un pedido nuevo de <b>${h(p.cliente)}</b> por <b>${plata(p.total)}</b>. ${hora ? `Debe estar listo para retirar a las <b>${hora}</b>.` : ''}`,
        cuerpo: `${tablaDetalle(items.length ? items : d.items, { subtotal: p.subtotal ?? d.subtotal, iva: p.iva ?? d.iva, total: p.total, pendiente: !!p.enTienda })}
          <div style="margin:20px 0;padding:16px;background:#F3F5F7;border-left:4px solid #0B1F3A;border-radius:6px;font-size:14px">
            <div style="font-size:15px;font-weight:bold;margin-bottom:6px">👤 Cliente</div>
            <table role="presentation" cellpadding="0" cellspacing="0" style="font-size:14px">${fila('Nombre', h(p.cliente))}${fila(nombreDocumento(p.cedula, false), h(p.cedula))}${fila('Celular', h(p.telefono))}${fila('Correo', h(p.correo))}${p.direccion ? fila('Dirección', h(p.direccion)) : ''}${fila('Pago', h(p.pagoTexto || ''))}</table>
          </div>
          ${cajaRetiro({ numero: p.numero, codigo: p.codigo, tienda, nota: p.enTienda ? `💵 El cliente paga ${plata(p.total)} en efectivo al retirar.` : '✅ Pago con tarjeta aprobado.' })}`,
        boton: ['Abrir panel de pedidos', `${BASE()}admin.html?estado=Recibido`], boton2: ['Ver orden de pedido', enlaceOrden(p.id)],
        pie: 'Aviso automático para el administrador de ATHLETIX.', conAyuda: false
      });
      const r = await porGmail({ tipo: 'admin', pedido: p.id, asunto: `🛒 Nuevo pedido ${p.numero} · ${p.cliente} · ${plata(p.total)}`, html });
      if (r) return r;
      return enviar(CONFIG.emailjs.plantillaNuevoPedido, {
        numero: p.numero, cliente: p.cliente, cedula: p.cedula, correo_cliente: p.correo, telefono: p.telefono,
        tienda: p.tienda, productos: p.productos, total: Number(p.total).toFixed(2)
      });
    }
  };

  return correo;
})();
