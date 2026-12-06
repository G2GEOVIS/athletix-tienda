/* ATHLETIX · Vista de la confirmación de compra: arma el HTML con los datos que le pasa controladores/compra.controlador.js */
'use strict';

function vistaConfirmacion({ p }) {
  const efectivo = /^Efectivo/.test(p.pagoTexto || '');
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
        <ul class="datos-clave" aria-label="Lo que necesitas para retirar tu pedido">
          <li class="dato-clave">
            <span class="dato-clave__icono">${icono('dinero')}</span>
            <span class="dato-clave__titulo">${efectivo ? 'Total a pagar al retirar' : 'Total pagado'}</span>
            <strong class="dato-clave__valor">${dinero(p.total)}</strong>
            <span class="texto-suave">${efectivo ? 'En efectivo, en la caja de la tienda' : esc(p.pagoTexto)}</span>
          </li>
          <li class="dato-clave">
            <span class="dato-clave__icono">${icono('tienda')}</span>
            <span class="dato-clave__titulo">Retiras en</span>
            <strong class="dato-clave__valor dato-clave__valor--texto">${esc(p.tiendas.nombre)}</strong>
            <span class="texto-suave">${esc(p.tiendas.direccion)}${p.tiendas.ciudad ? `, ${esc(p.tiendas.ciudad)}` : ''}</span>
          </li>
          <li class="dato-clave">
            <span class="dato-clave__icono">${icono('reloj')}</span>
            <span class="dato-clave__titulo">Listo desde</span>
            <strong class="dato-clave__valor">${diaRetiro(p.horaEstimada, { corto: true })}</strong>
            <span class="texto-suave">${p.tiendas.horario ? `Horario de la tienda: ${esc(p.tiendas.horario)}` : `En unos ${textoDuracion(Math.max(60, Math.round((new Date(p.horaEstimada) - new Date(p.creado_en)) / 60000)))}`}</span>
          </li>
        </ul>
        <dl class="datos-lista panel panel--gris detalle-pedido">
          <dt>Productos</dt><dd>${plural(p.detalle_pedido.reduce((s, d) => s + d.cantidad, 0), 'producto', 'productos')}</dd>
          <dt>Pago</dt><dd>${esc(p.pagoTexto)} · ${esc(p.pago ? p.pago.estado : 'Aprobado')}</dd>
        </dl>
        <div class="botones-fila" style="margin-top:1.5rem">
          <a class="boton boton--principal" href="orden.html?pedido=${p.id}">${icono('documento')}Ver orden de pedido</a>
          <a class="boton boton--secundario" href="pedidos.html">${icono('paquete')}Ver mis pedidos</a>
        </div>
        <a class="boton boton--texto boton--bloque seguir-comprando" style="margin-top:.75rem" href="${urlCatalogo()}">Seguir comprando</a>
      </div>
    </div>`;
}
