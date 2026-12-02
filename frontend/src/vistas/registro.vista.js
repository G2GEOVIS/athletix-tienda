/* ATHLETIX · Vista del registro: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaRegistro({ correoInicial, volver }) {
  return `
    <div class="contenedor pagina">
      <div class="panel formulario-centro" style="max-width:46rem">
        <h1 class="titulo-pagina">Crea tu cuenta</h1>
        <p class="subtitulo cabecera-pagina">Los campos con <span class="requerido">*</span> son obligatorios. Te enviaremos un correo para confirmar que es tuyo.</p>
        ${botonGoogle()}
        <form class="formulario" id="form-registro" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          ${camposDatosPersonales({})}
          <div>${campo({ id: 'correo-r', etiqueta: 'Correo electrónico', tipo: 'email', valor: correoInicial, ayuda: 'Usa un correo al que tengas acceso: ahí te llegará la confirmación y el aviso de tus pedidos.', extra: 'autocomplete="email" inputmode="email" autocapitalize="off" spellcheck="false"' })}<div style="margin-top:.5rem">${atajosCorreo('correo-r')}</div></div>
          <div class="formulario__fila formulario__fila--doble">
            ${campoClave({ id: 'clave-r', etiqueta: 'Contraseña', ayuda: 'Mínimo 8 caracteres, con letras, números y un carácter especial (! @ # $ % * ?)', autocomplete: 'new-password' })}
            ${campoClave({ id: 'clave-r2', etiqueta: 'Confirmar contraseña', ayuda: 'Escríbela otra vez', autocomplete: 'new-password' })}
          </div>
          <button class="boton boton--principal boton--bloque" type="submit">Crear cuenta</button>
        </form>
        <p class="separador-texto" style="margin-block:1.25rem">¿Ya tienes cuenta?</p>
        <a class="boton boton--secundario boton--bloque" href="${conVolver('login.html', volver)}">Iniciar sesión</a>
      </div>
    </div>`;
}
