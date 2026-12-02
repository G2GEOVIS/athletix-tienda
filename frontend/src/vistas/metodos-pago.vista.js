/* ATHLETIX · Vista de los métodos de pago: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaPagos({ lista }) {
  return marcoPerfil('pagos', `
      <section class="panel" aria-labelledby="titulo-pagos">
        <div class="cabecera-seccion"><h2 id="titulo-pagos">Métodos de pago</h2>
          <button class="boton boton--principal" type="button" id="nueva-tarjeta">${icono('mas')}Agregar tarjeta</button></div>
        <p class="texto-suave" style="margin-bottom:1rem">${icono('candado')} Por seguridad solo guardamos la marca, los últimos 4 dígitos y la fecha de vencimiento. Nunca guardamos el número completo ni el CVV.</p>
        ${lista.length ? `<ul class="tarjetas-lista">${lista.map((t) => `
          <li class="tarjeta-dato">
            <div class="tarjeta-dato__info">${icono('tarjeta')}<div><p><strong>${t.marca} •••• ${t.ultimos4}</strong></p>
              <p class="texto-suave">${esc(t.titular)} · Vence ${String(t.mes_vence).padStart(2, '0')}/${String(t.anio_vence).slice(2)}</p></div></div>
            <button class="boton-icono" type="button" data-borrar-tarjeta="${t.id}">${icono('basura')}Quitar<span class="solo-lector"> ${t.marca} terminada en ${t.ultimos4}</span></button>
          </li>`).join('')}</ul>` : `<div class="panel panel--gris vacio">${icono('tarjeta')}<p>No tienes tarjetas guardadas. Se guardan al pagar o desde aquí.</p></div>`}
      </section>`);
}
