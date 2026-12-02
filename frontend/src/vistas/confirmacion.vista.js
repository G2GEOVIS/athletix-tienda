/* ATHLETIX · Vista de la confirmación de compra: arma el HTML con los datos que le pasa controladores/compra.controlador.js */
'use strict';

function vistaConfirmacion({ p }) {
  return `
    <div class="contenedor pagina">
      ${pasos(4)}
      <div class="panel centro">
        <div class="icono-exito"><span>${icono('check')}</span></div>
        <h1 class="titulo-pagina">¡Compra realizada con éxito!</h1>
        <p class="subtitulo">Gracias por tu compra, ${esc(nombreCliente())}. Te enviamos la orden de pedido a <strong>${esc(correoSesion())}</strong>.</p>
        <p class="numero-pedido">Pedido N.º ${esc(p.numero)}</p>
        <div class="codigo-retiro" role="group" aria-label="Código de retiro">
          <span>Tu código de retiro</span>
          <strong>${esc(p.codigoRetiro)}</strong>
          <span class="texto-suave">En la tienda presenta tu cédula y tu número de pedido (o este código)</span>
        </div>
        <dl class="datos-lista panel panel--gris detalle-pedido">
          <dt>Productos</dt><dd>${plural(p.detalle_pedido.reduce((s, d) => s + d.cantidad, 0), 'producto', 'productos')}</dd>
          <dt>Total pagado</dt><dd>${dinero(p.total)}</dd>
          <dt>Pago</dt><dd>${esc(p.pagoTexto)} · ${esc(p.pago ? p.pago.estado : 'Aprobado')}</dd>
          <dt>Retiro en</dt><dd>${esc(p.tiendas.nombre)} · ${esc(p.tiendas.direccion)}</dd>
          <dt>Listo aprox.</dt><dd>${horaCorta(p.horaEstimada)} (en ${textoDuracion(Math.max(60, Math.round((new Date(p.horaEstimada) - new Date(p.creado_en)) / 60000)))})</dd>
        </dl>
        <div class="botones-fila" style="margin-top:1.5rem">
          <a class="boton boton--principal" href="orden.html?pedido=${p.id}">${icono('documento')}Ver orden de pedido</a>
          <a class="boton boton--secundario" href="pedidos.html">${icono('paquete')}Ver mis pedidos</a>
        </div>
        <a class="boton boton--texto boton--bloque seguir-comprando" style="margin-top:.75rem" href="${urlCatalogo()}">Seguir comprando</a>
      </div>
    </div>`;
}
