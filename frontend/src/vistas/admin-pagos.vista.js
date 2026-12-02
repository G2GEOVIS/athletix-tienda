/* ATHLETIX · Vista de los pagos del administrador: arma el HTML con los datos que le pasa controladores/admin.controlador.js */
'use strict';

function vistaAdminPagos({ lista, total }) {
  return `
    <div class="contenedor pagina">
      ${menuAdmin('pagos')}
      <h1 class="titulo-pagina">Pagos</h1>
      <p class="subtitulo cabecera-pagina">Cada pago, con tarjeta o en efectivo al retirar, queda guardado en la tabla PAGO de la base de datos. Los pagos con tarjeta son simulados.</p>
      <dl class="tarjetas-resumen">
        <div><dt>Pagos registrados</dt><dd>${lista.length}</dd></div>
        <div><dt>Aprobados</dt><dd>${lista.filter((g) => g.estado === 'Aprobado').length}</dd></div>
        <div><dt>Anulados</dt><dd>${lista.filter((g) => g.estado === 'Anulado').length}</dd></div>
        <div><dt>Total aprobado</dt><dd>${dinero(total)}</dd></div>
      </dl>
      ${!lista.length ? `<div class="panel panel--gris vacio">${icono('tarjeta')}<p>Todavía no hay pagos.</p></div>` : `
      <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Pagos registrados">
        <table class="tabla-admin">
          <thead><tr><th scope="col">N.º</th><th scope="col">Fecha</th><th scope="col">Pedido</th><th scope="col">Cliente</th><th scope="col">Tarjeta</th><th scope="col" class="num">Monto</th><th scope="col">Estado</th></tr></thead>
          <tbody>${lista.map((g) => `<tr><td>${g.codigo}</td><td>${fechaHora(g.fecha)}</td><td><a href="orden.html?pedido=${g.pedido}">${esc(g.numeroPedido)}</a></td><td>${esc(g.cliente)}</td><td>${esc(g.detalle)}</td><td class="num">${dinero(g.monto)}</td><td><span class="estado ${g.estado === 'Aprobado' ? 'estado--listo' : 'estado--cancelado'}">${esc(g.estado)}</span></td></tr>`).join('')}</tbody>
        </table>
      </div>`}
    </div>`;
}
