/* ATHLETIX · Vista de la orden de pedido: arma el HTML con los datos que le pasa controladores/compra.controlador.js */
'use strict';

function vistaOrden({ p, cli }) {
  return `
    <div class="contenedor pagina">
      <div class="botones-fila no-imprimir" style="margin-bottom:1rem">
        <a class="boton boton--texto" href="${estado.esAdmin && !p.esMio ? 'admin.html' : 'pedidos.html'}">${icono('izquierda')}Volver</a>
        <button class="boton boton--principal" type="button" id="descargar-factura">${icono('documento')}Descargar factura (PDF)</button>
        <button class="boton boton--secundario" type="button" id="imprimir">${icono('documento')}Imprimir orden</button>
      </div>
      <article class="panel orden-pedido" aria-labelledby="titulo-orden">
        <header class="orden-pedido__cabecera">
          <div><span class="logo logo--orden" aria-hidden="true">ATHLETIX</span><p class="texto-suave">Tienda deportiva en línea</p></div>
          <div class="orden-pedido__numero"><h1 id="titulo-orden">Orden de pedido</h1><p><strong>N.º ${esc(p.numero)}</strong></p><p class="texto-suave">${fechaHora(p.creado_en)}</p></div>
        </header>
        <div class="codigo-retiro codigo-retiro--orden">
          <span>Código de retiro</span><strong>${esc(p.codigoRetiro)}</strong>
          <span class="texto-suave">En la tienda presenta tu cédula y tu número de pedido (o este código).</span>
        </div>
        <div class="orden-pedido__grilla">
          <section aria-labelledby="orden-cliente"><h2 id="orden-cliente">Cliente</h2>
            <dl class="datos-lista datos-lista--compacta">
              <dt>Nombre</dt><dd>${esc(cli.nombres)} ${esc(cli.apellidos)}</dd>
              <dt>${nombreDocumento(cli.cedula, false)}</dt><dd>${esc(cli.cedula)}</dd>
              <dt>Celular</dt><dd>${esc(cli.telefono)}</dd>
              <dt>Dirección</dt><dd>${esc(cli.direccion || '—')}</dd>
              <dt>Correo</dt><dd>${esc(cli.correo || correoSesion())}</dd>
            </dl></section>
          ${p.facturaA ? `<section aria-labelledby="orden-factura"><h2 id="orden-factura">Factura a nombre de</h2>
            <dl class="datos-lista datos-lista--compacta">
              <dt>Nombre o razón social</dt><dd>${esc(p.facturaA.nombre)}</dd>
              <dt>${p.facturaA.tipo === 'Cedula' ? 'Cédula' : esc(p.facturaA.tipo)}</dt><dd>${esc(p.facturaA.identificacion)}</dd>
              <dt>Dirección</dt><dd>${esc(p.facturaA.direccion)}</dd>
              <dt>Correo</dt><dd>${esc(p.facturaA.correo)}</dd>
              ${p.facturaA.telefono ? `<dt>Teléfono</dt><dd>${esc(p.facturaA.telefono)}</dd>` : ''}
            </dl></section>` : ''}
          <section aria-labelledby="orden-entrega"><h2 id="orden-entrega">Retiro en tienda</h2>
            <dl class="datos-lista datos-lista--compacta">
              <dt>Tienda</dt><dd>${esc(p.tiendas.nombre)}</dd><dt>Dirección</dt><dd>${esc(p.tiendas.direccion)}</dd><dt>Horario</dt><dd>${esc(p.tiendas.horario)}</dd>
              <dt>Listo aprox.</dt><dd>${fechaHora(p.horaEstimada)}</dd>
              <dt>Estado</dt><dd>${esc(nombreEstado(p.estado))}</dd>
            </dl></section>
        </div>
        <h2>Productos que debes retirar</h2>
        <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Productos del pedido">
          <table class="tabla-orden">
            <thead><tr><th scope="col">Código</th><th scope="col">Producto</th><th scope="col">Talla</th><th scope="col" class="num">Cant.</th><th scope="col" class="num">P. unitario</th><th scope="col" class="num">Subtotal</th></tr></thead>
            <tbody>${p.detalle_pedido.map((d) => { const pr = productoPorDbId(d.producto_id); return `<tr><td>${esc(d.producto_id)}</td><td>${esc(pr ? pr.nombre : d.producto_id)}</td><td>${esc(d.talla || 'Única')}</td><td class="num">${d.cantidad}</td><td class="num">${dinero(d.precio_unitario)}</td><td class="num">${dinero(d.precio_unitario * d.cantidad)}</td></tr>`; }).join('')}</tbody>
            <tfoot>
              <tr><th scope="row" colspan="5">Subtotal</th><td class="num">${dinero(p.subtotal)}</td></tr>
              <tr><th scope="row" colspan="5">IVA (15 %)</th><td class="num">${dinero(p.iva)}</td></tr>
              <tr><th scope="row" colspan="5">Retiro en tienda</th><td class="num">Gratis</td></tr>
              <tr class="tabla-orden__total"><th scope="row" colspan="5">Total pagado</th><td class="num">${dinero(p.total)}</td></tr>
            </tfoot>
          </table>
        </div>
        <p style="margin-top:1rem"><strong>Pago:</strong> ${esc(p.pagoTexto)} · ${esc(p.pago ? p.pago.estado : '')} · ${p.pago ? fechaHora(p.pago.fecha) : ''}</p>
        <p class="texto-suave" style="margin-top:.5rem">Orden de pedido: no reemplaza a la factura, que te llega por correo en PDF.</p>
      </article>
    </div>`;
}
