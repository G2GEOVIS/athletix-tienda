/* ATHLETIX · Partes de HTML que comparten las pantallas de la tienda: tarjeta de producto, resultados, pasos y resumen */
'use strict';

function tarjetaProducto(p, i = 99) {
  const agotado = p.stock && Object.values(p.stock).every((s) => s <= 0);
  const total = stockTotal(p);
  const pocas = !agotado && total !== null && total <= POCAS_UNIDADES;
  return `
    <li>
      <article class="tarjeta-producto">
        <div class="tarjeta-producto__imagen">${foto(img(p), { alt: `Foto de ${esc(p.nombre)}`, sizes: 'tarjeta', prioridad: i < 2, lazy: i >= 6 })}</div>
        ${botonFavorito(p, 'tarjeta-producto__favorito')}
        ${agotado ? '<span class="etiqueta etiqueta--azul tarjeta-producto__etiqueta">Agotado</span>' : pocas ? `<span class="etiqueta etiqueta--naranja tarjeta-producto__etiqueta">${total === 1 ? '¡Última unidad!' : `¡Últimas ${total}!`}</span>` : (p.etiqueta ? `<span class="etiqueta tarjeta-producto__etiqueta">${p.etiqueta}</span>` : '')}
        <div class="tarjeta-producto__cuerpo">
          <h2 class="tarjeta-producto__nombre"><a href="producto.html?id=${p.id}">${esc(p.nombre)}</a></h2>
          <p class="texto-suave">${etiquetaCategoria(p)}</p>
          ${calificacionHtml(p)}
          <div class="tarjeta-producto__pie">
            <p class="precio">${dinero(precioFinal(p))}<span class="precio__nota">IVA incluido</span></p>
            <span class="tarjeta-producto__ver" aria-hidden="true">Ver producto →</span>
          </div>
        </div>
      </article>
    </li>`;
}
/* Fila de «Vistos recientemente» (portada y página de producto) */
function seccionVistos(lista) {
  if (!lista.length) return '';
  return `
    <section class="contenedor vistos" aria-labelledby="titulo-vistos">
      <h2 class="titulo-seccion" id="titulo-vistos">Vistos recientemente</h2>
      <p class="subtitulo">Vuelve rápido a los productos que ya revisaste.</p>
      <ul class="grilla-productos">${lista.map((p, i) => tarjetaProducto(p, 6 + i)).join('')}</ul>
    </section>`;
}
function htmlResultados(f) {
  if (!f.lista.length) {
    return `
      <div class="sin-resultados">
        <h2 class="titulo-seccion">Sin resultados</h2>
        <p class="subtitulo">No encontramos productos${f.q ? ` para "${esc(f.q)}"` : ' con estos filtros'}. Prueba con otra palabra o con una de estas búsquedas:</p>
        <ul class="chips">${BUSQUEDAS_POPULARES.map((b) => `<li><a class="chip" href="productos.html?q=${encodeURIComponent(b)}">${b}</a></li>`).join('')}</ul>
        <p style="margin-top:1.25rem"><a class="boton boton--secundario" href="productos.html">Ver todos los productos</a></p>
      </div>`;
  }
  return `<ul class="grilla-productos">${f.lista.map(tarjetaProducto).join('')}</ul>`;
}
function tituloCatalogo(f) {
  if (f.q) return `Resultados para "${esc(f.q)}"`;
  if (f.cat !== 'todas') return CATEGORIAS[f.cat];
  return 'Todos los productos';
}
/* Guía de tallas: centímetros del pie para cada talla del producto (o de todo el calzado si no se indica) */
function htmlGuiaTallas(p) {
  const filas = p && p.tallas && p.tallas.length ? GUIA_TALLAS.filter(([t]) => p.tallas.includes(t)) : GUIA_TALLAS;
  const nota = p && p.publico === 'Mujer' ? 'Calzado de mujer: tallas 36 a 40 con medias tallas.' : p && p.publico === 'Hombre' ? 'Calzado de hombre: tallas 39 a 45.' : 'Mujer: 36 a 40 con medias tallas · Hombre: 39 a 45.';
  return `<p class="texto-suave" style="margin-bottom:1rem">Mide tu pie del talón al dedo más largo y elige la talla según los centímetros.</p>
    <dl class="guia-tallas">${filas.map(([t, cm]) => `<div><dt>Talla ${t}</dt><dd>${cm}</dd></div>`).join('')}</dl>
    <p class="texto-suave" style="margin-top:1rem">${nota} Si estás entre dos tallas, elige la mayor.</p>`;
}
function pasos(actual) {
  const nombres = ['Carrito', 'Entrega', 'Pago', 'Confirmación'];
  return `<ol class="pasos" aria-label="Pasos de la compra">${nombres.map((n, i) => {
    const estadoPaso = i + 1 < actual ? 'hecho' : (i + 1 === actual ? 'actual' : '');
    return `<li class="paso ${estadoPaso ? 'paso--' + estadoPaso : ''}" ${i + 1 === actual ? 'aria-current="step"' : ''}>
      <span class="paso__numero">${i + 1 < actual ? icono('check') : i + 1}</span><span class="paso__texto">${n}</span>
      ${i + 1 < actual ? '<span class="solo-lector"> (completado)</span>' : ''}</li>`;
  }).join('')}</ol>`;
}
function resumenPedido(extra = '') {
  return `
    <aside class="panel panel--gris resumen" aria-labelledby="titulo-resumen">
      <h2 id="titulo-resumen">Resumen del pedido</h2>
      <dl>
        <dt>Productos</dt><dd>${unidadesCarrito()}</dd>
        <dt>Subtotal sin IVA</dt><dd>${dinero(subtotalCarrito())}</dd>
        <dt>IVA (15 %)</dt><dd>${dinero(ivaCarrito())}</dd>
        <dt>Retiro en tienda</dt><dd>Gratis</dd>
        <dt class="resumen__total">Total</dt><dd class="resumen__total">${dinero(totalCarrito())}</dd>
      </dl>
      <p class="texto-suave resumen__nota">Los precios de la tienda ya incluyen el IVA; aquí ves cuánto corresponde a impuestos.</p>
      ${extra}
    </aside>`;
}
function itemCarrito(linea, i) {
  const p = producto(linea.id);
  const nombreCompleto = `${p.nombre}${linea.talla ? ', talla ' + linea.talla : ''}`;
  const max = stockDe(p, linea.talla);
  return `
    <li class="item-carrito">
      <a class="item-carrito__imagen" href="producto.html?id=${p.id}" tabindex="-1" aria-hidden="true">${foto(img(p), { sizes: 'carrito' })}</a>
      <div>
        <p class="texto-suave" style="font-size:.85rem">${CATEGORIAS[p.categoria]}</p>
        <h2 class="item-carrito__nombre"><a href="producto.html?id=${p.id}">${esc(p.nombre)}</a></h2>
        ${linea.talla ? `<p class="item-carrito__talla"><span>Talla: <strong>${linea.talla}</strong></span>
          <button class="boton-icono" type="button" data-item="${i}" data-accion="talla" style="min-height:2.25rem;color:var(--verde)">${icono('editar')}Cambiar talla<span class="solo-lector"> de ${esc(p.nombre)}</span></button></p>` : ''}
        <p class="texto-suave">${dinero(precioFinal(p))} c/u · IVA incluido</p>
        ${hayDatosTienda(p, linea.talla) ? `<p class="texto-suave item-carrito__tiendas">${icono('tienda')}<span>Por tienda: ${esc(textoPorTienda(p, linea.talla))}</span></p>` : ''}
      </div>
      <div class="item-carrito__acciones">
        <div class="cantidad" role="group" aria-label="Cantidad de ${esc(nombreCompleto)}">
          <button type="button" data-item="${i}" data-accion="menos" aria-label="Quitar una unidad" ${linea.cantidad <= 1 ? 'disabled' : ''}>${icono('menos')}</button>
          <output>${linea.cantidad}</output>
          <button type="button" data-item="${i}" data-accion="mas" aria-label="Agregar una unidad" ${linea.cantidad >= max ? 'disabled' : ''}>${icono('mas')}</button>
        </div>
        <p class="item-carrito__subtotal"><span class="solo-lector">Subtotal: </span>${dinero(precioFinal(p) * linea.cantidad)}</p>
        ${(() => {
          const t = leerTemporal('tienda-revisar');
          const hay = t ? stockEnTienda(p, linea.talla, t) : null;
          if (!t || hay >= linea.cantidad) return '';
          return `<p class="falta-tienda" role="note">${icono('alerta')}<span>En ${esc(nombreTiendaCorto(t))} hay ${hay}.${hay > 0 ? ` <button class="boton-enlace" type="button" data-item="${i}" data-accion="dejar" data-cantidad="${hay}">Dejar ${hay}</button>` : ' Quítalo o elige otra tienda.'}</span></p>`;
        })()}
        <button class="boton-icono" type="button" data-item="${i}" data-accion="eliminar">${icono('basura')}Eliminar<span class="solo-lector"> ${esc(nombreCompleto)}</span></button>
      </div>
    </li>`;
}
