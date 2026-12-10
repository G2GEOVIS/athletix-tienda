/* ATHLETIX · Vista del retiro en tienda: arma el HTML con los datos que le pasa controladores/compra.controlador.js */
'use strict';

/* Si la tienda tiene todo el carrito o qué le falta */
function disponibilidadTienda(id) {
  const f = faltantesEnTienda(id);
  if (!f.length) return `<span class="disponible disponible--si">${icono('check')}Tiene todo tu pedido</span>`;
  return `<span class="disponible disponible--no">${icono('alerta')}<span>No tiene todo: ${f.map((x) => `${esc(x.producto.nombre)}${x.talla ? ` talla ${esc(x.talla)}` : ''} (hay ${x.hay} de ${x.pide})`).join('; ')}</span></span>`;
}
/* Aviso con salidas cuando la tienda elegida no tiene todo: otra tienda o llevar lo que hay */
function avisoFaltantes(tienda, f) {
  const otras = tiendasConTodo().filter((t) => t !== tienda);
  return `
    <div class="alerta alerta--aviso faltantes" role="alert" id="aviso-faltantes">
      ${icono('alerta')}
      <div>
        <p><strong>${esc(nombreTiendaCorto(tienda))} no tiene todo lo de tu carrito.</strong> Cada pedido se retira en una sola tienda.</p>
        <ul>${f.map((x) => `<li>${esc(x.producto.nombre)}${x.talla ? `, talla ${esc(x.talla)}` : ''}: pediste ${x.pide} y hay ${x.hay}.</li>`).join('')}</ul>
        <div class="faltantes__botones">
          <button class="boton boton--principal" type="button" data-modificar-tienda="${tienda}">${icono('editar')}Modificar ${f.length === 1 ? 'el producto' : 'los productos'} en el carrito</button>
          ${otras.map((t) => `<button class="boton boton--secundario" type="button" data-usar-tienda="${t}">${icono('tienda')}Retirar en ${esc(nombreTiendaCorto(t))} (tiene todo)</button>`).join('')}
          <button class="boton boton--secundario" type="button" data-ajustar-tienda="${tienda}">Llevar solo lo que hay en ${esc(nombreTiendaCorto(tienda))}</button>
        </div>
      </div>
    </div>`;
}
function vistaRetiro({ recordada, e, c, fa }) {
  const otra = !!fa;
  // Primero la ciudad y luego las sucursales de esa ciudad
  const ciudades = [...new Set(estado.tiendas.map((t) => t.ciudad))];
  const elegida = estado.tiendas.find((t) => t.id === e.tienda);
  const ciudad = elegida ? elegida.ciudad : (ciudades.length === 1 ? ciudades[0] : '');
  const tipoFa = (fa && fa.tipo) || 'Cedula';
  return `
    <div class="contenedor pagina">
      ${pasos(2)}
      <h1 class="titulo-pagina cabecera-pagina">Retiro en tienda</h1>
      <p class="subtitulo" style="margin-bottom:1rem">Retiras tu pedido gratis en la tienda que elijas. Con los productos de tu carrito estará listo en aprox. <strong>${textoDuracion(minutosRetiro(estado.carrito))}</strong> y te avisamos por correo.</p>
      ${recordada ? `<p class="alerta alerta--info" style="margin-bottom:1rem">${icono('info')}<span>Usamos la última tienda que elegiste. Puedes cambiarla si quieres.</span></p>` : ''}
      <div class="compra-grilla">
        <form id="form-retiro" class="formulario" style="display:grid;gap:1.5rem" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          <div class="panel retiro-lugar">
          <fieldset class="retiro-ciudad">
            <legend class="leyenda-panel">1. ¿En qué ciudad lo retiras?</legend>
            <div class="opciones-ciudad">
              ${ciudades.map((cd) => `<label class="opcion-ciudad"><input type="radio" name="ciudad" value="${esc(cd)}" ${cd === ciudad ? 'checked' : ''}><span>${icono('ubicacion')}${esc(cd)} <span class="texto-suave">(${plural(estado.tiendas.filter((t) => t.ciudad === cd).length, 'tienda', 'tiendas')})</span></span></label>`).join('')}
            </div>
          </fieldset>
          <fieldset id="zona-sucursales" class="retiro-sucursal" ${ciudad ? '' : 'hidden'}>
            <legend class="leyenda-panel">2. Elige la tienda<span id="ciudad-elegida">${ciudad ? ` en ${esc(ciudad)}` : ''}</span></legend>
            <div class="opciones-tienda">
              ${estado.tiendas.map((t) => `
                <label class="opcion-tienda" data-ciudad="${esc(t.ciudad)}" ${t.ciudad === ciudad ? '' : 'hidden'}>
                  <input type="radio" name="tienda" value="${t.id}" ${t.id === e.tienda && t.ciudad === ciudad ? 'checked' : ''}>
                  <span class="opcion-tienda__cuerpo">
                    <span class="tienda__icono">${icono('ubicacion')}</span>
                    <span><strong>${esc(t.nombre)}</strong><span class="d-bloque">${esc(t.direccion)}, ${esc(t.ciudad)}</span><span class="d-bloque texto-suave">${esc(t.horario)}</span>${disponibilidadTienda(t.id)}</span>
                  </span>
                </label>`).join('')}
            </div>
          </fieldset>
          <p class="alerta alerta--info aviso-listo" id="aviso-listo" role="status" hidden></p>
          </div>

          <section class="panel" aria-labelledby="titulo-quien">
            <h2 id="titulo-quien">Quién retira y datos de tu factura</h2>
            <dl class="datos-lista">
              <dt>Nombre</dt><dd>${esc(c.nombres)} ${esc(c.apellidos)}</dd>
              <dt>${nombreDocumento(c.cedula, false)}</dt><dd>${esc(c.cedula)}</dd>
              <dt>Celular</dt><dd>${esc(c.telefono)}</dd>
              <dt>Correo</dt><dd>${esc(correoSesion())}</dd>
            </dl>
            <div style="margin-top:1rem">${campo({ id: 'direccion', etiqueta: 'Dirección de domicilio', ayuda: 'Calle principal, número y calle secundaria, ciudad. Aparece en tu factura.', valor: c.direccion || '', max: 150, extra: 'autocomplete="street-address"' })}</div>
            <fieldset class="factura-a" style="margin-top:1.25rem">
              <legend class="leyenda-panel">¿A nombre de quién va la factura?</legend>
              <div class="opciones-factura">
                <label class="opcion"><input type="radio" name="factura-a" value="yo" ${otra ? '' : 'checked'}> A mi nombre</label>
                <label class="opcion"><input type="radio" name="factura-a" value="otra" ${otra ? 'checked' : ''}> A nombre de otra persona o empresa</label>
              </div>
              <div id="datos-factura" class="datos-factura" ${otra ? '' : 'hidden'}>
                <p class="campo__ayuda">Usa estos datos si la factura es para alguien más, por ejemplo tu empresa o un familiar. Tú sigues siendo quien retira el pedido.</p>
                <div class="campo">
                  <label for="fa-tipo">Tipo de documento <span class="requerido" aria-hidden="true">*</span></label>
                  <select id="fa-tipo" name="fa-tipo">
                    <option value="Cedula" ${tipoFa === 'Cedula' ? 'selected' : ''}>Cédula</option>
                    <option value="RUC" ${tipoFa === 'RUC' ? 'selected' : ''}>RUC</option>
                    <option value="Pasaporte" ${tipoFa === 'Pasaporte' ? 'selected' : ''}>Pasaporte</option>
                  </select>
                </div>
                ${campo({ id: 'fa-identificacion', etiqueta: 'Número de documento', ayuda: 'Cédula: 10 números · RUC: 13 números terminado en 001 · Pasaporte: 5 a 20 letras y números', valor: fa ? fa.identificacion : '', max: 20, extra: 'autocomplete="off" autocapitalize="characters" spellcheck="false"' })}
                ${campo({ id: 'fa-nombre', etiqueta: 'Nombre completo o razón social', valor: fa ? fa.nombre : '', max: 120, extra: 'autocomplete="off"' })}
                ${campo({ id: 'fa-direccion', etiqueta: 'Dirección', ayuda: 'Calle principal, número y calle secundaria, ciudad', valor: fa ? fa.direccion : '', max: 150, extra: 'autocomplete="off"' })}
                ${campo({ id: 'fa-correo', etiqueta: 'Correo', tipo: 'email', ayuda: 'Aparece en la factura', valor: fa ? fa.correo : '', max: 120, extra: 'autocomplete="off" inputmode="email" autocapitalize="off" spellcheck="false"' })}
                ${campo({ id: 'fa-telefono', etiqueta: 'Teléfono', opcional: true, valor: fa ? fa.telefono : '', max: 15, extra: 'inputmode="tel" autocomplete="off"' })}
              </div>
            </fieldset>
            <p class="alerta alerta--info" style="margin-top:1.25rem">${icono('correo')}<span>Al pagar recibes la <strong>orden de pedido</strong> con tu número de pedido y un código de retiro de 6 caracteres. En la tienda presenta tu <strong>${nombreDocumento(c.cedula, false).toLowerCase()}</strong> y tu <strong>número de pedido</strong> (o el código) para verificar tu compra.</span></p>
          </section>
        </form>
        <div id="zona-resumen">${resumenPedido(botonesEntrega())}</div>
      </div>
    </div>`;
}
