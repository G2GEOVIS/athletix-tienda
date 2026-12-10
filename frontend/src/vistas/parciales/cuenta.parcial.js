/* ATHLETIX · Partes de HTML que comparten las pantallas de la cuenta: formularios, tarjeta del cliente y seguimiento */
'use strict';

/* ======================= Ingreso con Google ======================= */
const botonGoogle = () => (estado.googleActivo ? `
  <button class="boton boton--google boton--bloque" type="button" id="con-google">${GOOGLE_LOGO}Continuar con Google</button>
  <p class="separador-texto" style="margin-block:1.25rem">o con tu correo</p>` : '');
/* Campos compartidos por registro, completar perfil y editar perfil */
function camposDatosPersonales(v, { cedulaFija = false } = {}) {
  const extranjero = !!(v.pais && v.pais !== 'Ecuador');
  const telNacional = extranjero && v.telefono ? String(v.telefono).replace(codigoPais(v.pais), '') : (v.telefono || '');
  return `
    <div class="formulario__fila formulario__fila--doble">
      ${campo({ id: 'nombres', etiqueta: 'Nombres', ayuda: 'Solo letras, por ejemplo: Ana', valor: v.nombres || '', max: 60, extra: 'autocomplete="given-name" autocapitalize="words"' })}
      ${campo({ id: 'apellidos', etiqueta: 'Apellidos', ayuda: 'Solo letras, por ejemplo: Pérez', valor: v.apellidos || '', max: 60, extra: 'autocomplete="family-name" autocapitalize="words"' })}
    </div>
    ${cedulaFija ? '' : `
    <fieldset class="donde-vives">
      <legend>¿Dónde vives?</legend>
      <div class="donde-vives__opciones">
        <label class="opcion opcion--caja"><input type="radio" name="residencia" value="ecuador" ${extranjero ? '' : 'checked'}> <span>Ecuador</span></label>
        <label class="opcion opcion--caja"><input type="radio" name="residencia" value="otro" ${extranjero ? 'checked' : ''}> <span>Otro país</span></label>
      </div>
    </fieldset>
    <div class="campo" id="campo-pais" ${extranjero ? '' : 'hidden'}>
      <label for="pais">País <span class="requerido" aria-hidden="true">*</span></label>
      <select id="pais" autocomplete="country-name" aria-describedby="pais-error"><option value="">Elige tu país</option>${PAISES.map(([p, c]) => `<option value="${p}" ${p === v.pais ? 'selected' : ''}>${p} (${c})</option>`).join('')}</select>
      <p class="campo__error" id="pais-error" hidden>${icono('alerta')}<span></span></p>
    </div>`}
    <div class="formulario__fila formulario__fila--doble">
      ${cedulaFija
        ? `<div class="campo"><p style="font-weight:700">${extranjero ? 'Pasaporte' : 'Cédula'}</p><p class="campo-fijo">${esc(v.cedula)}${extranjero ? ` · ${esc(v.pais)}` : ''}</p><p class="campo__ayuda">${extranjero ? 'El pasaporte' : 'La cédula'} no se puede cambiar.</p></div>`
        : campo({ id: 'cedula', etiqueta: extranjero ? 'Pasaporte' : 'Cédula', ayuda: extranjero ? '5 a 20 letras y números, sin espacios' : '10 números, sin guion', valor: v.cedula || '', max: 20, extra: 'autocomplete="off" autocapitalize="characters" spellcheck="false"' + (extranjero ? '' : ' inputmode="numeric"') })}
      <div class="campo">
        <label for="telefono">Celular <span class="requerido" aria-hidden="true">*</span></label>
        <p class="campo__ayuda" id="telefono-ayuda">${extranjero ? 'Solo el número, sin el código del país' : '10 números, empieza con 09'}</p>
        <div class="campo-telefono"><span class="campo-telefono__codigo" id="codigo-pais" ${extranjero ? '' : 'hidden'} aria-hidden="true">${esc(codigoPais(v.pais))}</span>
          <input id="telefono" name="telefono" type="tel" value="${esc(telNacional)}" maxlength="15" required aria-required="true" aria-describedby="telefono-ayuda telefono-error" autocomplete="tel-national" inputmode="numeric" data-extranjero="${extranjero ? '1' : ''}" data-pais="${esc(v.pais || 'Ecuador')}"></div>
        <p class="campo__error" id="telefono-error" hidden>${icono('alerta')}<span></span></p>
      </div>
    </div>
    ${campo({ id: 'direccion', etiqueta: 'Dirección de domicilio', ayuda: extranjero ? 'Calle, número, ciudad y país. Aparece en tu factura.' : 'Calle principal, número y calle secundaria, ciudad. Aparece en tu factura.', valor: v.direccion || '', max: 150, extra: 'autocomplete="street-address"' })}`;
}
function formularioNuevaClave(idForm) {
  return `
    <form class="formulario" id="${idForm}" novalidate>
      <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
      ${campoClave({ id: 'nueva', etiqueta: 'Nueva contraseña', ayuda: 'Mínimo 8 caracteres, con letras, números y un carácter especial (! @ # $ % * ?)', autocomplete: 'new-password' })}
      ${campoClave({ id: 'nueva2', etiqueta: 'Confirmar nueva contraseña', autocomplete: 'new-password' })}
      <button class="boton boton--principal boton--bloque" type="submit">Guardar contraseña</button>
    </form>`;
}
const SECCIONES_PERFIL = [
  ['', 'Mis datos', 'usuario'],
  ['pagos', 'Métodos de pago', 'tarjeta'],
  ['seguridad', 'Contraseña', 'candado']
];
/* Nombre completo, correo y cédula del cliente, con sus iniciales */
function tarjetaCliente() {
  const c = estado.cliente || {};
  const completo = `${c.nombres || ''} ${c.apellidos || ''}`.trim();
  const iniciales = ((c.nombres || ' ')[0] + (c.apellidos || ' ')[0]).trim().toUpperCase();
  return `<div class="cliente-tarjeta cabecera-pagina">
      <span class="cliente-tarjeta__avatar" aria-hidden="true">${esc(iniciales)}</span>
      <div class="cliente-tarjeta__datos">
        <p class="cliente-tarjeta__nombre">${esc(completo)}${estado.rol ? ` <span class="insignia-rol">${esc(NOMBRE_ROL[estado.rol.rol] || estado.rol.rol)}${estado.rol.tienda_nombre ? ' · ' + esc(estado.rol.tienda_nombre.replace('ATHLETIX ', '')) : ''}</span>` : ''}</p>
        <p class="texto-suave">${esc(c.correo || correoSesion())}${c.cedula ? ` · ${nombreDocumento(c.cedula)} ${esc(c.cedula)}` : ''}${c.pais && c.pais !== 'Ecuador' ? ` · ${esc(c.pais)}` : ''}</p>
      </div>
    </div>`;
}
function marcoPerfil(actual, contenido) {
  return `
    <div class="contenedor pagina">
      <h1 class="titulo-pagina">Mi perfil</h1>
      ${tarjetaCliente()}
      <div class="perfil">
        <nav class="perfil__menu" aria-label="Secciones del perfil">
          <ul>
            ${SECCIONES_PERFIL.map(([r, t, i]) => `<li><a href="${ARCHIVO_PERFIL[r]}" ${r === actual ? 'aria-current="page"' : ''}>${icono(i)}${t}</a></li>`).join('')}
            <li><a href="pedidos.html">${icono('paquete')}Mis pedidos</a></li>
            ${estado.esAdmin ? `<li><a href="admin.html">${icono('ajustes')}Panel</a></li>` : ''}
            <li><button type="button" data-accion="cerrar-sesion">${icono('salir')}Cerrar sesión</button></li>
          </ul>
        </nav>
        <div class="perfil__contenido">${contenido}</div>
      </div>
    </div>`;
}
/* Campos de tarjeta (compartidos por el pago y el perfil) */
function camposTarjeta() {
  return `
    ${campo({ id: 'tarjeta', etiqueta: 'Número de tarjeta', ayuda: 'Normalmente 16 dígitos. Te mostramos la marca al escribir.', max: 23, extra: 'autocomplete="cc-number" inputmode="numeric" placeholder="0000 0000 0000 0000"' })}
    <p class="marca-tarjeta texto-suave" id="marca-tarjeta" aria-live="polite"></p>
    ${campo({ id: 'titular', etiqueta: 'Nombre del titular', ayuda: 'Como aparece en la tarjeta', max: 60, extra: 'autocomplete="cc-name" autocapitalize="characters"' })}
    <div class="formulario__fila formulario__fila--doble">
      ${campo({ id: 'vence', etiqueta: 'Vencimiento', ayuda: 'MM/AA', max: 5, extra: 'autocomplete="cc-exp" inputmode="numeric" placeholder="MM/AA"' })}
      ${campo({ id: 'cvv', etiqueta: 'CVV', tipo: 'password', ayuda: '3 dígitos al reverso', max: 3, extra: 'autocomplete="cc-csc" inputmode="numeric"' })}
    </div>`;
}
/* Aviso de seguridad del pago (no se cobra dinero */
function avisoTarjetasPrueba() {
  return `
    <section class="tarjetas-prueba" aria-labelledby="titulo-prueba">
      <h3 id="titulo-prueba">${icono('candado')}Pago seguro y simulado</h3>
      <p>Aceptamos todas las tarjetas de crédito y débito. Revisamos que el número sea válido, la fecha de vencimiento y el CVV. No se cobra dinero real y nunca guardamos el número completo ni el CVV: solo la marca y los últimos 4 dígitos.</p>
    </section>`;
}
/* ======================= Mis pedidos ======================= */
function seguimiento(estadoPedido) {
  if (estadoPedido === 'Cancelado') return '<p class="alerta" style="margin-top:.75rem">Este pedido fue cancelado; el pago se anuló.</p>';
  const etapa = ESTADOS.indexOf(estadoPedido);
  return `<ol class="seguimiento" aria-label="Estado del pedido: ${nombreEstado(estadoPedido)}">${ESTADOS.map((e, i) => `
    <li class="${i < etapa ? 'hecho' : i === etapa ? 'actual hecho' : ''}" ${i === etapa ? 'aria-current="step"' : ''}>
      <span class="seguimiento__punto">${i <= etapa ? icono('check') : ''}</span>${nombreEstado(e)}
    </li>`).join('')}</ol>`;
}
