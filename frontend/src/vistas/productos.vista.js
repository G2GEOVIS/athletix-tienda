/* ATHLETIX · Vista del catálogo: arma el HTML con los datos que le pasa controladores/producto.controlador.js */
'use strict';

function vistaProductos({ f, radio }) {
  return `
    <div class="contenedor pagina">
      <nav class="migas" aria-label="Ruta de navegación"><ol><li><a href="index.html">Inicio</a></li><li><span aria-current="page">Productos</span></li></ol></nav>
      <div class="cabecera-pagina resultados__info">
        <h1 class="titulo-pagina" id="titulo-catalogo">${tituloCatalogo(f)}</h1>
        <div class="resultados__orden">
          <p class="texto-suave" id="conteo" aria-live="polite">${plural(f.lista.length, 'producto', 'productos')}</p>
          <label class="orden"><span>Ordenar por</span>
            <select id="orden">${Object.entries(ORDENES).map(([k, [t]]) => `<option value="${k}" ${k === f.orden ? 'selected' : ''}>${t}</option>`).join('')}</select>
          </label>
        </div>
      </div>
      <div class="catalogo">
        <aside class="filtros" aria-label="Filtros">
          <form class="filtros__cuerpo" id="filtros-cuerpo">
            <fieldset class="grupo-filtro grupo-filtro--categoria">
              <legend>Categoría</legend>
              <div class="grupo-filtro__opciones">${radio('cat', 'todas', 'Todas', f.cat)}${radio('cat', 'calzado', 'Calzado', f.cat)}${radio('cat', 'tecnologia', 'Tecnología e implementos', f.cat)}${radio('cat', 'entrenamiento', 'Entrenamiento', f.cat)}</div>
            </fieldset>
            <button class="filtros__abrir" type="button" aria-expanded="false" aria-controls="filtros-mas"><span>${icono('filtro')}<span id="texto-filtros">${textoBotonFiltros(f.cat)}</span><span class="filtros__resumen" id="filtros-resumen">${resumenFiltros(f)}</span></span>${icono('chevronAbajo')}</button>
            <div class="filtros__mas" id="filtros-mas">
              <fieldset class="grupo-filtro" id="grupo-publico" ${usaFiltroGenero(f.cat) ? '' : 'hidden'}>
                <legend>Género del calzado</legend>
                <div class="grupo-filtro__opciones">${radio('pub', 'todos', 'Todos', f.pub)}${radio('pub', 'Hombre', 'Hombre', f.pub)}${radio('pub', 'Mujer', 'Mujer', f.pub)}</div>
              </fieldset>
              <fieldset class="grupo-filtro">
                <legend>Precio</legend>
                <div class="grupo-filtro__opciones">${Object.entries(RANGOS).map(([k, [t]]) => radio('precio', k, t, f.precio)).join('')}</div>
              </fieldset>
              <button class="boton boton--secundario boton--bloque" type="button" id="limpiar-filtros">Limpiar filtros</button>
            </div>
          </form>
        </aside>
        <section aria-labelledby="titulo-catalogo" id="resultados">${htmlResultados(f)}</section>
      </div>
    </div>`;
}
