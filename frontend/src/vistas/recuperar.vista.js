/* ATHLETIX · Vista de recuperar la contraseña: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaRecuperar() {
  return `
    <div class="contenedor pagina">
      <div class="panel formulario-centro">
        <h1 class="titulo-pagina">Recuperar contraseña</h1>
        <p class="subtitulo cabecera-pagina">Escribe el correo de tu cuenta y te enviaremos un enlace para crear una contraseña nueva.</p>
        <form class="formulario" id="form-recuperar" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          ${campo({ id: 'correo-rec', etiqueta: 'Correo electrónico', tipo: 'email', extra: 'autocomplete="email" inputmode="email" autocapitalize="off"' })}
          <button class="boton boton--principal boton--bloque" type="submit">Enviar enlace</button>
          <a class="boton boton--texto" href="login.html">${icono('izquierda')}Volver a iniciar sesión</a>
        </form>
      </div>
    </div>`;
}
