/* ATHLETIX · Controlador de las páginas informativas: ayuda, quiénes somos y página no encontrada */
'use strict';

/* Tiendas de retiro: se piden a la base una sola vez por página */
async function cargarTiendas() {
  if (estado.tiendas.length) return { datos: estado.tiendas };
  const r = await Api.catalogo.tiendas();
  if (!r.error) estado.tiendas = r.datos || [];
  return r;
}
/* ======================= Ayuda y página no encontrada ======================= */
function controladorAyuda() {
  return {
    titulo: 'Centro de ayuda',
    seccion: 'ayuda',
    html: vistaAyuda()
  };
}
/* ======================= Quiénes somos ======================= */
async function controladorQuienesSomos() {
  // Las tiendas se leen de la base (las mismas donde se retira el pedido)
  const rt = await cargarTiendas();
  const tiendas = rt.error ? [] : estado.tiendas;
  const activos = PRODUCTOS.filter((p) => p.activo !== false);
  const cuantos = (c) => activos.filter((p) => p.categoria === c).length;
  return {
    titulo: 'Quiénes somos',
    seccion: 'quienes-somos',
    html: vistaQuienesSomos({ cuantos, tiendas })
  };
}
function controladorNoEncontrada() {
  return {
    titulo: 'Página no encontrada',
    seccion: '',
    html: vistaNoEncontrada()
  };
}
