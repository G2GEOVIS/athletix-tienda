/* ATHLETIX · Vista del dashboard del administrador: arma el HTML con los datos del data warehouse
   que le pasa controladores/admin.controlador.js (función admin_reportes de la base) */
'use strict';

const MESES_CORTOS = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sept', 'oct', 'nov', 'dic'];
const TIENDAS_REPORTE = [[null, 'Todas las tiendas'], [1, 'Quicentro'], [2, 'El Recreo'], [3, 'Mall del Sol']];

function vistaAdminReportes({ d, tienda }) {
  const k = d.indicadores || {};
  const porMes = d.por_mes || [];
  const maxMes = Math.max(1, ...porMes.map((m) => Number(m.ventas)));
  const porTienda = d.por_tienda || [];
  const maxTienda = Math.max(1, ...porTienda.map((t) => Number(t.ventas)));
  const pct = (a, b) => (b ? Math.round((100 * a) / b) : 0);
  const totalCat = (d.por_categoria || []).reduce((s, c) => s + Number(c.ventas), 0);
  const totalFranja = (d.por_franja || []).reduce((s, f) => s + Number(f.pedidos), 0);
  const totalForma = (d.por_forma || []).reduce((s, f) => s + Number(f.pedidos), 0);
  const fotoProducto = (codigo, tam) => { const pr = productoPorDbId(codigo); return pr ? foto(img(pr), { ancho: tam, alto: tam, sizes: tam, clase: 'reporte-foto' }) : `<span class="reporte-foto reporte-foto--vacia" style="width:${tam}px;height:${tam}px"></span>`; };
  const ventasParcial = Number(k.ventas_mes_ant_parcial || 0);
  const cambio = ventasParcial ? Math.round((100 * (Number(k.ventas_mes) - ventasParcial)) / ventasParcial) : null;
  const reponer = d.reponer || [];
  const puedeCargar = (r) => puede('productos') && (!estado.rol.tienda || estado.rol.tienda === r.numero_tienda);
  const nombreMes = (m) => { const [a, n] = m.split('-').map(Number); return `${MESES_CORTOS[n - 1]}${n === 1 ? ' ' + a : ''}`; };
  const barras = (lista, etiqueta, valor, total) => lista.length ? `<ul class="reporte-lista">${lista.map((x) => `
      <li><span>${esc(etiqueta(x))}</span><strong>${pct(valor(x), total)} %</strong>
        <span class="reporte-barra" aria-hidden="true"><span style="width:${pct(valor(x), total)}%"></span></span></li>`).join('')}</ul>`
    : '<p class="reporte-vacio">Todavía no hay ventas en este periodo.</p>';

  return `
    <div class="contenedor pagina">
      ${menuAdmin('reportes')}
      <p class="reporte-antetitulo">Panel administrativo</p>
      <h1 class="titulo-pagina">Reportes del negocio</h1>
      <p class="subtitulo cabecera-pagina">Datos del data warehouse (servidor Guayaquil), con las ventas de las tres tiendas. No se cuentan los pedidos cancelados.${d.actualizado ? ` Última carga: ${esc(fechaHora(d.actualizado))}` : ''}</p>

      <nav class="reporte-filtros" aria-label="Filtrar por tienda">
        ${TIENDAS_REPORTE.filter(([n]) => !(estado.rol && estado.rol.tienda) || n === estado.rol.tienda).map(([n, t]) => `<a href="admin-reportes.html${n ? '?tienda=' + n : ''}" ${n === tienda ? 'aria-current="page"' : ''}>${t}</a>`).join('')}
        <span class="reporte-periodo">${icono('reloj')}Desde ${esc(fecha(d.desde + 'T12:00:00'))}</span>
      </nav>

      <dl class="tarjetas-resumen reporte-indicadores">
        <div><dt>Ventas</dt><dd>${dinero(k.ventas)}</dd><p>Este mes: ${dinero(k.ventas_mes)}${cambio === null ? '' : ` <span class="reporte-cambio ${cambio >= 0 ? 'reporte-cambio--sube' : 'reporte-cambio--baja'}">${cambio >= 0 ? '▲' : '▼'} ${Math.abs(cambio)} %<span class="solo-lector"> frente a los mismos días del mes anterior</span></span>`}</p></div>
        <div><dt>Pedidos</dt><dd>${k.pedidos || 0}</dd><p>${plural(Number(k.pedidos_mes || 0), 'pedido', 'pedidos')} este mes</p></div>
        <div><dt>Unidades vendidas</dt><dd>${k.unidades || 0}</dd><p>${plural(Number(k.unidades_mes || 0), 'unidad', 'unidades')} este mes</p></div>
        <div><dt>Ticket promedio</dt><dd>${dinero(k.ticket)}</dd><p>por pedido</p></div>
        <div><dt>Tallas agotadas</dt><dd class="${d.agotadas ? 'reporte-alerta' : ''}">${d.agotadas || 0}</dd><p>en alguna tienda</p></div>
        <div><dt>Cancelados</dt><dd class="${k.cancelados ? 'reporte-alerta' : ''}">${pct(Number(k.cancelados || 0), Number(k.todos || 0))} %</dd><p>${k.cancelados || 0} de ${k.todos || 0} pedidos</p></div>
      </dl>

      <div class="reporte-rejilla reporte-rejilla--ancha">
        <section class="panel reporte-panel" aria-labelledby="rep-mes">
          <h2 id="rep-mes">Ventas por mes</h2>
          <div class="reporte-columnas" role="img" aria-label="${esc(porMes.map((m) => nombreMes(m.mes) + ': ' + dinero(m.ventas)).join(', '))}">
            ${porMes.map((m, i) => `<div class="reporte-columna" title="${esc(`${nombreMes(m.mes)}: ${dinero(m.ventas)} en ${plural(Number(m.pedidos), 'pedido', 'pedidos')}`)}">
              <span class="reporte-columna__valor">${Number(m.ventas) ? dinero(m.ventas).replace(/,\d\d$/, '') : ''}</span>
              <span class="reporte-columna__barra ${i === porMes.length - 1 ? 'reporte-columna__barra--actual' : ''}" style="height:${Math.max(2, pct(Number(m.ventas), maxMes))}%"></span>
              <span class="reporte-columna__mes">${nombreMes(m.mes)}</span></div>`).join('')}
          </div>
        </section>
        <section class="panel reporte-panel" aria-labelledby="rep-tienda">
          <h2 id="rep-tienda">Ventas por tienda</h2>
          <ul class="reporte-lista">${porTienda.map((t) => `
            <li><span>${esc(t.tienda.replace('ATHLETIX ', ''))} <small>servidor ${esc(t.servidor.toLowerCase())}</small></span><strong>${dinero(t.ventas)}</strong>
              <span class="reporte-barra reporte-barra--azul" aria-hidden="true"><span style="width:${pct(Number(t.ventas), maxTienda)}%"></span></span></li>`).join('')}
          </ul>
        </section>
      </div>

      <div class="reporte-rejilla">
        <section class="panel reporte-panel" aria-labelledby="rep-cat">
          <h2 id="rep-cat">Por categoría</h2>
          ${barras(d.por_categoria || [], (c) => c.categoria.charAt(0) + c.categoria.slice(1).toLowerCase(), (c) => Number(c.ventas), totalCat)}
        </section>
        <section class="panel reporte-panel" aria-labelledby="rep-hora">
          <h2 id="rep-hora">Hora de compra</h2>
          ${barras((d.por_franja || []).filter((f) => f.franja !== 'MADRUGADA' || Number(f.pedidos)), (f) => f.franja.charAt(0) + f.franja.slice(1).toLowerCase(), (f) => Number(f.pedidos), totalFranja)}
        </section>
        <section class="panel reporte-panel" aria-labelledby="rep-pago">
          <h2 id="rep-pago">Forma de pago</h2>
          ${barras(d.por_forma || [], (f) => f.forma, (f) => Number(f.pedidos), totalForma)}
        </section>
      </div>

      <div class="reporte-rejilla reporte-rejilla--dos">
        <section class="panel reporte-panel" aria-labelledby="rep-top">
          <h2 id="rep-top">Más vendidos</h2>
          ${(d.top || []).length ? `<ol class="reporte-top">${d.top.map((p, i) => `<li>
              <span class="reporte-top__puesto" aria-hidden="true">${i + 1}</span>${fotoProducto(p.codigo, 64)}
              <span class="reporte-top__datos"><a href="producto.html?id=${encodeURIComponent(p.codigo)}">${esc(p.producto)}</a>
                <span>${plural(Number(p.unidades), 'unidad', 'unidades')} · ${dinero(p.ventas)}</span>
                ${puede('productos') ? `<a class="enlace-pequeno" href="admin-producto.html?id=${encodeURIComponent(p.codigo)}">${icono('editar')}Editar producto</a>` : ''}</span></li>`).join('')}</ol>` : '<p class="reporte-vacio">Todavía no hay ventas en este periodo.</p>'}
        </section>
        <section class="panel reporte-panel reporte-panel--reponer" aria-labelledby="rep-reponer">
          <h2 id="rep-reponer">${icono('alerta')}Tallas por reponer</h2>
          <p class="reporte-nota-sup">Stock de ahora en cada bodega. Primero lo agotado y lo que más se vende.</p>
          ${reponer.length ? `<ul class="reporte-reponer">${reponer.map((r, i) => `<li data-fila-reponer="${i}">
              ${fotoProducto(r.codigo, 56)}
              <div class="reporte-reponer__datos">
                <strong>${esc(r.producto)}${r.talla === 'U' ? '' : ' · talla ' + esc(r.talla)}</strong>
                <span>${esc(r.tienda.replace('ATHLETIX ', ''))} · <span data-quedan class="${Number(r.existencia) === 0 ? 'reporte-agotado' : ''}">${Number(r.existencia) === 0 ? 'agotado' : `quedan ${r.existencia}`}</span> (mínimo ${r.minimo})${Number(r.vendidas) ? ` · ${plural(Number(r.vendidas), 'vendida', 'vendidas')} en 30 días` : ''}</span>
                ${puedeCargar(r) ? `<form class="reporte-cargar" data-cargar="${i}" hidden novalidate>
                    <label for="cant-${i}">Unidades que entran</label>
                    <input id="cant-${i}" type="number" min="1" max="1000" step="1" value="${Math.max(1, Number(r.minimo) * 2 - Number(r.existencia))}" required>
                    <button class="boton boton--principal boton--chico" type="submit">${icono('check')}Guardar</button>
                    <button class="boton boton--secundario boton--chico" type="button" data-cancelar-carga>Cancelar</button>
                    <p class="campo__error" data-error-carga role="alert"></p>
                  </form>` : ''}
              </div>
              ${puedeCargar(r) ? `<button class="boton boton--secundario boton--chico" type="button" data-abrir-carga="${i}" aria-label="Agregar stock a ${esc(r.producto)}${r.talla === 'U' ? '' : ' talla ' + esc(r.talla)} en ${esc(r.tienda.replace('ATHLETIX ', ''))}">${icono('mas')}Agregar stock</button>` : ''}
            </li>`).join('')}</ul>
            ${reponer.length > 8 ? `<button class="boton boton--texto" type="button" data-ver-todo-reponer>Ver las ${reponer.length} tallas</button>` : ''}
            <p class="reporte-nota"><a href="admin-stock.html?ver=bajo">Ir al stock completo</a></p>` : '<p class="reporte-vacio">Ninguna talla está por debajo del mínimo.</p>'}
        </section>
      </div>
    </div>`;
}
