/* ATHLETIX · Vista del pago: arma el HTML con los datos que le pasa controladores/compra.controlador.js */
'use strict';

function vistaPago({ avisos, tienda, total, tarjetas, entrega, faltan = [] }) {
  return `
    <div class="contenedor pagina">
      ${pasos(3)}
      <h1 class="titulo-pagina cabecera-pagina">Pago</h1>
      ${avisos.length ? `<div class="alerta alerta--info" role="status" style="margin-bottom:1.25rem">${icono('info')}<ul style="margin:0">${avisos.map((a) => `<li>${esc(a)}</li>`).join('')}</ul></div>` : ''}
      ${faltan.length ? avisoFaltantes(tienda.id, faltan) : ''}
      <div class="compra-grilla">
        <section class="panel" aria-labelledby="titulo-pago" id="zona-pago">
          <h2 id="titulo-pago">¿Cómo quieres pagar?</h2>
          <form class="formulario" id="form-pago" novalidate>
            <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
            <fieldset class="formas-pago">
              <legend class="solo-lector">Forma de pago</legend>
              <label class="opcion opcion--caja"><input type="radio" name="forma" value="tarjeta" checked> ${icono('tarjeta')}<span><strong>Tarjeta de crédito o débito</strong><span class="texto-suave d-bloque">Aceptamos todas las tarjetas</span></span></label>
              <label class="opcion opcion--caja"><input type="radio" name="forma" value="tienda"> ${icono('tienda')}<span><strong>Efectivo en la tienda al retirar</strong><span class="texto-suave d-bloque">Pagas en efectivo en la caja de ${esc(tienda.nombre)} cuando retiras tu pedido</span></span></label>
            </fieldset>
            <div id="pago-en-tienda" hidden>
              <p class="alerta alerta--info">${icono('info')}<span>Reservamos tus productos y los preparamos igual. Pagas <strong>${dinero(total)} en efectivo</strong> en la caja cuando retires tu pedido, presentando tu cédula y tu número de pedido.</span></p>
            </div>
            <div id="pago-tarjeta" class="formulario">
              ${avisoTarjetasPrueba()}
              ${tarjetas.length ? `
              <fieldset class="grupo-tarjetas">
                <legend style="font-weight:700;margin-bottom:.5rem">Elige la tarjeta</legend>
                ${tarjetas.map((t, i) => `<label class="opcion opcion--caja"><input type="radio" name="metodo" value="${t.id}" ${i === 0 ? 'checked' : ''}> ${icono('tarjeta')}<span>${t.marca} •••• ${t.ultimos4} <span class="texto-suave">· vence ${String(t.mes_vence).padStart(2, '0')}/${String(t.anio_vence).slice(2)}</span></span></label>`).join('')}
                <label class="opcion opcion--caja"><input type="radio" name="metodo" value="nueva"> ${icono('mas')}<span>Usar otra tarjeta</span></label>
              </fieldset>
              <div id="cvv-guardada">${campo({ id: 'cvv-g', etiqueta: 'CVV de la tarjeta elegida', tipo: 'password', ayuda: '3 dígitos al reverso', max: 3, extra: 'autocomplete="cc-csc" inputmode="numeric"' })}</div>` : ''}
              <div id="tarjeta-nueva" ${tarjetas.length ? 'hidden' : ''}>
                <div class="formulario">${camposTarjeta()}</div>
              </div>
            </div>

            <p class="alerta alerta--info" id="nota-tarjeta">${icono('candado')}<span>Pago simulado: no se cobra dinero real. <strong>Una vez pagado, el pedido no se puede modificar.</strong></span></p>
            <button class="boton boton--principal boton--bloque" type="submit" id="boton-pagar">${icono('candado')}Pagar ${dinero(total)}</button>
            <a class="boton boton--texto" href="retiro.html">${icono('izquierda')}Volver a elegir tienda</a>
          </form>
        </section>
        ${resumenPedido(`<div class="tienda" style="margin-top:1rem;background:var(--blanco)"><span class="tienda__icono">${icono('ubicacion')}</span><div>${textoEntrega(entrega, tienda)}</div></div>`)}
      </div>
    </div>`;
}
