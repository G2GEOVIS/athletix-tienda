/* ATHLETIX · Partes de HTML que comparten las pantallas del administrador */
'use strict';

/* ======================= Menú del administrador ======================= */
function menuAdmin(actual) {
  const items = ENLACES_PANEL.filter(([k]) => puede(k));
  const quien = estado.rol ? `<p class="menu-admin__rol">${icono('usuario')}${esc(NOMBRE_ROL[estado.rol.rol] || '')}${estado.rol.tienda_nombre ? ' · ' + esc(estado.rol.tienda_nombre.replace('ATHLETIX ', '')) : ' · todas las tiendas'}</p>` : '';
  return quien + `<nav class="menu-admin" aria-label="Administración">${items.map(([k, href, ic, t]) => `<a href="${href}" ${k === actual ? 'aria-current="page"' : ''}>${icono(ic)}${t}</a>`).join('')}</nav>`;
}
// Aviso en el panel
function avisoStockBajo() {
  const totales = PRODUCTOS.map((p) => stockTotal(p)).filter((t) => t !== null);
  const bajos = totales.filter((t) => t > 0 && t <= STOCK_BAJO).length;
  const agotados = totales.filter((t) => t === 0).length;
  if (!bajos && !agotados) return '';
  const partes = [bajos ? `${plural(bajos, 'producto tiene', 'productos tienen')} stock bajo (${STOCK_BAJO} o menos)` : '', agotados ? `${plural(agotados, 'producto está agotado', 'productos están agotados')}` : ''].filter(Boolean);
  return `<p class="alerta" style="margin-bottom:1rem">${icono('alerta')}<span>${partes.join(' y ')}. <a href="admin-stock.html?ver=${bajos ? 'bajo' : 'agotado'}">Revisar el stock</a></span></p>`;
}

/* ======================= Páginas en las listas largas del panel ======================= */
/* Muestra la lista de a "porPagina" elementos con botones arriba y abajo, para no bajar tanto.
   La página elegida se guarda en el mismo contenedor, así que sobrevive a cada actualización automática. */
const PAGINAS_RECORDADAS = {};
function paginar(cont, porPagina) {
  if (!cont) return;
  const clave = location.pathname + location.search + '#' + (cont.id || cont.className || cont.tagName);
  const items = [...cont.children];
  const ancla = cont.closest('.tabla-desplazable') || cont;
  const padre = ancla.parentElement;
  const id = cont.id || (cont.id = 'lista-' + Math.random().toString(36).slice(2, 8));
  $$(`.paginador[data-de="${id}"]`, padre).forEach((n) => n.remove());
  const paginas = Math.ceil(items.length / porPagina);
  if (paginas <= 1) { items.forEach((el) => { el.hidden = false; }); return; }
  // Se recuerda la página de cada lista, así un cambio (ocultar un producto, la actualización automática) no la devuelve a la 1
  const pag = Math.min(paginas, Math.max(1, Number(cont.dataset.pagina) || PAGINAS_RECORDADAS[clave] || 1));
  cont.dataset.pagina = pag;
  PAGINAS_RECORDADAS[clave] = pag;
  items.forEach((el, i) => { el.hidden = i < (pag - 1) * porPagina || i >= pag * porPagina; });
  const desde = (pag - 1) * porPagina + 1;
  const hasta = Math.min(items.length, pag * porPagina);
  const numeros = [];
  for (let n = 1; n <= paginas; n++) {
    if (n === 1 || n === paginas || Math.abs(n - pag) <= 1) numeros.push(n);
    else if (numeros[numeros.length - 1] !== '…') numeros.push('…');
  }
  const nav = (abajo) => `
    <nav class="paginador${abajo ? ' paginador--abajo' : ''}" data-de="${id}" aria-label="Páginas de la lista">
      <span class="paginador__info">${desde}–${hasta} de ${items.length}</span>
      <span class="paginador__botones">
        <button type="button" data-pag="${pag - 1}" ${pag === 1 ? 'disabled' : ''} aria-label="Página anterior">${icono('izquierda')}</button>
        ${numeros.map((n) => (n === '…' ? '<span aria-hidden="true">…</span>' : `<button type="button" data-pag="${n}" ${n === pag ? 'aria-current="page"' : ''}>${n}</button>`)).join('')}
        <button type="button" data-pag="${pag + 1}" ${pag === paginas ? 'disabled' : ''} aria-label="Página siguiente">${icono('derecha')}</button>
      </span>
    </nav>`;
  ancla.insertAdjacentHTML('beforebegin', nav(false));
  ancla.insertAdjacentHTML('afterend', nav(true));
  $$(`.paginador[data-de="${id}"] [data-pag]`, padre).forEach((b) => b.addEventListener('click', () => {
    cont.dataset.pagina = b.dataset.pag;
    const abajo = !!b.closest('.paginador--abajo');
    paginar(cont, porPagina);
    const arriba = $(`.paginador[data-de="${id}"]`, padre);
    if (abajo && arriba) arriba.scrollIntoView({ block: 'start', behavior: 'smooth' });
    const actual = $(`.paginador[data-de="${id}"] [aria-current="page"]`, padre);
    if (actual) actual.focus({ preventScroll: true });
  }));
}
