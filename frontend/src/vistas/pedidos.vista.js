/* ATHLETIX · Vista de Mis pedidos: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaPedidos({ mios, botonResena }) {
  return `
    <div class="contenedor pagina">
      <h1 class="titulo-pagina">Mis pedidos</h1>
      <p class="subtitulo">Todas tus compras, de la más reciente a la más antigua, y en qué etapa está cada una.</p>
      <p style="color:var(--verde);font-weight:700;margin-block:.75rem 1.5rem">${mios.length ? `Has realizado ${plural(mios.length, 'pedido', 'pedidos')}` : ''}</p>
      ${!mios.length ? `
        <div class="panel panel--gris vacio">${icono('paquete')}<h2 class="titulo-seccion">Aún no tienes pedidos</h2><p class="texto-suave">Cuando compres, tus pedidos aparecerán aquí.</p><a class="boton boton--principal" href="productos.html">Ver productos</a></div>` : `
        <ul class="pedidos">${mios.map((p) => `
          <li class="pedido">
            <div class="pedido__cabecera">
              <h2 class="pedido__numero">Pedido N.º ${esc(p.numero)}</h2>
              <span class="estado estado--${p.estado.toLowerCase()}">${nombreEstado(p.estado)}</span>
            </div>
            <p class="texto-suave" style="margin-top:.25rem">${fechaHora(p.creado_en)}</p>
            <ul class="pedido__productos">${p.detalle_pedido.map((d) => { const pr = productoPorDbId(d.producto_id); return `<li class="pedido__producto">${pr ? `<a class="pedido__foto" href="producto.html?id=${pr.id}" tabindex="-1" aria-hidden="true">${foto(img(pr), { ancho: 500, alto: 500, sizes: 96 })}</a>` : '<span class="pedido__foto"></span>'}<span class="pedido__info"><span class="pedido__nombre">${pr ? `<a href="producto.html?id=${pr.id}">${esc(pr.nombre)}</a>` : 'Producto'}</span><span class="texto-suave">${d.cantidad} × ${dinero(d.precio_unitario)}${d.talla ? ` · Talla ${esc(d.talla)}` : ''} · <strong>${dinero(d.precio_unitario * d.cantidad)}</strong></span></span><span class="pedido__resena">${botonResena(p, d, pr)}</span></li>`; }).join('')}</ul>
            <dl class="datos-lista datos-lista--compacta">
              <dt>Subtotal</dt><dd>${dinero(p.subtotal)}</dd>
              <dt>IVA</dt><dd>${dinero(p.iva)}</dd>
              <dt>Total</dt><dd>${dinero(p.total)}</dd>
              <dt>Retiro en</dt><dd>${esc(p.tiendas ? p.tiendas.nombre : '')}</dd>
              <dt>Código</dt><dd><strong>${esc(p.codigoRetiro || '')}</strong></dd>
              <dt>Pago</dt><dd>${esc(p.pagoTexto)}${p.pago && p.pago.estado === 'Anulado' ? ' (anulado)' : ''}</dd>
            </dl>
            ${seguimiento(p.estado)}
            <div class="botones-fila" style="margin-top:1rem">
              <a class="boton boton--secundario boton--chico" href="orden.html?pedido=${p.id}">${icono('documento')}Orden de pedido</a>
              <button class="boton boton--secundario boton--chico" type="button" data-recomprar="${esc(p.id)}">${icono('carrito')}Volver a comprar<span class="solo-lector"> lo del pedido ${esc(p.numero)}</span></button>
            </div>
          </li>`).join('')}
        </ul>
        <p class="texto-suave" style="margin-top:1rem">Te enviaremos un correo a ${esc(correoSesion())} cada vez que tu pedido cambie de estado y cuando esté listo para retirar.</p>`}
    </div>`;
}
