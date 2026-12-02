/* ATHLETIX · Vista de cambiar la contraseña: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaSeguridad({ conGoogle }) {
  return marcoPerfil('seguridad', `
      <section class="panel" aria-labelledby="titulo-clave">
        <h2 id="titulo-clave">${conGoogle ? 'Crear una contraseña' : 'Cambiar contraseña'}</h2>
        ${conGoogle ? '<p class="texto-suave" style="margin-bottom:1rem">Ingresas con Google. Si creas una contraseña, también podrás entrar con tu correo.</p>' : ''}
        ${formularioNuevaClave('form-clave')}
      </section>`);
}
