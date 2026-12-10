/* ATHLETIX · Controlador de la compra: retiro, pago, confirmación y orden de pedido */
'use strict';

const CLAVE_PAGO_PENDIENTE = 'athletix-pago-pendiente';
function protegerCompra() {
  if (!estado.carrito.length) { ir('carrito.html'); return false; }
  if (!protegerCuenta('retiro')) return false;
  return true;
}
/* Las tiendas se leen de la base una vez por página */

/* Tienda de retiro elegida (se guarda mientras dura la compra) */
function leerEntrega() {
  const e = leerTemporal('entrega');
  if (!e || e.tipo !== 'Retiro' || !e.tienda) return null;
  return e;
}
/* Datos de la factura con la forma que espera utilidades/factura.js */
function clienteFactura(f) {
  return { nombres: f.nombre, apellidos: '', cedula: f.identificacion, tipoDocumento: f.tipo, direccion: f.direccion, telefono: f.telefono, correo: f.correo };
}
/* Reglas de los datos de la factura a nombre de otra persona o empresa */
function reglaDocumentoFactura(tipo, valor) {
  if (tipo === 'RUC') return Validar.ruc(valor);
  if (tipo === 'Pasaporte') return Validar.pasaporte(valor).replace('tu número', 'el número');
  return Validar.cedula(valor).replace('tu número', 'el número');
}
function reglaTelefonoFactura(valor) {
  const t = String(valor || '').trim();
  if (!t) return '';
  return /^\d{7,15}$/.test(t) ? '' : 'El teléfono solo puede tener números (de 7 a 15).';
}
/* ======================= Retiro en tienda ======================= */
async function controladorRetiro() {
  if (!protegerCompra()) return null;
  const rt = await cargarTiendas();
  if (rt.error) return { titulo: 'Retiro en tienda', seccion: 'carrito', html: errorCargaHtml(rt.error) };
  // Si no eligió en esta compra, se usa la última tienda que usó esta cuenta (guardada en el navegador)
  const ultima = leerLocal(claveCuenta(CLAVE_ENTREGA));
  const ultimaValida = ultima && estado.tiendas.some((t) => t.id === ultima.tienda);
  const recordada = !leerEntrega() && ultimaValida;
  const e = leerEntrega() || (ultimaValida ? ultima : null) || { tipo: 'Retiro', tienda: estado.tiendas[0] && estado.tiendas[0].id };
  const c = estado.cliente;
  return {
    titulo: 'Retiro en tienda',
    seccion: 'carrito',
    html: vistaRetiro({ recordada, e, c, fa: leerTemporal('factura') }),
    montar(main) {
      const form = $('#form-retiro', main);
      activarEnlacesError(form);
      validarAlSalir(form, 'direccion', (v) => Validar.direccion(v));
      // Primero la ciudad; al elegirla se muestran solo sus tiendas (si hay una sola, queda elegida)
      const zonaSucursales = $('#zona-sucursales', form);
      $$('input[name="ciudad"]', form).forEach((r) => r.addEventListener('change', () => {
        const cd = r.value;
        zonaSucursales.hidden = false;
        $('#ciudad-elegida', form).textContent = ` en ${cd}`;
        const opciones = $$('.opcion-tienda', form);
        opciones.forEach((o) => {
          const visible = o.dataset.ciudad === cd;
          o.hidden = !visible;
          if (!visible) $('input', o).checked = false;
        });
        const deCiudad = opciones.filter((o) => o.dataset.ciudad === cd);
        if (deCiudad.length === 1) $('input', deCiudad[0]).checked = true;
        anunciar(`${plural(deCiudad.length, 'tienda', 'tiendas')} en ${cd}`);
      }));
      // Cuándo estará listo en la tienda elegida (respeta su horario: si hoy ya no alcanza, queda para mañana)
      const avisoListo = $('#aviso-listo', form);
      const actualizarListo = () => {
        const elegida = form.querySelector('input[name="tienda"]:checked');
        const t = elegida && estado.tiendas.find((x) => x.id === Number(elegida.value));
        if (!t) { avisoListo.hidden = true; return; }
        const listo = listoEstimado(t, minutosRetiro(estado.carrito));
        const zona = { timeZone: 'America/Guayaquil' };
        const paraHoy = listo.toLocaleDateString('en-CA', zona) === new Date().toLocaleDateString('en-CA', zona);
        const cuando = diaRetiro(listo.toISOString(), { fecha: true });
        avisoListo.innerHTML = `${icono('reloj')}<span>En ${esc(t.nombre)} tu pedido estará listo <strong>${cuando}</strong>${/\.$/.test(cuando) ? '' : '.'}${paraHoy ? '' : ` Hoy ya no alcanzamos a prepararlo antes del cierre (${esc(t.horario)}).`}</span>`;
        avisoListo.hidden = false;
      };
      form.addEventListener('change', (ev) => {
        if (ev.target.name === 'tienda' || ev.target.name === 'ciudad') { actualizarListo(); const av = $('#aviso-faltantes', main); if (av) av.remove(); }
      });
      // Botones del aviso de faltantes
      main.addEventListener('click', (ev) => {
        const modificar = ev.target.closest('[data-modificar-tienda]');
        if (modificar) { guardarTemporal('tienda-revisar', Number(modificar.dataset.modificarTienda)); guardarTemporal('entrega', { tipo: 'Retiro', tienda: Number(modificar.dataset.modificarTienda) }); ir('carrito.html'); return; }
        const usar = ev.target.closest('[data-usar-tienda]');
        const ajustar = ev.target.closest('[data-ajustar-tienda]');
        if (usar) {
          const id = Number(usar.dataset.usarTienda);
          const t = estado.tiendas.find((x) => x.id === id);
          const radioCiudad = t && $$('input[name="ciudad"]', form).find((r) => r.value === t.ciudad);
          if (radioCiudad && !radioCiudad.checked) { radioCiudad.checked = true; radioCiudad.dispatchEvent(new Event('change', { bubbles: true })); }
          const radio = form.querySelector(`input[name="tienda"][value="${id}"]`);
          if (radio) { radio.checked = true; radio.dispatchEvent(new Event('change', { bubbles: true })); radio.focus(); }
          anunciar(`Elegiste ${nombreTiendaCorto(id)}, que tiene todo tu pedido.`);
        }
        if (ajustar) {
          const id = Number(ajustar.dataset.ajustarTienda);
          ajustarCarritoATienda(id);
          if (!estado.carrito.length) { aviso(`${nombreTiendaCorto(id)} no tiene ninguno de tus productos. Elige otra tienda.`, 'error'); ir('carrito.html'); return; }
          guardarTemporal('entrega', { tipo: 'Retiro', tienda: id });
          aviso(`Dejamos tu carrito con lo que hay en ${nombreTiendaCorto(id)}.`);
          render({ suave: true });
        }
      });
      actualizarListo();
      // Factura a nombre de otra persona o empresa
      const zonaFactura = $('#datos-factura', form);
      const otraPersona = () => form.querySelector('input[name="factura-a"]:checked').value === 'otra';
      $$('input[name="factura-a"]', form).forEach((r) => r.addEventListener('change', () => {
        zonaFactura.hidden = !otraPersona();
        if (otraPersona()) $('#fa-tipo', form).focus();
      }));
      validarAlSalir(form, 'fa-identificacion', (v) => reglaDocumentoFactura($('#fa-tipo', form).value, v));
      validarAlSalir(form, 'fa-nombre', (v) => Validar.texto(v, { campo: 'el nombre o la razón social', min: 3, max: 120 }));
      validarAlSalir(form, 'fa-direccion', (v) => Validar.direccion(v).replace('tu dirección', 'la dirección'));
      validarAlSalir(form, 'fa-correo', (v) => Validar.correo(v).replace(/\btu\b/g, 'el'));
      validarAlSalir(form, 'fa-telefono', (v) => reglaTelefonoFactura(v));
      $('#fa-tipo', form).addEventListener('change', () => { const i = $('#fa-identificacion', form); if (i.value) marcarError(form, 'fa-identificacion', reglaDocumentoFactura($('#fa-tipo', form).value, i.value)); });
      form.addEventListener('submit', async (ev) => {
        ev.preventDefault();
        const tienda = Number(new FormData(form).get('tienda'));
        if (!form.querySelector('input[name="ciudad"]:checked')) { aviso('Primero elige la ciudad donde retirarás tu pedido.', 'error'); $('input[name="ciudad"]', form).focus(); return; }
        if (!tienda) { aviso('Elige la tienda donde retirarás tu pedido.', 'error'); const v = form.querySelector('.opcion-tienda:not([hidden]) input'); if (v) v.focus(); return; }
        // La tienda tiene que tener todo: si no, se ofrece otra tienda o llevar lo que hay
        const falta = faltantesEnTienda(tienda);
        if (falta.length) {
          const previo = $('#aviso-faltantes', main); if (previo) previo.remove();
          form.insertAdjacentHTML('afterbegin', avisoFaltantes(tienda, falta));
          const av = $('#aviso-faltantes', main); av.scrollIntoView({ block: 'center', behavior: 'smooth' }); av.setAttribute('tabindex', '-1'); av.focus({ preventScroll: true });
          return;
        }
        // La dirección se guarda en la base (CLIENTE) para la factura
        const direccion = $('#direccion', form).value.trim().replace(/\s+/g, ' ');
        let datosFactura = null;
        const reglas = [['direccion', Validar.direccion(direccion)]];
        if (otraPersona()) {
          const v = (id) => $('#' + id, form).value.trim().replace(/\s+/g, ' ');
          datosFactura = { tipo: $('#fa-tipo', form).value, identificacion: v('fa-identificacion').toUpperCase(), nombre: v('fa-nombre'), direccion: v('fa-direccion'), correo: v('fa-correo').toLowerCase(), telefono: v('fa-telefono') };
          reglas.push(['fa-identificacion', reglaDocumentoFactura(datosFactura.tipo, datosFactura.identificacion)],
            ['fa-nombre', Validar.texto(datosFactura.nombre, { campo: 'el nombre o la razón social', min: 3, max: 120 })],
            ['fa-direccion', Validar.direccion(datosFactura.direccion).replace('tu dirección', 'la dirección')],
            ['fa-correo', Validar.correo(datosFactura.correo).replace(/\btu\b/g, 'el')],
            ['fa-telefono', reglaTelefonoFactura(datosFactura.telefono)]);
        }
        if (!validarFormulario(form, reglas, 'Revisa tus datos:')) return;
        guardarTemporal('factura', datosFactura);
        if (direccion !== (c.direccion || '')) {
          const r = await conEspera($('button[form="form-retiro"]', main), 'Guardando…', () => Api.cliente.actualizar(c.id, { ...c, direccion }));
          if (!r || r.error) { if (r) aviso(r.error, 'error'); return; }
          estado.cliente = r.datos;
        }
        guardarTemporal('entrega', { tipo: 'Retiro', tienda });
        guardarLocal(claveCuenta(CLAVE_ENTREGA), leerEntrega());
        ir('pago.html');
      });
    }
  };
}
/* ======================= Pago (simulado) con tarjeta ======================= */
async function controladorPago() {
  if (!protegerCompra()) return null;
  const rTiendas = await cargarTiendas();
  if (rTiendas.error) return { titulo: 'Pago', seccion: 'carrito', html: errorCargaHtml(rTiendas.error) };
  const entrega = leerEntrega();
  const tienda = entrega ? estado.tiendas.find((t) => t.id === entrega.tienda) : null;
  if (!tienda) { ir('retiro.html'); return null; }
  const avisos = revisarCarrito();
  if (!estado.carrito.length) { ir('carrito.html'); return null; }

  // Si se recargó la página mientras se pagaba, se revisa si el pedido ya se creó para no cobrar dos veces
  const pendiente = leerPendiente();
  if (pendiente) {
    const rp = await Api.pedidos.mios();
    const reciente = !rp.error && (rp.datos || []).find((p) => new Date(p.creado_en).getTime() >= pendiente.desde - 5000);
    if (reciente) { terminarCompra(reciente); return null; }
    borrarPendiente();
  }

  const rt = await Api.cliente.tarjetas();
  const hoy = new Date();
  const tarjetas = (rt.datos || []).filter((t) => t.anio_vence > hoy.getFullYear() || (t.anio_vence === hoy.getFullYear() && t.mes_vence >= hoy.getMonth() + 1));
  const total = totalCarrito();
  return {
    titulo: 'Pago',
    seccion: 'carrito',
    html: vistaPago({ avisos, tienda, total, tarjetas, entrega, faltan: faltantesEnTienda(tienda.id) }),
    montar(main) {
      const form = $('#form-pago', main);
      // Aviso de que la tienda no tiene todo: otra tienda o llevar lo que hay
      main.addEventListener('click', (ev) => {
        const modificar = ev.target.closest('[data-modificar-tienda]');
        if (modificar) { guardarTemporal('tienda-revisar', Number(modificar.dataset.modificarTienda)); guardarTemporal('entrega', { tipo: 'Retiro', tienda: Number(modificar.dataset.modificarTienda) }); ir('carrito.html'); return; }
        const usar = ev.target.closest('[data-usar-tienda]');
        const ajustar = ev.target.closest('[data-ajustar-tienda]');
        if (!usar && !ajustar) return;
        const id = Number((usar || ajustar).dataset.usarTienda || (usar || ajustar).dataset.ajustarTienda);
        if (ajustar) {
          ajustarCarritoATienda(id);
          if (!estado.carrito.length) { ir('carrito.html'); return; }
          aviso(`Dejamos tu carrito con lo que hay en ${nombreTiendaCorto(id)}. Revisa el total antes de pagar.`);
        } else {
          aviso(`Ahora retiras en ${nombreTiendaCorto(id)}, que tiene todo tu pedido.`);
        }
        guardarTemporal('entrega', { tipo: 'Retiro', tienda: id });
        guardarLocal(claveCuenta(CLAVE_ENTREGA), leerEntrega());
        render();
      });
      // Una clave por intento de pago
      const clavePago = (window.crypto && crypto.randomUUID) ? crypto.randomUUID() : null;
      activarCamposTarjeta(form);
      const cvvG = $('#cvv-g', form);
      // El CVV de la tarjeta guardada tiene 4 números si es American Express
      const marcaGuardada = () => { const t = tarjetas.find((x) => String(x.id) === (($('input[name="metodo"]:checked', form) || {}).value)); return t ? t.marca : ''; };
      const ajustarCvvG = () => {
        if (!cvvG) return;
        const n = Validar.largoCvv(marcaGuardada());
        cvvG.maxLength = n;
        $('#cvv-g-ayuda', form).textContent = n === 4 ? '4 dígitos al frente de la tarjeta' : '3 dígitos al reverso';
        if (cvvG.value.length > n) cvvG.value = cvvG.value.slice(0, n);
      };
      if (cvvG) { filtrarEntrada(cvvG, NO_DIGITOS, () => Validar.largoCvv(marcaGuardada())); ajustarCvvG(); }
      const nueva = $('#tarjeta-nueva', form);
      const usarNueva = () => !tarjetas.length || (($('input[name="metodo"]:checked', form) || {}).value === 'nueva');
      const enTienda = () => (($('input[name="forma"]:checked', form) || {}).value === 'tienda');
      const pintarForma = () => {
        $('#pago-tarjeta', form).hidden = enTienda();
        $('#nota-tarjeta', form).hidden = enTienda();
        $('#pago-en-tienda', form).hidden = !enTienda();
        $('#boton-pagar', form).innerHTML = enTienda() ? `${icono('check')}Confirmar pedido · pagas ${dinero(total)} en efectivo` : `${icono('candado')}Pagar ${dinero(total)}`;
      };
      form.addEventListener('change', (e) => {
        if (e.target.name === 'forma') { pintarForma(); ocultarResumen(form); }
        if (e.target.name === 'metodo') {
          ajustarCvvG();
          nueva.hidden = !usarNueva();
          $('#cvv-guardada', form).hidden = usarNueva();
          ocultarResumen(form);
        }
      });

      form.addEventListener('submit', async (e) => {
        e.preventDefault();
        let pago;
        let datosTarjeta = null;
        if (enTienda()) {
          pago = { tarjeta: null };
        } else if (usarNueva()) {
          datosTarjeta = leerTarjeta(form);
          if (!datosTarjeta) return;
        } else {
          if (!validarFormulario(form, [['cvv-g', Validar.cvv(cvvG.value, marcaGuardada())]], 'Revisa el pago:')) return;
          pago = { tarjeta: Number($('input[name="metodo"]:checked', form).value) };
        }
        const boton = $('button[type="submit"]', form);
        let r;
        try {
        r = await conEspera(boton, enTienda() ? 'Confirmando pedido…' : 'Procesando pago…', async () => {
          mostrarProcesando(main, true);
          if (datosTarjeta) {
            const rg = await Api.cliente.guardarTarjeta(datosTarjeta.registro);
            if (rg.error) return rg;
            pago = { tarjeta: rg.datos.id };
          }
          const items = estado.carrito.map((l) => ({ producto: (producto(l.id) || {}).dbId, talla: l.talla || '', cantidad: l.cantidad }));
          if (items.some((i) => !i.producto)) return { error: 'Algunos productos no están disponibles en este momento. Recarga la página.' };
          guardarPendiente();
          const rp = await Api.pedidos.crear({ items, clave: clavePago, tienda: tienda.id, tarjeta: pago.tarjeta });
          if (rp.error) borrarPendiente();
          return rp;
        });
        } catch (e) {
          // Nunca se queda la pantalla de "procesando": se avisa y se puede volver a intentar
          r = { error: 'No pudimos completar la compra. Revisa tu conexión e inténtalo otra vez.' };
        }
        if (!r) return;
        mostrarProcesando(main, false);
        if (r.error) {
          if (/stock|disponible/i.test(r.error)) {
            // El stock cambió (otro cliente compró o se cambió en la base): se vuelve a leer y se muestran las salidas
            await cargarCatalogo();
            const cambios = revisarCarrito();
            if (cambios.length || faltantesEnTienda(tienda.id).length) { aviso(`${r.error.replace(/\.?$/, '.')} ${cambios.join(' ')}`.trim(), 'error'); render(); return; }
          }
          errorGeneral(form, r.error);
          return;
        }
        const fila = r.datos;
        // Factura a nombre de otra persona o empresa: se guarda en DATO_FACTURA (si falla, la compra sigue y la factura sale a nombre del cliente)
        const facturaA = leerTemporal('factura');
        let facturaGuardada = false;
        if (facturaA) {
          const rf = await Api.pedidos.guardarFactura(fila.id, facturaA);
          facturaGuardada = !rf.error;
          if (rf.error) aviso('Tu compra se registró, pero no pudimos guardar los datos de la otra persona para la factura. Saldrá a tu nombre.', 'error');
        }
        const detalleEntrega = { tienda: `${tienda.nombre} (${tienda.direccion})`, horario: `Listo aprox. ${diaRetiro(fila.horaEstimada, { fecha: true })} · ${tienda.horario}` };
        const productosTexto = estado.carrito.map((l) => `${l.cantidad} × ${(producto(l.id) || { nombre: l.id }).nombre}${l.talla ? ' (talla ' + l.talla + ')' : ''}`).join(', ');
        // Correos de confirmación al cliente y de aviso al administrador (no detienen la compra si fallan)
        mostrarProcesando(main, true);
        // Factura en PDF (se adjunta al correo) con el detalle de lo que compró
        const items = estado.carrito.filter((l) => producto(l.id)).map((l) => { const pr = producto(l.id); return { codigo: pr.dbId, nombre: pr.nombre, talla: l.talla, cantidad: l.cantidad, precio: pr.precio }; });
        const datosFactura = {
          id: fila.factura || fila.id, pedido: fila.numero, fecha: new Date(), codigoRetiro: fila.codigoRetiro, items, pago: textoPago(pago, datosTarjeta),
          cliente: facturaGuardada ? clienteFactura(facturaA) : { ...estado.cliente, correo: correoSesion() }, tienda: { nombre: tienda.nombre, direccion: tienda.direccion },
          subtotal: subtotalCarrito(), iva: ivaCarrito(), total: Number(fila.total)
        };
        let pdf = null;
        try { pdf = await Promise.race([Factura.generar(datosFactura), new Promise((ok) => setTimeout(() => ok(null), 4000))]); } catch (err) { pdf = null; }
        const correos = Promise.allSettled([
          Api.correo.compraConfirmada({ correo: correoSesion(), nombre: estado.cliente.nombres, numero: fila.numero, total: fila.total, codigo: fila.codigoRetiro, pagoTexto: textoPago(pago, datosTarjeta), enTienda: pago.tarjeta === null, id: fila.id, ...detalleEntrega,
            items, subtotal: datosFactura.subtotal, iva: datosFactura.iva, numeroFactura: Factura.numero(fila.factura || fila.id), factura: pdf ? pdf.dataUri : '' }),
          Api.correo.nuevoPedido({
            numero: fila.numero, total: fila.total, tienda: detalleEntrega.tienda,
            cliente: `${estado.cliente.nombres} ${estado.cliente.apellidos}`, cedula: estado.cliente.cedula,
            correo: correoSesion(), telefono: estado.cliente.telefono, productos: productosTexto,
            id: fila.id, codigo: fila.codigoRetiro, direccion: estado.cliente.direccion, items, subtotal: datosFactura.subtotal, iva: datosFactura.iva,
            enTienda: pago.tarjeta === null, pagoTexto: textoPago(pago, datosTarjeta)
          })]);
        await Promise.race([correos, new Promise((ok) => setTimeout(ok, 6000))]);
        terminarCompra(fila);
      });
    }
  };
}
function mostrarProcesando(main, activo) {
  let capa = $('#capa-pago', main);
  if (activo && !capa) {
    capa = document.createElement('div');
    capa.id = 'capa-pago';
    capa.className = 'capa-pago';
    capa.setAttribute('role', 'status');
    capa.innerHTML = '<div class="cargando" aria-hidden="true"></div><p><strong>Procesando tu pago…</strong></p><p class="texto-suave">No cierres ni recargues esta página.</p>';
    $('#zona-pago', main).appendChild(capa);
  } else if (!activo && capa) capa.remove();
}
function guardarPendiente() { try { localStorage.setItem(CLAVE_PAGO_PENDIENTE, JSON.stringify({ desde: Date.now() })); } catch (e) {} }
function borrarPendiente() { try { localStorage.removeItem(CLAVE_PAGO_PENDIENTE); } catch (e) {} }
function leerPendiente() {
  try {
    const p = JSON.parse(localStorage.getItem(CLAVE_PAGO_PENDIENTE));
    if (p && Date.now() - p.desde < 5 * 60 * 1000) return p;
  } catch (e) {}
  borrarPendiente();
  return null;
}
/* El carrito también está guardado en la cuenta (base de datos) */
async function terminarCompra(fila) {
  guardarTemporal('ultimo-pedido', { numero: fila.numero, id: fila.id });
  guardarTemporal('entrega', null);
  guardarTemporal('factura', null);
  estado.carrito = []; guardarTemporal('tienda-revisar', null);
  clearTimeout(esperasCuenta.carrito);
  guardarLocal(claveCuenta(CLAVE_CARRITO), []);
  actualizarContador(); borrarPendiente();
  if (estado.cliente) {
    const marca = claveCuenta(CLAVE_CARRITO_COMPRADO);
    guardarLocal(marca, true);
    try {
      const r = await Promise.race([Api.cuenta.vaciarCarrito(estado.cliente.cedula), new Promise((ok) => setTimeout(() => ok({ error: 'tiempo' }), 4000))]);
      if (r && !r.error) guardarLocal(marca, null);
    } catch (e) { /* queda la marca: se borra en la siguiente página */ }
  }
  location.replace('confirmacion.html');
}
/* ======================= Datos de un pedido (para confirmación y orden de pedido) ======================= */
async function cargarPedido(params) {
  const id = Number(params.get('pedido') || (leerTemporal('ultimo-pedido') || {}).id);
  if (!id) return { error: 'No encontramos ese pedido.' };
  const r = await Api.pedidos.uno(id);
  if (r.error) return r;
  if (!r.datos) return { error: 'No encontramos ese pedido o no es de tu cuenta.' };
  return r;
}
/* ======================= Confirmación ======================= */
async function controladorConfirmacion(partes, params) {
  if (!protegerCuenta()) return null;
  if (!params.get('pedido') && !leerTemporal('ultimo-pedido')) { ir('pedidos.html'); return null; }
  const r = await cargarPedido(params);
  if (r.error) return { titulo: 'Compra realizada', seccion: 'carrito', html: errorCargaHtml(r.error) };
  const p = r.datos;
  return {
    titulo: 'Compra realizada',
    seccion: 'carrito',
    html: vistaConfirmacion({ p })
  };
}
/* ======================= Orden de pedido (imprimible) ======================= */
async function controladorOrden(partes, params) {
  if (!protegerCuenta()) return null;
  const r = await cargarPedido(params);
  if (r.error) return { titulo: 'Orden de pedido', seccion: 'pedidos', html: errorCargaHtml(r.error) };
  const p = r.datos;
  const cli = p.cliente || estado.cliente;
  return {
    titulo: `Orden de pedido ${p.numero}`,
    seccion: 'pedidos',
    html: vistaOrden({ p, cli }),
    montar(main) {
      $('#imprimir', main).addEventListener('click', () => window.print());
      const b = $('#descargar-factura', main);
      b.addEventListener('click', async () => {
        const r = await conEspera(b, 'Generando…', async () => { try { await Factura.descargar(Factura.desdePedido(p, p.facturaA ? clienteFactura(p.facturaA) : { ...cli, correo: cli.correo || correoSesion() })); return {}; } catch (e) { return { error: 'No se pudo generar la factura. Intenta de nuevo.' }; } });
        if (r && r.error) aviso(r.error, 'error');
      });
    }
  };
}
