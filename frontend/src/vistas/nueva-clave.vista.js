/* ATHLETIX · Vista de la nueva contraseña: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaNuevaClave() {
  return `<div class="contenedor pagina"><div class="panel formulario-centro">
      <h1 class="titulo-pagina">Crea tu nueva contraseña</h1>
      <p class="subtitulo cabecera-pagina">Cuenta: ${esc(correoSesion())}</p>
      ${formularioNuevaClave('form-nueva')}</div></div>`;
}
