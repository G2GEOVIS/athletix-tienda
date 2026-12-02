/* ATHLETIX · Partes de HTML que usan todas las pantallas */
'use strict';

function botonFavorito(p, clase = '', conTexto = false) {
  return `<button class="boton-favorito ${clase}" type="button" data-favorito="${p.id}" aria-pressed="${esFavorito(p.id)}" ${conTexto ? '' : `aria-label="Favorito: ${esc(p.nombre)}"`}>${icono('corazon')}${conTexto ? '<span>Guardar en favoritos</span>' : ''}</button>`;
}
