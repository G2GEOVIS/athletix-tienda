/* ATHLETIX · Vista del carrito: arma el HTML con los datos que le pasa controladores/carrito.controlador.js */
'use strict';

function vistaCarrito({ avisos, vacio }) {
  const tRev = leerTemporal('tienda-revisar');
  const revisando = tRev && !vacio ? { tienda: tRev, faltan: faltantesEnTienda(tRev).length } : null;
  return `
    <div class="contenedor pagina">
      ${pasos(1)}
      <h1 class="titulo-pagina cabecera-pagina">Tu carrito</h1>
      ${revisando ? `<div class="alerta alerta--info" role="status" style="margin-bottom:1.25rem">${icono('tienda')}<span>${revisando.faltan ? `Para retirar en <strong>${esc(nombreTiendaCorto(revisando.tienda))}</strong> cambia los productos marcados: esa tienda no tiene todas las unidades.` : `Listo: <strong>${esc(nombreTiendaCorto(revisando.tienda))}</strong> ya tiene todo tu carrito. Sigue con tu compra.`}</span></div>` : ''}
      ${avisos.length ? `<div class="alerta alerta--info" role="status" style="margin-bottom:1.25rem">${icono('info')}<ul style="margin:0">${avisos.map((a) => `<li>${esc(a)}</li>`).join('')}</ul></div>` : ''}
      ${vacio ? `
        <div class="panel panel--gris vacio">
          ${icono('carrito')}
          <h2 class="titulo-seccion">Tu carrito está vacío</h2>
          <p class="texto-suave">Agrega productos para empezar tu compra.</p>
          <a class="boton boton--principal" href="productos.html">Ver productos</a>
        </div>` : `
        <div class="compra-grilla">
          <section aria-label="Productos en tu carrito">
            <ul class="lista-carrito">${estado.carrito.map(itemCarrito).join('')}</ul>
          </section>
          ${resumenPedido(`
            <button class="boton boton--principal boton--bloque" type="button" id="continuar-compra">Continuar con la compra</button>
            <a class="boton boton--secundario boton--bloque seguir-comprando" href="${urlCatalogo()}">${icono('izquierda')}Seguir comprando</a>
            <div style="text-align:center;margin-top:.5rem"><button class="boton-icono" type="button" id="vaciar">${icono('basura')}Vaciar carrito</button></div>
            <p class="texto-suave" style="margin-top:1rem;display:flex;gap:.5rem">${icono('candado')}Aceptamos todas las tarjetas, o paga en efectivo al retirar.</p>`)}
        </div>`}
    </div>`;
}
