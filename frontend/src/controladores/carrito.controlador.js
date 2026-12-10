/* ATHLETIX · Controlador del carrito y de los favoritos */
'use strict';

/* ======================= Carrito ======================= */
function agregarAlCarrito(id, talla, cantidad) {
  const p = producto(id);
  const limite = stockDe(p, talla);
  const linea = estado.carrito.find((i) => i.id === id && i.talla === talla);
  let agregadas = Math.min(cantidad, limite - (linea ? linea.cantidad : 0));
  if (agregadas <= 0) return 0;
  if (linea) linea.cantidad += agregadas;
  else estado.carrito.push({ id, talla, cantidad: agregadas });
  guardarCarrito();
  actualizarContador();
  return agregadas;
}
function mostrarProductoAgregado(p, talla, agregadas) {
  const limite = agregadas <= 0;
  abrirDialogo(`
    <h2 class="dialogo__titulo" id="dialogo-titulo"><span class="icono-ok">${icono(limite ? 'info' : 'check')}</span>${limite ? 'Ya tienes el máximo' : '¡Producto agregado al carrito!'}</h2>
    <p>${limite ? `Ya tienes en tu carrito todas las unidades disponibles de ${esc(p.nombre)}${talla ? ` en talla ${talla}` : ''}. No hay más stock.` : `${plural(agregadas, 'unidad', 'unidades')} de ${esc(p.nombre)}${talla ? `, talla ${talla}` : ''}.`}</p>
    <dl class="datos-lista" style="margin-top:1rem">
      <dt>Productos en tu carrito</dt><dd>${unidadesCarrito()}</dd>
      <dt>Total con IVA</dt><dd>${dinero(totalCarrito())}</dd>
    </dl>
    <div class="dialogo__botones">
      <a class="boton boton--secundario seguir-comprando" href="${urlCatalogo()}" id="seguir-comprando">Seguir comprando</a>
      <a class="boton boton--principal" href="carrito.html">${icono('carrito')}Ver carrito</a>
    </div>`, { alAbrir: (d) => $('#seguir-comprando', d).focus() });
}
/* Quita del carrito productos que ya no existen y ajusta cantidades al stock disponible */
function revisarCarrito() {
  const avisos = [];
  estado.carrito = estado.carrito.filter((l) => {
    const p = producto(l.id);
    if (!p || p.activo === false || (p.tallas.length && !p.tallas.includes(l.talla)) || (!p.tallas.length && l.talla)) { avisos.push('Quitamos un producto que ya no está disponible.'); return false; }
    const stock = stockDe(p, l.talla);
    if (stock <= 0) { avisos.push(`${p.nombre}${l.talla ? ' talla ' + l.talla : ''} se agotó y lo quitamos del carrito.`); return false; }
    if (l.cantidad > stock) { l.cantidad = stock; avisos.push(`Ajustamos la cantidad de ${p.nombre} a ${l.cantidad} (stock disponible).`); }
    return true;
  });
  if (avisos.length) { guardarCarrito(); actualizarContador(); }
  return avisos;
}
function controladorCarrito() {
  const avisos = revisarCarrito();
  const vacio = estado.carrito.length === 0;
  return {
    titulo: 'Tu carrito',
    seccion: 'carrito',
    html: vistaCarrito({ avisos, vacio }),
    montar(main) {
      if (vacio) return;
      $('#continuar-compra', main).addEventListener('click', () => {
        if (!estado.catalogoConectado) { aviso('No hay conexión con la tienda. Revisa tu internet y vuelve a intentarlo.', 'error'); return; }
        ir(estado.sesion ? 'retiro.html' : 'login.html?volver=retiro');
      });
      $('#vaciar', main).addEventListener('click', async () => {
        if (!(await confirmar('¿Vaciar el carrito?', 'Se quitarán todos los productos del carrito.', 'Sí, vaciar'))) { $('#vaciar').focus(); return; }
        estado.carrito = [];
        guardarCarrito(); actualizarContador();
        render();
        anunciar('Vaciaste el carrito.');
      });
      main.addEventListener('click', (e) => {
        const b = e.target.closest('[data-item]');
        if (!b) return;
        const i = Number(b.dataset.item);
        const linea = estado.carrito[i];
        if (!linea) return;
        const p = producto(linea.id);
        const accion = b.dataset.accion;
        if (accion === 'dejar') {
          linea.cantidad = Math.max(1, Number(b.dataset.cantidad));
          guardarCarrito(); actualizarContador();
          rerenderCarrito(`[data-item="${i}"][data-accion="menos"]`, '#continuar-compra');
          anunciar(`${p.nombre}: ${plural(linea.cantidad, 'unidad', 'unidades')}.`);
        }
        if (accion === 'menos' || accion === 'mas') {
          const max = stockDe(p, linea.talla);
          linea.cantidad = Math.min(max, Math.max(1, linea.cantidad + (accion === 'mas' ? 1 : -1)));
          guardarCarrito(); actualizarContador();
          rerenderCarrito(`[data-item="${i}"][data-accion="${accion}"]`, `[data-item="${i}"][data-accion="${accion === 'mas' ? 'menos' : 'mas'}"]`);
          anunciar(`${p.nombre}: ${plural(linea.cantidad, 'unidad', 'unidades')}. Total ${dinero(totalCarrito())}.`);
        }
        if (accion === 'eliminar') {
          const quitada = estado.carrito.splice(i, 1)[0];
          guardarCarrito(); actualizarContador();
          rerenderCarrito('[data-accion="eliminar"]', '#continuar-compra');
          // Control y libertad del usuario
          aviso(`Quitaste ${p.nombre} del carrito.`, 'ok', { texto: 'Deshacer', fn: () => {
            estado.carrito.splice(Math.min(i, estado.carrito.length), 0, quitada);
            guardarCarrito(); actualizarContador(); render();
            anunciar(`${p.nombre} volvió a tu carrito.`);
          } });
        }
        if (accion === 'talla') abrirCambioTalla(i);
      });
    }
  };
}
function rerenderCarrito(...selectores) {
  // Render suave: la página se queda donde estaba (antes saltaba arriba con cada clic)
  render({ suave: true });
  const main = $('#contenido');
  for (const s of selectores) {
    const el = $(s, main);
    if (el && !el.disabled) { el.focus(); return; }
  }
  const t = $('h1', main); if (t) t.focus();
}
function abrirCambioTalla(i) {
  const linea = estado.carrito[i];
  const p = producto(linea.id);
  abrirDialogo(`
    <h2 class="dialogo__titulo" id="dialogo-titulo">Cambiar talla</h2>
    <p><strong>${esc(p.nombre)}</strong></p>
    <p class="texto-suave" style="margin-bottom:1rem">Talla actual: <strong>${linea.talla}</strong></p>
    <form id="form-talla">
      <fieldset class="tallas">
        <legend style="margin-bottom:.6rem">Elige la nueva talla (EU)</legend>
        <div class="tallas__lista">
          ${p.tallas.map((t) => { const s = stockDe(p, t); return `<label class="talla ${s <= 0 ? 'talla--agotada' : ''}"><input type="radio" name="nueva" value="${t}" ${t === linea.talla ? 'checked' : ''} ${s <= 0 && t !== linea.talla ? 'disabled' : ''}><span>${t}${s <= 0 ? '<span class="solo-lector"> (agotada)</span>' : ''}</span></label>`; }).join('')}
        </div>
      </fieldset>
      <div class="dialogo__botones">
        <button class="boton boton--secundario" type="button" data-cerrar-dialogo>Cancelar</button>
        <button class="boton boton--principal" type="submit">Cambiar talla</button>
      </div>
    </form>`, {
    alAbrir: (d) => {
      $('input:checked', d).focus();
      $('#form-talla', d).addEventListener('submit', (e) => {
        e.preventDefault();
        const nueva = new FormData(e.target).get('nueva');
        cerrarDialogo();
        if (!nueva || nueva === linea.talla) return;
        const max = stockDe(p, nueva);
        const otra = estado.carrito.find((x, j) => j !== i && x.id === linea.id && x.talla === nueva);
        if (otra) {
          otra.cantidad = Math.min(max, otra.cantidad + linea.cantidad);
          estado.carrito.splice(i, 1);
        } else {
          linea.talla = nueva;
          linea.cantidad = Math.min(max, linea.cantidad);
        }
        guardarCarrito(); actualizarContador();
        rerenderCarrito('[data-accion="talla"]');
        anunciar(`Cambiaste ${p.nombre} a la talla ${nueva}.`);
      });
    }
  });
}
/* ======================= Mis favoritos (guardados en la cuenta) ======================= */
function controladorFavoritos() {
  if (!exigirCuenta()) return null;
  const lista = estado.favoritos.map(producto).filter((p) => p && p.activo !== false);
  return {
    titulo: 'Mis favoritos',
    seccion: 'favoritos',
    html: vistaFavoritos({ lista }),
    montar(main) {
      const boton = $('#todo-al-carrito', main);
      if (boton) boton.addEventListener('click', () => agregarFavoritosAlCarrito(lista));
    }
  };
}
/* Agrega al carrito todos los favoritos con stock (1 unidad de cada uno) */
function agregarFavoritosAlCarrito(lista) {
  const conStock = lista.filter((p) => (p.tallas.length ? p.tallas.some((t) => stockDe(p, t) > 0) : stockDe(p, null) > 0));
  const sinStock = lista.length - conStock.length;
  const conTalla = conStock.filter((p) => p.tallas.length);
  const sinTalla = conStock.filter((p) => !p.tallas.length);
  const terminar = (elegidas) => {
    let n = 0;
    sinTalla.forEach((p) => { n += agregarAlCarrito(p.id, null, 1) > 0 ? 1 : 0; });
    elegidas.forEach(([id, talla]) => { n += agregarAlCarrito(id, talla, 1) > 0 ? 1 : 0; });
    const extra = sinStock ? ` ${plural(sinStock, 'producto está agotado', 'productos están agotados')} y no se agregó.` : '';
    abrirDialogo(`
      <h2 class="dialogo__titulo" id="dialogo-titulo"><span class="icono-ok">${icono(n ? 'check' : 'info')}</span>${n ? `Agregamos ${plural(n, 'producto', 'productos')} al carrito` : 'No se agregó ningún producto'}</h2>
      <p>${n ? `Tienes ${plural(unidadesCarrito(), 'unidad', 'unidades')} en tu carrito · Total con IVA ${dinero(totalCarrito())}.` : 'No hay stock disponible de tus favoritos o ya tienes en el carrito todo lo disponible.'}${extra}</p>
      <div class="dialogo__botones">
        <a class="boton boton--secundario seguir-comprando" href="${urlCatalogo()}">Seguir comprando</a>
        <a class="boton boton--principal" href="carrito.html">${icono('carrito')}Ver carrito</a>
      </div>`, { alAbrir: (d) => $('a.boton--principal', d).focus() });
  };
  if (!conTalla.length) { terminar([]); return; }
  // Cada calzado con sus tallas como en la página del producto, y su guía de tallas para elegir bien
  abrirDialogo(`
    <h2 class="dialogo__titulo" id="dialogo-titulo">Elige las tallas</h2>
    <p>Elige la talla de cada calzado. Si no quieres agregar alguno, déjalo en «No agregar».</p>
    <form id="form-tallas-fav" class="formulario" style="margin-top:1rem">
      ${conTalla.map((p, i) => `
      <fieldset class="tallas fav-talla" aria-describedby="fav-elegida-${i}">
        <div class="fav-talla__producto">${foto(img(p), { ancho: 64, alto: 64, sizes: 64 })}<div><legend>${esc(p.nombre)}</legend><span class="texto-suave d-bloque">${esc(p.publico || '')} · ${dinero(precioFinal(p))}</span></div></div>
        <div class="tallas__lista">
          <label class="talla talla--no"><input type="radio" name="fav-${i}" value="" data-id="${p.id}" checked><span>No agregar</span></label>
          ${p.tallas.map((t) => { const st = stockDe(p, t); return `<label class="talla ${st <= 0 ? 'talla--agotada' : ''}"><input type="radio" name="fav-${i}" value="${t}" data-id="${p.id}" ${st <= 0 ? 'disabled' : ''}><span>${t}${st <= 0 ? '<span class="solo-lector"> (agotada)</span>' : ''}</span></label>`; }).join('')}
        </div>
        <p class="texto-suave" id="fav-elegida-${i}" aria-live="polite" style="margin-top:.4rem">Elegida: ninguna</p>
        <details class="fav-guia"><summary>${icono('regla')}Guía de tallas</summary>${htmlGuiaTallas(p)}</details>
      </fieldset>`).join('')}
      <div class="dialogo__botones">
        <button class="boton boton--secundario" type="button" data-cerrar-dialogo>Cancelar</button>
        <button class="boton boton--principal" type="submit">${icono('carrito')}Agregar al carrito</button>
      </div>
    </form>`, { ancho: true, alAbrir: (d) => { const primera = $('input:not([value=""]):not(:disabled)', d); if (primera) primera.focus(); } });
  const form = $('#form-tallas-fav');
  form.addEventListener('change', (e) => {
    const i = e.target.name.replace('fav-', '');
    const salida = $(`#fav-elegida-${i}`, form);
    if (salida) salida.textContent = e.target.value ? `Elegida: ${e.target.value}` : 'Elegida: ninguna';
  });
  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const elegidas = $$('input[type="radio"]:checked', form).filter((r) => r.value).map((r) => [r.dataset.id, r.value]);
    terminar(elegidas);
  });
}
