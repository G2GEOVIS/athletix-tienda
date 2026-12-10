/* ATHLETIX · Vista del equipo: el administrador da y quita roles (tabla EMPLEADO de la base) */
'use strict';

const TIENDAS_EQUIPO = [[1, 'Quicentro'], [2, 'El Recreo'], [3, 'Mall del Sol']];

function vistaAdminEquipo({ equipo, roles, clientes }) {
  return `
    <div class="contenedor pagina">
      ${menuAdmin('equipo')}
      <h1 class="titulo-pagina">Equipo</h1>
      <p class="subtitulo cabecera-pagina">Cada persona entra a la tienda con su propia cuenta. Aquí le das un rol y, si trabaja en una sola tienda, su sucursal: así solo ve y cambia los datos de esa tienda. Toda cuenta empieza como cliente; si eliges "Cliente", la persona deja el panel y solo compra.</p>

      <section class="panel" aria-labelledby="titulo-asignar" style="margin-bottom:1.25rem">
        <h2 id="titulo-asignar">Dar un rol</h2>
        <form id="form-rol" class="form-equipo" novalidate>
          <fieldset class="campo elegir-cliente">
            <legend>Persona <span class="requerido" aria-hidden="true">*</span></legend>
            <p class="campo__ayuda" id="buscar-cliente-ayuda">Clientes registrados en la tienda (${clientes.length}). Busca por nombre, correo o cédula y elige uno.</p>
            <label class="solo-lector" for="buscar-cliente">Buscar cliente</label>
            <input id="buscar-cliente" type="search" autocomplete="off" placeholder="Buscar por nombre, correo o cédula" aria-describedby="buscar-cliente-ayuda">
            <ul class="lista-clientes" id="lista-clientes">${clientes.map((c) => `
              <li data-buscar="${esc(`${c.nombre} ${c.correo} ${c.cedula}`.toLowerCase())}">
                <label><input type="radio" name="cliente" value="${esc(c.correo)}" ${c.soy_yo ? 'disabled' : ''}>
                  <span class="lista-clientes__datos"><strong>${esc(c.nombre)}${c.soy_yo ? ' (tú)' : ''}</strong><small>${esc(c.correo)} · ${esc(c.cedula)}</small></span>
                  <span class="insignia-rol${c.rol ? '' : ' insignia-rol--cliente'}">${esc(c.rol ? (NOMBRE_ROL[c.rol] || c.rol) : 'Cliente')}</span></label>
              </li>`).join('')}
            </ul>
            <p class="texto-suave" id="sin-clientes" hidden>Nadie coincide con la búsqueda.</p>
          </fieldset>
          <div class="campo"><label for="rol-rol">Rol <span class="requerido" aria-hidden="true">*</span></label>
            <select id="rol-rol">${roles.map((r) => `<option value="${esc(r.codigo)}">${esc(NOMBRE_ROL[r.codigo] || r.codigo)}</option>`).join('')}<option value="CLIENTE">Cliente (sin panel)</option></select>
            <p class="campo__ayuda" id="rol-descripcion">${esc((roles[0] || {}).descripcion || '')}</p></div>
          <div class="campo" id="campo-tienda"><label for="rol-tienda">Tienda</label>
            <select id="rol-tienda"><option value="">Todas las tiendas</option>${TIENDAS_EQUIPO.map(([n, t]) => `<option value="${n}">${t}</option>`).join('')}</select></div>
          <p class="campo__error" id="rol-error" role="alert"></p>
          <button class="boton boton--principal" type="submit">${icono('check')}Guardar</button>
        </form>
      </section>

      <section class="panel" aria-labelledby="titulo-personal">
        <h2 id="titulo-personal">Personal (${equipo.length})</h2>
        <div class="tabla-desplazable" tabindex="0" role="region" aria-label="Personal de la tienda">
          <table class="tabla-admin">
            <thead><tr><th scope="col">Nombre</th><th scope="col">Correo</th><th scope="col">Rol</th><th scope="col">Tienda</th><th scope="col">Desde</th><th scope="col"><span class="solo-lector">Acciones</span></th></tr></thead>
            <tbody>${equipo.map((e) => `<tr>
              <th scope="row">${esc(e.nombre)}${e.soy_yo ? ' <span class="texto-suave">(tú)</span>' : ''}</th>
              <td>${esc(e.correo)}</td>
              <td><span class="insignia-rol">${esc(NOMBRE_ROL[e.rol] || e.rol)}</span></td>
              <td>${esc(e.tienda_nombre ? e.tienda_nombre.replace('ATHLETIX ', '') : 'Todas')}</td>
              <td>${fecha(e.alta)}</td>
              <td>${e.soy_yo ? '' : `<button class="boton boton--peligro boton--chico" type="button" data-quitar="${esc(e.usuario)}" data-nombre="${esc(e.nombre)}">${icono('basura')}Quitar rol</button>`}</td>
            </tr>`).join('')}</tbody>
          </table>
        </div>
      </section>
    </div>`;
}
