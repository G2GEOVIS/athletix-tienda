/* ATHLETIX · Vista de Mis favoritos: arma el HTML con los datos que le pasa controladores/carrito.controlador.js */
'use strict';

function vistaFavoritos({ lista }) {
  return `
    <div class="contenedor pagina">
      <nav class="migas" aria-label="Ruta de navegación"><ol><li><a href="index.html">Inicio</a></li><li><span aria-current="page">Mis favoritos</span></li></ol></nav>
      <div class="cabecera-pagina">
        <h1 class="titulo-pagina">Mis favoritos</h1>
        <p class="subtitulo">${lista.length ? `${plural(lista.length, 'producto guardado', 'productos guardados')}. Pulsa el corazón para quitar uno.` : 'Guarda productos con el corazón para verlos aquí más tarde.'}</p>
      </div>
      ${lista.length ? `<div class="botones-fila" style="margin-bottom:1.25rem"><button class="boton boton--principal" type="button" id="todo-al-carrito">${icono('carrito')}Agregar todos al carrito</button></div>
        <ul class="grilla-productos">${lista.map(tarjetaProducto).join('')}</ul>`
        : `<div class="vacio panel">${icono('corazon')}<p>Todavía no tienes favoritos.</p><a class="boton boton--principal" href="productos.html">Ver productos</a></div>`}
    </div>`;
}
