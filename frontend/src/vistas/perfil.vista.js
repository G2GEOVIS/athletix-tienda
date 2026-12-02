/* ATHLETIX · Vista de Mi perfil: arma el HTML con los datos que le pasa controladores/cuenta.controlador.js */
'use strict';

function vistaPerfil({ c }) {
  return marcoPerfil('', `
      <section class="panel" aria-labelledby="titulo-datos">
        <h2 id="titulo-datos">Mis datos</h2>
        <form class="formulario" id="form-datos" novalidate>
          <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
          ${camposDatosPersonales(c, { cedulaFija: true })}
          <div class="campo"><p style="font-weight:700">Correo electrónico</p><p class="campo-fijo">${esc(correoSesion())}</p>
            <p class="campo__ayuda">Es el correo de tu cuenta y donde te avisamos de tus pedidos.</p></div>
          <p class="texto-suave">Cliente desde el ${fecha(c.creado_en)}.</p>
          <button class="boton boton--principal" type="submit">Guardar cambios</button>
        </form>
      </section>`);
}
