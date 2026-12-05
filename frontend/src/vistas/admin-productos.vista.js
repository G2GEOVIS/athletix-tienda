/* ATHLETIX · Vista de la lista de productos del administrador: arma el HTML con los datos que le pasa controladores/admin.controlador.js */
'use strict';

function vistaAdminProductos({ params, cat, lista, stockTotal }) {
  return `
    <div class="contenedor pagina">
      ${menuAdmin('productos')}
      <div class="cabecera-seccion"><h1 class="titulo-pagina">Productos</h1>
        <a class="boton boton--principal" href="admin-producto.html">${icono('mas')}Nuevo producto</a></div>
      <p class="subtitulo cabecera-pagina">${plural(PRODUCTOS.length, 'producto', 'productos')} en la base de datos. Edita precio, stock, fotos y datos, o desactiva los que no quieras mostrar.</p>
      <form class="filtro-admin" id="filtro-admin" role="search" aria-label="Filtrar productos">
        <div class="campo"><label for="buscar-admin">Buscar por código o nombre</label><input id="buscar-admin" name="q" type="search" value="${esc(params.get('q') || '')}"></div>
        <div class="campo"><label for="cat-admin">Categoría</label><select id="cat-admin" name="cat"><option value="">Todas</option>${Object.entries(CATEGORIAS).map(([k, v]) => `<option value="${k}" ${k === cat ? 'selected' : ''}>${v}</option>`).join('')}</select></div>
        <button class="boton boton--secundario" type="submit">${icono('lupa')}Filtrar</button>
      </form>
      <p class="texto-suave" aria-live="polite" style="margin:.75rem 0">${plural(lista.length, 'resultado', 'resultados')}</p>
      <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Lista de productos">
        <table class="tabla-admin">
          <thead><tr><th scope="col">Foto</th><th scope="col">Código</th><th scope="col">Producto</th><th scope="col">Categoría</th><th scope="col" class="num">Precio sin IVA</th><th scope="col" class="num">Stock</th><th scope="col">Estado</th><th scope="col">Acciones</th></tr></thead>
          <tbody>${lista.map((p) => `
            <tr>
              <td>${foto(img(p), { ancho: 56, alto: 56, sizes: 56 })}</td>
              <td>${esc(p.id)}</td>
              <th scope="row">${esc(p.nombre)}</th>
              <td>${esc(etiquetaCategoria(p))}</td>
              <td class="num">${dinero(p.precio)}</td>
              <td class="num">${stockTotal(p)}</td>
              <td><span class="estado ${p.activo === false ? 'estado--cancelado' : 'estado--listo'}">${p.activo === false ? 'Oculto' : 'Visible'}</span></td>
              <td class="acciones">
                <a class="boton boton--secundario boton--chico" href="admin-producto.html?id=${encodeURIComponent(p.id)}">${icono('editar')}Editar<span class="solo-lector"> ${esc(p.nombre)}</span></a>
                <button class="boton boton--secundario boton--chico" type="button" data-activar="${esc(p.id)}" data-activo="${p.activo === false ? '0' : '1'}">${p.activo === false ? 'Mostrar' : 'Ocultar'}<span class="solo-lector"> ${esc(p.nombre)}</span></button>
                <button class="boton boton--peligro boton--chico" type="button" data-borrar="${esc(p.id)}">${icono('basura')}Borrar<span class="solo-lector"> ${esc(p.nombre)}</span></button>
              </td>
            </tr>`).join('')}</tbody>
        </table>
      </div>
    </div>`;
}
