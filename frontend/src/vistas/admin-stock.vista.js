/* ATHLETIX · Vista del stock del administrador: arma el HTML con los datos que le pasa controladores/admin.controlador.js */
'use strict';

function vistaAdminStock() {
  return `
    <div class="contenedor pagina">
      ${menuAdmin('stock')}
      <h1 class="titulo-pagina">Stock</h1>
      <p class="subtitulo cabecera-pagina">Cada compra descuenta el stock en la base de datos en el mismo momento, y cada cancelación lo devuelve. Aquí ves cuánto queda, la última reducción de cada producto y todos los movimientos.</p>
      <p class="estado-vivo" role="status" aria-live="polite"><span class="punto-vivo" aria-hidden="true"></span><span id="stock-actualizado">Actualizado ahora</span> · se actualiza solo cada ${SEGUNDOS_STOCK} segundos</p>
      <dl class="tarjetas-resumen" id="stock-resumen"></dl>
      <form class="filtro-admin" id="filtro-stock" role="search" aria-label="Filtrar el stock" onsubmit="return false">
        <div class="campo"><label for="buscar-stock">Buscar por código o nombre</label><input id="buscar-stock" type="search" autocomplete="off"></div>
        <div class="campo"><label for="ver-stock">Mostrar</label><select id="ver-stock"><option value="todos">Todos los productos</option><option value="bajo">Stock bajo (${STOCK_BAJO} o menos)</option><option value="agotado">Agotados</option><option value="movidos">Con movimientos</option></select></div>
        <div class="campo"><label for="tienda-stock">Tienda (bodega)</label><select id="tienda-stock"><option value="todas">Las tres tiendas</option><option value="ATHLETIX Quicentro">Quicentro (B001)</option><option value="ATHLETIX El Recreo">El Recreo (B002)</option><option value="ATHLETIX Mall del Sol">Mall del Sol (B003, Guayaquil)</option></select></div>
        <div class="campo"><label for="cat-stock">Categoría</label><select id="cat-stock"><option value="todas">Todas</option>${Object.entries(CATEGORIAS).map(([k, t]) => `<option value="${k}">${t}</option>`).join('')}</select></div>
      </form>
      <h2 class="titulo-seccion" style="margin-top:1.5rem">Productos</h2>
      <p class="texto-suave" style="margin:.25rem 0 .75rem">Debajo de cada talla, lo que hay en cada bodega: <strong>Q</strong> Quicentro, <strong>R</strong> El Recreo, <strong>M</strong> Mall del Sol (servidor Guayaquil). La última reducción dice de qué bodega salió.</p>
      <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Stock por producto">
        <table class="tabla-admin tabla-stock">
          <thead><tr><th scope="col">Producto</th><th scope="col">Stock por talla</th><th scope="col" class="num">Total</th><th scope="col">Última reducción</th></tr></thead>
          <tbody id="stock-filas"></tbody>
        </table>
      </div>
      <h2 class="titulo-seccion" style="margin-top:2rem">Últimos movimientos</h2>
      <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Últimos movimientos de stock">
        <table class="tabla-admin">
          <thead><tr><th scope="col">Fecha</th><th scope="col">Producto</th><th scope="col">Talla</th><th scope="col">Motivo</th><th scope="col" class="num">Cantidad</th><th scope="col">Stock</th><th scope="col">Pedido</th></tr></thead>
          <tbody id="stock-movimientos"></tbody>
        </table>
      </div>
    </div>`;
}
