/* ATHLETIX · Vista de completar el perfil: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaCompletarPerfil({ v }) {
  return `
    <div class="contenedor pagina">
      <div class="panel formulario-centro" style="max-width:46rem">
        <h1 class="titulo-pagina">Completa tu perfil</h1>
        <p class="subtitulo cabecera-pagina">Necesitamos estos datos para preparar tus pedidos. Al retirarlos te pediremos tu cédula.</p>
        <p class="texto-suave" style="margin-bottom:1rem">Cuenta: <strong>${esc(correoSesion())}</strong></p>
        <form class="formulario" id="form-completar" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          ${camposDatosPersonales(v)}
          <button class="boton boton--principal boton--bloque" type="submit">Guardar y continuar</button>
        </form>
      </div>
    </div>`;
}
