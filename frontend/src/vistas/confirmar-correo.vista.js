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
          <li>Volverás a la tienda con tu sesión iniciada.</li>
        </ol>
        <div id="zona-reenviar"></div>
        <a class="boton boton--texto" href="login.html">Ya lo confirmé, iniciar sesión</a>
      </div>
    </div>`;
}
