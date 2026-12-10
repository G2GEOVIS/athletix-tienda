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
