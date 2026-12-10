/* ATHLETIX · Vista del panel de pedidos del administrador: arma el HTML con los datos que le pasa controladores/admin.controlador.js */
'use strict';

function vistaAdmin({ filtro, todos, cuenta, lista, resaltar, productosHtml }) {
  return `
    <div class="contenedor pagina">
      ${menuAdmin('pedidos')}
      <h1 class="titulo-pagina">Panel de pedidos</h1>
      <p class="subtitulo cabecera-pagina">${puede('atender') ? 'Cambia el estado de cada pedido. Con cada cambio (preparando, listo para retirar, retirado o cancelado) el cliente recibe un correo automáticamente.' : 'Consulta de los pedidos: tu rol puede verlos, pero no cambiar su estado.'}${estado.rol && estado.rol.tienda_nombre ? ` Ves solo los pedidos de ${esc(estado.rol.tienda_nombre)}.` : ''}</p>
      ${avisoStockBajo()}
      ${Api.correo.configurado() ? '' : `<p class="alerta" style="margin-bottom:1rem">${icono('alerta')}<span>El envío de correos no está configurado (falta la plantilla de EmailJS).</span></p>`}
      <nav class="filtro-estados" aria-label="Filtrar pedidos por estado">
        <a href="admin.html" ${!filtro ? 'aria-current="page"' : ''}>Todos (${todos.length})</a>
        ${ESTADOS.concat('Cancelado').map((e) => `<a href="admin.html?estado=${e}" ${filtro === e ? 'aria-current="page"' : ''}>${NOMBRE_ESTADO[e]} (${cuenta(e)})</a>`).join('')}
      </nav>
      ${!lista.length ? `<div class="panel panel--gris vacio">${icono('paquete')}<p>No hay pedidos${filtro ? ' en este estado' : ''}.</p></div>` : `
      <ul class="pedidos pedidos--panel">${lista.map((p) => `
        <li class="pedido${resaltar === p.id ? ' pedido--resaltado' : ''}" data-pedido="${p.id}" tabindex="-1">
          <div class="pedido__cabecera">
            <h2 class="pedido__numero">${esc(p.numero)}</h2>
            <span class="estado estado--${p.estado.toLowerCase()}">${nombreEstado(p.estado)}</span>
          </div>
          <p class="texto-suave">${fechaHora(p.creado_en)} · ${icono('tienda')} Retiro en ${esc(p.tienda)}</p>
          <dl class="datos-lista datos-lista--compacta" style="margin-top:.75rem">
            <dt>Cliente</dt><dd>${esc(p.cliente)} · ${nombreDocumento(p.cedula)} ${esc(p.cedula)}</dd>
            <dt>Contacto</dt><dd>${esc(p.correo)} · ${esc(p.telefono)}</dd>
            ${productosHtml(p)}
            <dt>Código</dt><dd><strong>${esc(p.codigoRetiro || '')}</strong> · listo aprox. ${p.horaEstimada ? fechaHora(p.horaEstimada) : ''}</dd>
            <dt>Pago</dt><dd>${esc(p.pagoTexto)}</dd>
            <dt>Total</dt><dd>${dinero(p.total)}</dd>
          </dl>
          <a class="enlace-pequeno" href="orden.html?pedido=${p.id}">${icono('documento')}Ver orden de pedido</a>
          ${!puede('atender') ? '' : SIGUIENTES[p.estado].length ? `
          <div class="cambio-estado" role="group" aria-labelledby="cambiar-${p.id}">
            <p id="cambiar-${p.id}" class="cambio-estado__titulo">Pasar a:</p>
            ${SIGUIENTES[p.estado].map((e) => `<button class="boton ${e === 'Cancelado' ? 'boton--peligro' : 'boton--principal'}" type="button" data-pedido-id="${p.id}" data-nuevo-estado="${e}">${e === 'Cancelado' ? 'Cancelar pedido' : nombreEstado(e)}</button>`).join('')}
          </div>` : `<p class="texto-suave" style="margin-top:1rem">${p.estado === 'Retirado' ? 'Pedido entregado: ya no cambia de estado.' : 'Pedido cancelado: el pago se anuló y el stock volvió.'}</p>`}
          <p class="texto-suave resultado-estado" aria-live="polite"></p>
        </li>`).join('')}
      </ul>`}
    </div>`;
}
