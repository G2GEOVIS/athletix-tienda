/* ATHLETIX · Vista del centro de ayuda: arma el HTML con los datos que le pasa controladores/info.controlador.js */
'use strict';

function vistaAyuda() {
  return `
    <div class="contenedor pagina">
      <h1 class="titulo-pagina">Centro de ayuda</h1>
      <p class="subtitulo cabecera-pagina">Respuestas a las preguntas más frecuentes.</p>
      <div class="preguntas">
        ${AYUDA.map(([q, r], i) => `<details class="pregunta" ${i === 0 ? 'open' : ''}><summary>${q}</summary><p>${r}</p></details>`).join('')}
      </div>
      <div class="panel panel--gris" style="margin-top:2rem;max-width:48rem">
        <h2>¿Necesitas más ayuda?</h2>
        <p>Escríbenos a <a href="mailto:geovannymorocho621@gmail.com?subject=Consulta%20ATHLETIX">geovannymorocho621@gmail.com</a> y te respondemos de lunes a sábado, de 09:00 a 18:00.</p>
      </div>
    </div>`;
}
