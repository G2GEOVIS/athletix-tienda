/* ATHLETIX · Vista del inicio de sesión: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaIngresar({ volver }) {
  return `
    <div class="contenedor pagina">
      <div class="panel formulario-centro">
        <h1 class="titulo-pagina">Inicia sesión</h1>
        <p class="subtitulo cabecera-pagina">${volver === 'retiro.html' ? 'Ingresa con tu cuenta para finalizar tu compra.' : favoritoPendiente() || /^favoritos\.html/.test(volver) ? 'Ingresa con tu cuenta para guardar tus favoritos. Así no se pierden aunque borres el historial o cambies de dispositivo.' : 'Ingresa para comprar y ver tus pedidos.'}</p>
        ${botonGoogle()}
        <form class="formulario" id="form-ingresar" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          ${campo({ id: 'correo', etiqueta: 'Correo electrónico', tipo: 'email', extra: 'autocomplete="email" inputmode="email" autocapitalize="off" spellcheck="false"' })}
          ${atajosCorreo('correo')}
          ${campoClave({ id: 'clave', etiqueta: 'Contraseña' })}
          <button class="boton boton--principal boton--bloque" type="submit">Ingresar</button>
          <a class="boton boton--texto" href="recuperar.html">¿Olvidaste tu contraseña?</a>
        </form>
        <div id="zona-reenviar"></div>
        <p class="separador-texto" style="margin-block:1.25rem">¿No tienes cuenta?</p>
        <a class="boton boton--secundario boton--bloque" href="${conVolver('registro.html', volver)}">Crear cuenta</a>
      </div>
    </div>`;
}
