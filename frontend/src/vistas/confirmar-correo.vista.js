/* ATHLETIX · Vista de confirmar el correo: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaVerificaCorreo({ correo }) {
  return `
    <div class="contenedor pagina">
      <div class="panel centro" style="max-width:38rem">
        <div class="icono-exito"><span>${icono('correo')}</span></div>
        <h1 class="titulo-pagina">Revisa tu correo</h1>
        <p class="subtitulo">Te enviamos un enlace de confirmación a <strong>${esc(correo)}</strong>.</p>
        <ol class="lista-pasos">
          <li>Abre el correo de ATHLETIX (revisa también spam o promociones).</li>
          <li>Pulsa el enlace <strong>Confirmar mi correo</strong>.</li>
          <li>Vuelve a esta página: si confirmaste en este navegador, seguimos solos donde te quedaste.</li>
        </ol>
        <form id="form-ya-confirme" class="formulario ya-confirme" novalidate>
          <h2 class="ya-confirme__titulo">¿Ya confirmaste tu correo en otro dispositivo?</h2>
          <p class="texto-suave">Escribe tu contraseña y seguimos donde te quedaste, sin volver a escribir tu correo.</p>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          <input type="email" name="usuario" autocomplete="username" value="${esc(correo)}" class="solo-lector" tabindex="-1" aria-hidden="true" readonly>
          ${campoClave({ id: 'clave-c', etiqueta: 'Contraseña' })}
          <button class="boton boton--principal boton--bloque" type="submit">${icono('check')}Ya lo confirmé, continuar</button>
        </form>
        <div id="zona-reenviar"></div>
      </div>
    </div>`;
}
