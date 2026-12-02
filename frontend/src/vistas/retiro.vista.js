/* ATHLETIX · Vista del retiro en tienda: arma el HTML con los datos que le pasa controladores/compra.controlador.js */
'use strict';

function vistaRetiro({ recordada, e, c }) {
  return `
    <div class="contenedor pagina">
      ${pasos(2)}
      <h1 class="titulo-pagina cabecera-pagina">Retiro en tienda</h1>
      <p class="subtitulo" style="margin-bottom:1rem">Retiras tu pedido gratis en la tienda que elijas. Con los productos de tu carrito estará listo en aprox. <strong>${textoDuracion(minutosRetiro(estado.carrito))}</strong> y te avisamos por correo.</p>
      ${recordada ? `<p class="alerta alerta--info" style="margin-bottom:1rem">${icono('info')}<span>Usamos la última tienda que elegiste. Puedes cambiarla si quieres.</span></p>` : ''}
      <div class="compra-grilla">
        <form id="form-retiro" class="formulario" style="display:grid;gap:1.5rem" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          <fieldset class="panel">
            <legend class="leyenda-panel">¿En qué tienda lo retiras?</legend>
            <div class="opciones-tienda">
              ${estado.tiendas.map((t) => `
                <label class="opcion-tienda">
                  <input type="radio" name="tienda" value="${t.id}" ${t.id === e.tienda ? 'checked' : ''}>
                  <span class="opcion-tienda__cuerpo">
                    <span class="tienda__icono">${icono('ubicacion')}</span>
                    <span><strong>${esc(t.nombre)}</strong><span class="d-bloque">${esc(t.direccion)}, ${esc(t.ciudad)}</span><span class="d-bloque texto-suave">${esc(t.horario)}</span></span>
                  </span>
                </label>`).join('')}
            </div>
          </fieldset>

          <section class="panel" aria-labelledby="titulo-quien">
            <h2 id="titulo-quien">Quién retira y datos de tu factura</h2>
            <dl class="datos-lista">
              <dt>Nombre</dt><dd>${esc(c.nombres)} ${esc(c.apellidos)}</dd>
              <dt>${nombreDocumento(c.cedula, false)}</dt><dd>${esc(c.cedula)}</dd>
              <dt>Celular</dt><dd>${esc(c.telefono)}</dd>
              <dt>Correo</dt><dd>${esc(correoSesion())}</dd>
            </dl>
            <div style="margin-top:1rem">${campo({ id: 'direccion', etiqueta: 'Dirección de domicilio', ayuda: 'Calle principal, número y calle secundaria, ciudad. Aparece en tu factura.', valor: c.direccion || '', max: 150, extra: 'autocomplete="street-address"' })}</div>
            <p class="alerta alerta--info" style="margin-top:1.25rem">${icono('correo')}<span>Al pagar recibes la <strong>orden de pedido</strong> con tu número de pedido y un código de retiro de 6 caracteres. En la tienda presenta tu <strong>${nombreDocumento(c.cedula, false).toLowerCase()}</strong> y tu <strong>número de pedido</strong> (o el código) para verificar tu compra.</span></p>
          </section>
        </form>
        <div id="zona-resumen">${resumenPedido(botonesEntrega())}</div>
      </div>
    </div>`;
}
