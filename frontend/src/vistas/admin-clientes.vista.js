/* ATHLETIX · Vista de los clientes del administrador: tabla QUITO.CLIENTE con sus pedidos de los dos servidores */
'use strict';

function vistaAdminClientes({ clientes, leido }) {
  const conPedidos = clientes.filter((c) => Number(c.pedidos) > 0).length;
  return `
    <div class="contenedor pagina">
      ${menuAdmin('clientes')}
      <h1 class="titulo-pagina">Clientes</h1>
      <p class="subtitulo cabecera-pagina">Cada fila es un registro de la tabla CLIENTE del servidor Quito. Los pedidos se cuentan en los dos servidores. Si cambias un cliente desde SQL Developer o pgAdmin, presiona Actualizar y lo ves aquí.</p>
      <div class="clientes-barra">
        <p class="texto-suave" id="clientes-leido">Leído de la base: ${esc(fechaHora(leido))}</p>
        <button class="boton boton--secundario boton--chico" type="button" data-actualizar-clientes>${icono('recargar')}Actualizar</button>
      </div>
      <dl class="tarjetas-resumen">
        <div><dt>Clientes</dt><dd>${clientes.length}</dd></div>
        <div><dt>Con compras</dt><dd>${conPedidos}</dd></div>
        <div><dt>Del personal</dt><dd>${clientes.filter((c) => c.rol).length}</dd></div>
      </dl>
      <form class="filtro-admin" role="search" aria-label="Buscar clientes" onsubmit="return false">
        <div class="campo"><label for="buscar-cliente-admin">Buscar por nombre, cédula, correo o celular</label><input id="buscar-cliente-admin" type="search" autocomplete="off"></div>
      </form>
      <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Clientes registrados">
        <table class="tabla-admin">
          <thead><tr><th scope="col">Cliente</th><th scope="col">Documento</th><th scope="col">Contacto</th><th scope="col">Dirección</th><th scope="col">Registro</th><th scope="col" class="num">Pedidos</th><th scope="col" class="num">Comprado</th></tr></thead>
          <tbody>${clientes.map((c) => `<tr data-buscar="${esc(`${c.nombre} ${c.cedula} ${c.correo} ${c.celular}`.toLowerCase())}">
            <th scope="row">${esc(c.nombre)}${c.soy_yo ? ' <span class="texto-suave">(tú)</span>' : ''}${c.rol ? ` <span class="insignia-rol">${esc(NOMBRE_ROL[c.rol] || c.rol)}</span>` : ''}</th>
            <td>${esc(c.documento)} ${esc(c.cedula)}${c.pais && c.pais !== 'Ecuador' ? `<br><span class="texto-suave">${esc(c.pais)}</span>` : ''}</td>
            <td>${esc(c.correo)}<br><span class="texto-suave">${esc(c.celular)}</span></td>
            <td>${c.direccion ? esc(c.direccion) : '<span class="texto-suave">Sin dirección</span>'}</td>
            <td>${fecha(c.registro)}</td>
            <td class="num">${c.pedidos}</td>
            <td class="num">${dinero(c.comprado)}</td>
          </tr>`).join('')}</tbody>
        </table>
      </div>
      <p class="texto-suave" id="clientes-sin-resultado" hidden>Ningún cliente coincide con la búsqueda.</p>
    </div>`;
}
