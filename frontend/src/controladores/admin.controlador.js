/* ATHLETIX · Controlador del administrador: pedidos, productos, stock y pagos */
'use strict';

/* ======================= Panel de pedidos (administrador) ======================= */
// Estados a los que puede pasar cada pedido (la base de datos aplica las mismas reglas)
const SIGUIENTES = {
  Recibido: ['Preparando', 'Listo', 'Cancelado'],
  Preparando: ['Listo', 'Cancelado'],
  Listo: ['Retirado', 'Cancelado'],
  Retirado: [],
  Cancelado: []
};
async function controladorAdmin(partes, params) {
  const ok = soloAdmin('pedidos'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  const r = await Api.pedidos.todos();
  if (r.error) return { titulo: 'Panel de pedidos', seccion: 'admin', html: errorCargaHtml(r.error) };
  const filtro = ['Recibido', 'Preparando', 'Listo', 'Retirado', 'Cancelado'].includes(params.get('estado')) ? params.get('estado') : '';
  const todos = r.datos || [];
  const lista = filtro ? todos.filter((p) => p.estado === filtro) : todos;
  const rd = await Api.pedidos.detalles(lista.slice(0, 200).map((p) => p.id));
  const detalles = rd.error ? {} : rd.datos;
  // Fotos de lo que pidió el cliente
  const productosHtml = (p) => {
    const ds = detalles[p.id];
    if (!ds || !ds.length) return `<dt>Productos</dt><dd>${esc(p.productos)}</dd>`;
    return `<dt>Productos</dt><dd><ul class="admin-productos">${ds.map((d) => { const pr = productoPorDbId(d.producto_id); return `<li>${pr ? `${foto(img(pr), { ancho: 64, alto: 64, sizes: 64 })}` : '<span class="admin-productos__sin"></span>'}<span><strong>${esc(pr ? pr.nombre : d.producto_id)}</strong><span class="texto-suave">${d.cantidad} × ${dinero(d.precio_unitario)}${d.talla ? ` · Talla ${esc(d.talla)}` : ''} · Cód. ${esc(d.producto_id)}</span></span></li>`; }).join('')}</ul></dd>`;
  };
  const cuenta = (e) => todos.filter((p) => p.estado === e).length;
  const resaltar = leerTemporal('pedido-resaltado');
  return {
    titulo: 'Panel de pedidos',
    seccion: 'admin',
    html: vistaAdmin({ filtro, todos, cuenta, lista, resaltar, productosHtml }),
    montar(main) {
      // Si se acaba de cambiar un pedido, se muestra resaltado en su nueva pestaña
      const listaPedidos = $('ul.pedidos', main);
      if (listaPedidos) {
        const idx = resaltar ? [...listaPedidos.children].findIndex((li) => Number(li.dataset.pedido) === resaltar) : -1;
        if (idx >= 0) listaPedidos.dataset.pagina = Math.floor(idx / 8) + 1;
        paginar(listaPedidos, 8);
      }
      const resaltado = resaltar && $(`[data-pedido="${resaltar}"]`, main);
      if (resaltado) { resaltado.scrollIntoView({ block: 'center' }); resaltado.focus({ preventScroll: true }); }
      guardarTemporal('pedido-resaltado', null);

      main.addEventListener('click', async (e) => {
        const boton = e.target.closest('[data-nuevo-estado]');
        if (!boton) return;
        const p = todos.find((x) => x.id === Number(boton.dataset.pedidoId));
        const nuevo = boton.dataset.nuevoEstado;
        if (nuevo === 'Cancelado' && !(await confirmar('¿Cancelar este pedido?', `El pedido ${p.numero} se cancelará: sus productos vuelven al stock y el pago queda anulado. No se puede deshacer.`, 'Sí, cancelar'))) return;
        $$('[data-nuevo-estado]', boton.parentElement).forEach((b) => { if (b !== boton) b.disabled = true; });
        const r2 = await conEspera(boton, 'Guardando…', async () => {
          const rc = await Api.pedidos.cambiarEstado(p.id, nuevo);
          if (rc.error) return rc;
          p.estado = nuevo;
          // El cliente recibe un correo con cada cambio de estado de su pedido
          return { correo: await Api.correo.pedidoActualizado(p, nuevo) };
        });
        if (!r2 || r2.error) {
          $$('[data-nuevo-estado]', boton.parentElement).forEach((b) => { b.disabled = false; });
          if (r2) aviso(r2.error, 'error');
          return;
        }
        let texto = `El pedido ${p.numero} pasó a "${nombreEstado(nuevo)}".`;
        if (r2.correo) texto += r2.correo.error ? ` ${r2.correo.error}` : ` Se envió un correo a ${p.correo}.`;
        aviso(texto, r2.correo && r2.correo.error ? 'error' : 'ok');
        anunciar(texto);
        revisarPedidosNuevos();
        // El pedido aparece de inmediato en la pestaña de su nuevo estado
        guardarTemporal('pedido-resaltado', p.id);
        const destino = filtro ? `admin.html?estado=${nuevo}` : 'admin.html';
        ir(destino);
      });
    }
  };
}
// La página solo se abre si el rol tiene ese permiso (la base vuelve a revisarlo)
function soloAdmin(permiso) {
  if (!protegerCuenta()) return false;
  if (!estado.esAdmin || (permiso && !puede(permiso))) return 'no';
  return true;
}
/* ======================= Productos (administrador): leer, crear, editar, desactivar, borrar ======================= */
async function controladorAdminProductos(partes, params) {
  const ok = soloAdmin('productos'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  if (!estado.catalogoConectado) await cargarCatalogo();
  const q = normalizar(params.get('q') || '');
  const cat = CATEGORIAS[params.get('cat')] ? params.get('cat') : '';
  let lista = PRODUCTOS.slice();
  if (cat) lista = lista.filter((p) => p.categoria === cat);
  if (q) lista = lista.filter((p) => normalizar(`${p.id} ${p.nombre}`).includes(q));
  const stockTotal = (p) => Object.values(p.stock || {}).reduce((a, b) => a + b, 0);
  return {
    titulo: 'Productos (administrador)',
    seccion: 'admin',
    html: vistaAdminProductos({ params, cat, lista, stockTotal }),
    montar(main) {
      paginar($('.tabla-admin tbody', main), 15);
      $('#filtro-admin', main).addEventListener('submit', (e) => {
        e.preventDefault();
        const d = new FormData(e.target); const p = new URLSearchParams();
        if (d.get('q')) p.set('q', d.get('q')); if (d.get('cat')) p.set('cat', d.get('cat'));
        ir('admin-productos.html' + (p.toString() ? '?' + p : ''));
      });
      main.addEventListener('click', async (e) => {
        const act = e.target.closest('[data-activar]');
        const bor = e.target.closest('[data-borrar]');
        if (act) {
          const visible = act.dataset.activo === '1';
          const r = await conEspera(act, 'Guardando…', () => Api.admin.activar(act.dataset.activar, !visible));
          if (!r) return;
          if (r.error) { aviso(r.error, 'error'); return; }
          aviso(visible ? 'El producto ya no se muestra en la tienda.' : 'El producto vuelve a mostrarse en la tienda.');
          await cargarCatalogo(); render();
        }
        if (bor) {
          const p = producto(bor.dataset.borrar);
          if (!(await confirmar('¿Borrar este producto?', `Se borrará "${p ? p.nombre : bor.dataset.borrar}" con sus tallas y fotos. Si ya tiene ventas, no se puede borrar: ocúltalo.`, 'Sí, borrar'))) return;
          const r = await conEspera(bor, 'Borrando…', () => Api.admin.borrarProducto(bor.dataset.borrar));
          if (!r) return;
          if (r.error) { aviso(r.error, 'error'); return; }
          aviso('Producto borrado.');
          await cargarCatalogo(); render();
        }
      });
    }
  };
}
async function controladorAdminProducto(partes, params) {
  const ok = soloAdmin('productos'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  if (!estado.catalogoConectado) await cargarCatalogo();
  const id = params.get('id');
  const p = id ? producto(id) : null;
  if (id && !p) return controladorNoEncontrada();
  const nuevo = !p;
  const v = p || { id: '', nombre: '', categoria: 'calzado', publico: 'Hombre', precio: '', descripcion: '', caracteristicas: [], ficha: [], etiqueta: '', activo: true, tallas: [], stock: {}, imagenes: [], vistas: [] };
  const usaTalla = v.tallas && v.tallas.length > 0;
  const filasTalla = usaTalla ? v.tallas.map((t) => [t, v.stock[t] || 0]) : [];
  const stockUnico = usaTalla ? 0 : (v.stock && v.stock.U) || 0;
  const fotos = (v.imagenes && v.imagenes.length ? v.imagenes : (p ? [1, 2, 3].map((n) => img(p, n)) : [])).map((u, i) => [u, (v.vistas || [])[i] || 'vista ' + (i + 1)]);
  let fila = 0;
  const filaTalla = (t = '', s = 0) => { const k = ++fila; return `<li class="fila-talla"><div class="campo"><label for="talla-${k}">Talla</label><input id="talla-${k}" name="talla" value="${esc(t)}" maxlength="5" required></div><div class="campo"><label for="stock-${k}">Stock</label><input id="stock-${k}" name="stock-talla" type="number" min="0" max="99999" value="${s}" required></div><button class="boton-icono" type="button" data-quitar-talla>${icono('basura')}Quitar<span class="solo-lector"> talla ${esc(t)}</span></button></li>`; };
  const filaFoto = (u = '', d = '') => { const k = ++fila; return `<li class="fila-foto"><img src="${esc(u || FOTO_RESPALDO)}" alt="" width="72" height="72"><div class="campo"><label for="foto-url-${k}">Dirección de la foto</label><input id="foto-url-${k}" name="foto-url" value="${esc(u)}" maxlength="300"></div><div class="campo"><label for="foto-desc-${k}">Descripción</label><input id="foto-desc-${k}" name="foto-desc" value="${esc(d)}" maxlength="80"></div><button class="boton-icono" type="button" data-quitar-foto>${icono('basura')}Quitar<span class="solo-lector"> foto ${k}</span></button></li>`; };
  return {
    titulo: nuevo ? 'Nuevo producto' : `Editar ${v.nombre}`,
    seccion: 'admin',
    html: vistaAdminProducto({ nuevo, v, usaTalla, stockUnico, filasTalla, filaTalla, fotos, filaFoto }),
    montar(main) {
      const form = $('#form-producto', main);
      activarEnlacesError(form);
      const listaT = $('#lista-tallas', form), listaF = $('#lista-fotos', form);
      // Género según la categoría
      const ajustarGenero = () => {
        const cat = $('#categoria', form).value, sel = $('#publico', form);
        [...sel.options].forEach((o) => { o.disabled = (cat !== 'calzado') !== (o.value === 'Unisex'); o.hidden = o.disabled; });
        if (sel.selectedOptions[0].disabled) sel.value = [...sel.options].find((o) => !o.disabled).value;
      };
      $('#categoria', form).addEventListener('change', ajustarGenero);
      ajustarGenero();
      $('#usa-talla', form).addEventListener('change', (e) => {
        $('#stock-tallas', form).hidden = !e.target.checked; $('#stock-unico', form).hidden = e.target.checked;
        if (e.target.checked && !listaT.children.length) listaT.insertAdjacentHTML('beforeend', filaTalla());
      });
      $('#agregar-talla', form).addEventListener('click', () => { listaT.insertAdjacentHTML('beforeend', filaTalla()); $$('input[name="talla"]', listaT).pop().focus(); });
      form.addEventListener('click', (e) => {
        const qt = e.target.closest('[data-quitar-talla]'); if (qt) { qt.closest('li').remove(); anunciar('Talla quitada'); }
        const qf = e.target.closest('[data-quitar-foto]'); if (qf) { qf.closest('li').remove(); anunciar('Foto quitada'); }
      });
      $('#subir-foto', form).addEventListener('change', async (e) => {
        const archivo = e.target.files[0];
        const salida = $('#estado-foto', form);
        if (!archivo) return;
        if (listaF.children.length >= 6) { salida.textContent = 'Ya tienes 6 fotos: quita una para subir otra.'; return; }
        if (!['image/jpeg', 'image/png', 'image/webp'].includes(archivo.type) || archivo.size > 3 * 1024 * 1024) { salida.textContent = 'La foto debe ser JPG, PNG o WEBP y pesar máximo 3 MB.'; return; }
        const codigo = ($('#codigo', form).value.trim() || 'nuevo').toLowerCase();
        salida.textContent = 'Subiendo foto…';
        const r = await Api.admin.subirFoto(archivo, codigo);
        if (r.error) { salida.textContent = r.error; return; }
        listaF.insertAdjacentHTML('beforeend', filaFoto(r.datos, listaF.children.length ? 'otra vista' : 'vista principal'));
        salida.textContent = 'Foto subida. Recuerda guardar el producto.';
        e.target.value = '';
      });
      form.addEventListener('submit', async (e) => {
        e.preventDefault();
        const val = (id) => $('#' + id, form).value.trim();
        const codigo = val('codigo').toLowerCase();
        const precio = Number(val('precio').replace(',', '.'));
        const usa = $('#usa-talla', form).checked;
        const tallas = usa ? $$('.fila-talla', listaT).map((li) => ({ talla: $('input[name="talla"]', li).value.trim(), stock: Number($('input[name="stock-talla"]', li).value) })) : [{ talla: 'U', stock: Number(val('stock-u')) }];
        const fotosF = $$('.fila-foto', listaF).map((li, i) => ({ orden: i + 1, url: $('input[name="foto-url"]', li).value.trim(), descripcion: $('input[name="foto-desc"]', li).value.trim() || `vista ${i + 1}` })).filter((f) => f.url);
        const repetidas = new Set(tallas.map((t) => t.talla)).size !== tallas.length;
        const reglas = [
          ['codigo', /^[a-z0-9]{2,10}$/.test(codigo) ? (nuevo && producto(codigo) ? 'Ya existe un producto con ese código.' : '') : 'Usa de 2 a 10 letras minúsculas o números, sin espacios.'],
          ['nombre', val('nombre').length >= 3 ? '' : 'Escribe el nombre del producto (mínimo 3 caracteres).'],
          ['precio', precio > 0 && precio < 100000 && /^\d+([.,]\d{1,2})?$/.test(val('precio')) ? '' : 'Escribe un precio válido mayor que 0, con máximo 2 decimales.'],
          ['descripcion', val('descripcion').length >= 20 ? '' : 'La descripción debe tener al menos 20 caracteres.']
        ];
        // Stock: números enteros de 0 a 100 000 (lo mismo que exige la base)
        const stockValido = (n) => Number.isInteger(n) && n >= 0 && n <= 100000;
        if (!usa) reglas.push(['stock-u', val('stock-u') !== '' && stockValido(Number(val('stock-u'))) ? '' : 'Escribe un número entero de unidades, de 0 a 100 000.']);
        if (usa && (!tallas.length || tallas.some((t) => !t.talla || !/^[A-Za-z0-9.,/ -]{1,5}$/.test(t.talla) || !stockValido(t.stock)) || repetidas)) reglas.push(['agregar-talla', 'Revisa las tallas: cada una necesita un nombre de hasta 5 caracteres, un stock entero de 0 a 100 000 y no se pueden repetir.']);
        // Fotos: dirección https o una foto de la propia tienda (img/...)
        const fotoMala = $$('input[name="foto-url"]', listaF).find((i) => i.value.trim() && !/^(https:\/\/|img\/)\S+$/.test(i.value.trim()));
        if (fotoMala) reglas.push([fotoMala.id, 'La dirección de la foto debe empezar con https:// (o img/ para las fotos de la tienda) y no llevar espacios.']);
        // Ficha técnica: cada línea con el formato «Dato: valor»
        const lineaMala = val('ficha').split('\n').map((l) => l.trim()).filter(Boolean).find((l) => !/^[^:]{1,40}:\s*\S/.test(l));
        if (lineaMala) reglas.push(['ficha', `Esta línea de la ficha no tiene el formato «Dato: valor»: ${lineaMala.slice(0, 40)}`]);
        if (!validarFormulario(form, reglas, 'Revisa el producto:')) return;
        const datos = {
          codigo, nombre: val('nombre'), categoria: $('#categoria', form).value, publico: $('#publico', form).value,
          precio: Math.round(precio * 100) / 100, descripcion: val('descripcion'), caracteristicas: val('caracteristicas'), ficha: val('ficha'),
          etiqueta: val('etiqueta'), activo: $('#activo', form).checked, usaTalla: usa, tallas, fotos: fotosF
        };
        const r = await conEspera($('button[type="submit"]', form), 'Guardando…', () => Api.admin.guardarProducto(datos, nuevo));
        if (!r) return;
        if (r.error) { errorGeneral(form, r.error); return; }
        aviso(nuevo ? 'Producto creado.' : 'Cambios guardados.');
        ir('admin-productos.html');
      });
    }
  };
}
/* ======================= Pagos guardados (administrador) ======================= */
async function controladorAdminPagos() {
  const ok = soloAdmin('pagos'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  const r = await Api.admin.pagos();
  if (r.error) return { titulo: 'Pagos', seccion: 'admin', html: errorCargaHtml(r.error) };
  const lista = r.datos || [];
  const total = lista.filter((g) => g.estado === 'Aprobado').reduce((s, g) => s + Number(g.monto), 0);
  return {
    titulo: 'Pagos (administrador)',
    seccion: 'admin',
    html: vistaAdminPagos({ lista, total }),
    montar(main) { paginar($('.tabla-admin tbody', main), 15); }
  };
}
/* ======================= Reportes del negocio (administrador) ======================= */
/* Dashboard con los datos del data warehouse; ?tienda=1, 2 o 3 filtra una sucursal */
async function controladorAdminReportes(partes, params) {
  const ok = soloAdmin('reportes'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  const n = Number(params && params.get('tienda'));
  const tienda = estado.rol && estado.rol.tienda ? estado.rol.tienda : ([1, 2, 3].includes(n) ? n : null);
  const r = await Api.admin.reportes(tienda);
  if (r.error) return { titulo: 'Reportes', seccion: 'admin', html: errorCargaHtml(r.error) };
  return {
    titulo: 'Reportes (administrador)',
    seccion: 'admin',
    html: vistaAdminReportes({ d: r.datos || {}, tienda }),
    montar(main) {
      const datos = r.datos || {};
      const filas = $$('[data-fila-reponer]', main);
      // Se muestran 8 tallas; el resto, con "Ver las N tallas"
      filas.forEach((f, i) => { if (i >= 8) f.hidden = true; });
      const verTodo = $('[data-ver-todo-reponer]', main);
      if (verTodo) verTodo.addEventListener('click', () => { filas.forEach((f) => { f.hidden = false; }); verTodo.remove(); });

      main.addEventListener('click', (e) => {
        const abrir = e.target.closest('[data-abrir-carga]');
        if (abrir) {
          const form = $(`[data-cargar="${abrir.dataset.abrirCarga}"]`, main);
          form.hidden = false; abrir.hidden = true;
          $('input', form).focus(); $('input', form).select();
          return;
        }
        const cancelar = e.target.closest('[data-cancelar-carga]');
        if (cancelar) {
          const form = cancelar.closest('form');
          form.hidden = true;
          $(`[data-abrir-carga="${form.dataset.cargar}"]`, main).hidden = false;
        }
      });

      main.addEventListener('submit', async (e) => {
        const form = e.target.closest('[data-cargar]');
        if (!form) return;
        e.preventDefault();
        const fila = datos.reponer[Number(form.dataset.cargar)];
        const entrada = $('input', form), error = $('[data-error-carga]', form);
        const n = Number(entrada.value);
        error.textContent = '';
        if (!Number.isInteger(n) || n < 1 || n > 1000) { error.textContent = 'Escribe una cantidad entre 1 y 1000.'; entrada.focus(); return; }
        const rc = await conEspera($('button[type="submit"]', form), 'Guardando…', () => Api.admin.agregarStock(fila.codigo, fila.talla, fila.numero_tienda, n));
        if (!rc || rc.error) { error.textContent = rc ? rc.error : ''; return; }
        const nuevo = Number(rc.datos);
        fila.existencia = nuevo;
        const li = form.closest('li');
        const quedan = $('[data-quedan]', li);
        quedan.textContent = `quedan ${nuevo}`;
        quedan.className = '';
        form.hidden = true;
        const boton = $(`[data-abrir-carga="${form.dataset.cargar}"]`, li);
        if (nuevo > Number(fila.minimo)) {
          li.classList.add('reporte-reponer--listo');
          boton.remove();
          quedan.insertAdjacentHTML('afterend', ' <span class="reporte-repuesto">' + icono('check') + 'Repuesto</span>');
        } else boton.hidden = false;
        const texto = `Entraron ${plural(n, 'unidad', 'unidades')} de ${fila.producto}${fila.talla === 'U' ? '' : ' talla ' + fila.talla} en ${fila.tienda.replace('ATHLETIX ', '')}. Ahora hay ${nuevo}.`;
        aviso(texto);
        anunciar(texto);
      });
    }
  };
}
/* ======================= Clientes (solo administrador) ======================= */
async function controladorAdminClientes() {
  const ok = soloAdmin('clientes'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  const r = await Api.admin.clientes();
  if (r.error) return { titulo: 'Clientes', seccion: 'admin', html: errorCargaHtml(r.error) };
  return {
    titulo: 'Clientes (administrador)',
    seccion: 'admin',
    html: vistaAdminClientes({ clientes: r.datos || [], leido: new Date().toISOString() }),
    montar(main) {
      $('[data-actualizar-clientes]', main).addEventListener('click', () => render());
      $('#buscar-cliente-admin', main).addEventListener('input', (e) => {
        const q = e.target.value.trim().toLowerCase();
        let visibles = 0;
        $$('tbody tr', main).forEach((tr) => { tr.hidden = !!q && !tr.dataset.buscar.includes(q); if (!tr.hidden) visibles++; });
        $('#clientes-sin-resultado', main).hidden = visibles > 0;
      });
    }
  };
}
/* ======================= Equipo: roles del personal (solo administrador) ======================= */
async function controladorAdminEquipo() {
  const ok = soloAdmin('equipo'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  const [r, rc] = await Promise.all([Api.admin.equipo(), Api.admin.clientes()]);
  if (r.error || rc.error) return { titulo: 'Equipo', seccion: 'admin', html: errorCargaHtml(r.error || rc.error) };
  const clientes = rc.datos || [];
  const roles = (r.datos && r.datos.roles) || [];
  const equipo = (r.datos && r.datos.equipo) || [];
  return {
    titulo: 'Equipo (administrador)',
    seccion: 'admin',
    html: vistaAdminEquipo({ equipo, roles, clientes }),
    montar(main) {
      const form = $('#form-rol', main);
      const rol = $('#rol-rol', form);
      const tienda = $('#rol-tienda', form);
      const error = $('#rol-error', form);
      // La tienda es obligatoria para el encargado; el administrador y el financiero ven todas
      const ajustar = () => {
        const r1 = roles.find((x) => x.codigo === rol.value);
        $('#rol-descripcion', form).textContent = rol.value === 'CLIENTE'
          ? 'Compra en la tienda, usa su carrito, favoritos y reseñas, y ve solo sus pedidos. No entra al panel.'
          : (r1 ? r1.descripcion : '');
        const conTienda = ['ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO'].includes(rol.value);
        $('#campo-tienda', form).hidden = !conTienda;
        tienda.options[0].hidden = rol.value === 'ENCARGADO_SUCURSAL';
        if (rol.value === 'ENCARGADO_SUCURSAL' && !tienda.value) tienda.value = '1';
      };
      rol.addEventListener('change', ajustar);
      ajustar();
      // Filtro de la lista de clientes
      $('#buscar-cliente', form).addEventListener('input', (e) => {
        const q = e.target.value.trim().toLowerCase();
        let visibles = 0;
        $$('#lista-clientes li', form).forEach((li) => { li.hidden = !!q && !li.dataset.buscar.includes(q); if (!li.hidden) visibles++; });
        $('#sin-clientes', form).hidden = visibles > 0;
      });
      // Si ya tiene rol, se muestran su rol y su tienda para cambiarlos
      form.addEventListener('change', (e) => {
        if (e.target.name !== 'cliente') return;
        const actual = equipo.find((x) => x.correo === e.target.value);
        if (actual) { rol.value = actual.rol; ajustar(); tienda.value = actual.tienda ? String(actual.tienda) : ''; }
        else if (rol.value === 'CLIENTE') { rol.value = roles[0] ? roles[0].codigo : ''; ajustar(); }
      });
      form.addEventListener('submit', async (e) => {
        e.preventDefault();
        error.textContent = '';
        const elegido = $('input[name="cliente"]:checked', form);
        if (!elegido) { error.textContent = 'Elige a la persona de la lista.'; $('#buscar-cliente', form).focus(); return; }
        const correo = elegido.value;
        const nombre = elegido.closest('label').querySelector('strong').textContent;
        // Cliente = sin rol: se le quita el que tenga
        if (rol.value === 'CLIENTE') {
          const actual = equipo.find((x) => x.correo === correo);
          if (!actual) { error.textContent = `${nombre} ya es cliente.`; return; }
          const rq = await conEspera($('button[type="submit"]', form), 'Guardando…', () => Api.admin.quitarRol(actual.usuario));
          if (!rq || rq.error) { error.textContent = rq ? rq.error : ''; return; }
          aviso(`Listo: ${nombre} ahora es cliente y ya no entra al panel.`);
          render();
          return;
        }
        const t = $('#campo-tienda', form).hidden ? null : Number(tienda.value) || null;
        const r2 = await conEspera($('button[type="submit"]', form), 'Guardando…', () => Api.admin.asignarRol(correo, rol.value, t));
        if (!r2 || r2.error) { error.textContent = r2 ? r2.error : ''; return; }
        aviso(`Listo: ${nombre} ahora es ${NOMBRE_ROL[rol.value] || rol.value}.`);
        render();
      });
      main.addEventListener('click', async (e) => {
        const b = e.target.closest('[data-quitar]');
        if (!b) return;
        if (!(await confirmar('¿Quitar el rol?', `${b.dataset.nombre} vuelve a ser cliente y ya no podrá entrar al panel.`, 'Sí, quitar'))) return;
        const r3 = await conEspera(b, 'Quitando…', () => Api.admin.quitarRol(b.dataset.quitar));
        if (!r3 || r3.error) { if (r3) aviso(r3.error, 'error'); return; }
        aviso(`${b.dataset.nombre} ya no tiene rol en la tienda.`);
        render();
      });
    }
  };
}
/* ======================= Stock (administrador) ======================= */
/* Existencias de cada producto por talla, con la última reducción (de qué cantidad a cuál) y los movimientos */
const STOCK_BAJO = 5;
// Iniciales de cada tienda para el detalle por bodega de cada talla
const INICIAL_TIENDA = [['ATHLETIX Quicentro', 'Q'], ['ATHLETIX El Recreo', 'R'], ['ATHLETIX Mall del Sol', 'M']];
const SEGUNDOS_STOCK = 15;
async function controladorAdminStock(partes, params) {
  const ok = soloAdmin('stock'); if (!ok) return null; if (ok === 'no') return controladorNoEncontrada();
  const r = await Api.admin.stock();
  if (r.error) return { titulo: 'Stock', seccion: 'admin', html: errorCargaHtml(r.error) };
  return {
    titulo: 'Stock (administrador)',
    seccion: 'admin',
    html: vistaAdminStock(),
    montar(main) {
      let datos = r.datos;
      const verInicial = params && params.get('ver');
      if (['bajo', 'agotado', 'movidos'].includes(verInicial)) $('#ver-stock', main).value = verInicial;
      let vistos = new Set((datos.movimientos || []).map((m) => m.id));
      let resaltar = new Set();
      // Pueden cargar stock el administrador y el gestor de inventario (la base lo vuelve a revisar)
      const cargaStock = !!(estado.rol && ['ADMINISTRADOR', 'GESTOR_INVENTARIO'].includes(estado.rol.rol));
      if (cargaStock) { const th = $('.tabla-stock thead tr', main); if (th) th.insertAdjacentHTML('beforeend', '<th scope="col"><span class="solo-lector">Acción</span></th>'); }
      const filtros = () => ({ q: $('#buscar-stock', main).value.trim().toLowerCase(), ver: $('#ver-stock', main).value, cat: $('#cat-stock', main).value, tienda: $('#tienda-stock', main).value });
      // Un empleado con tienda asignada solo tiene su bodega: el filtro queda en esa tienda
      if (estado.rol && estado.rol.tienda_nombre) { $('#tienda-stock', main).value = estado.rol.tienda_nombre; $('#tienda-stock', main).disabled = true; }
      const hace = (f) => { const min = Math.round((Date.now() - new Date(f)) / 60000); return min < 1 ? 'hace un momento' : min < 60 ? `hace ${min} min` : fechaHora(f); };
      const pintar = () => {
        const f = filtros();
        const porProducto = {};
        // Con una tienda elegida, cada talla muestra las unidades de esa bodega
        const tallasV = datos.tallas.map((t) => (f.tienda === 'todas' ? t : { ...t, cantidad: Number((t.bodegas || {})[f.tienda] || 0) }));
        tallasV.forEach((t) => { (porProducto[t.producto] = porProducto[t.producto] || []).push(t); });
        const movs = datos.movimientos || [];
        const filas = PRODUCTOS.map((p) => {
          const tallas = (porProducto[p.dbId] || []).sort((a, b) => String(a.talla).localeCompare(String(b.talla), 'es', { numeric: true }));
          const total = tallas.reduce((s, t) => s + t.cantidad, 0);
          const reduccion = movs.find((m) => m.producto === p.dbId && m.cantidad < 0);
          const movido = movs.some((m) => m.producto === p.dbId);
          return { p, tallas, total, reduccion, movido };
        }).filter(({ p, total, movido }) =>
          (!f.q || p.nombre.toLowerCase().includes(f.q) || String(p.dbId).toLowerCase().includes(f.q)) &&
          (f.cat === 'todas' || p.categoria === f.cat) &&
          (f.ver === 'todos' || (f.ver === 'bajo' && total > 0 && total <= STOCK_BAJO) || (f.ver === 'agotado' && total === 0) || (f.ver === 'movidos' && movido)));
        const todas = tallasV.reduce((s, t) => s + t.cantidad, 0);
        const hoy = new Date().toDateString();
        const vendidasHoy = movs.filter((m) => m.motivo === 'Venta' && new Date(m.fecha).toDateString() === hoy).reduce((s, m) => s - m.cantidad, 0);
        const totales = PRODUCTOS.filter((p) => porProducto[p.dbId]).map((p) => porProducto[p.dbId].reduce((s, t) => s + t.cantidad, 0));
        $('#stock-resumen', main).innerHTML = `
          <div><dt>Unidades en stock${f.tienda === 'todas' ? '' : ' · ' + esc(f.tienda.replace('ATHLETIX ', ''))}</dt><dd>${todas.toLocaleString('es-EC')}</dd></div>
          <div><dt>Vendidas hoy</dt><dd>${vendidasHoy}</dd></div>
          <div><dt>Stock bajo</dt><dd>${totales.filter((t) => t > 0 && t <= STOCK_BAJO).length}</dd></div>
          <div><dt>Agotados</dt><dd>${totales.filter((t) => t === 0).length}</dd></div>`;
        $('#stock-filas', main).innerHTML = filas.length ? filas.map(({ p, tallas, total, reduccion }) => `
          <tr class="${resaltar.has(p.dbId) ? 'fila-cambio' : ''}">
            <td><div class="stock-producto">${foto(img(p), { ancho: 48, alto: 48, sizes: 48 })}<span><strong>${esc(p.nombre)}</strong><span class="texto-suave">Cód. ${esc(p.dbId)} · ${CATEGORIAS[p.categoria] || ''}</span></span></div></td>
            <td><ul class="chips-stock">${tallas.map((t) => `<li class="${t.cantidad === 0 ? 'agotado' : t.cantidad <= STOCK_BAJO ? 'bajo' : ''}" title="${esc(Object.entries(t.bodegas || {}).map(([b, n]) => `${b.replace('ATHLETIX ', '')}: ${n}`).join(' · '))}">${t.talla ? `<span>${esc(t.talla)}</span>` : '<span>Única</span>'}<strong>${t.cantidad}</strong>${f.tienda === 'todas' && t.bodegas ? `<small class="chips-stock__bodegas" aria-label="${esc(Object.entries(t.bodegas).map(([b, n]) => `${b.replace('ATHLETIX ', '')} ${n}`).join(', '))}">${INICIAL_TIENDA.map(([nombre, ini]) => `${ini} ${Number(t.bodegas[nombre] || 0)}`).join(' · ')}</small>` : ''}</li>`).join('')}</ul></td>
            <td class="num"><strong>${total}</strong>${!tallas.length ? '' : total === 0 ? ' <span class="estado estado--cancelado">Agotado</span>' : total <= STOCK_BAJO ? ' <span class="estado estado--preparando">Bajo</span>' : ''}</td>
            <td>${reduccion ? `<span class="reduccion"><strong class="menos">${reduccion.cantidad}</strong>${reduccion.talla ? ` talla ${esc(reduccion.talla)}` : ''} · ${reduccion.antes} → <strong>${reduccion.despues}</strong></span><span class="texto-suave d-bloque">${esc(reduccion.motivo)}${reduccion.bodega ? ` en <strong>${esc(reduccion.bodega.replace('ATHLETIX ', ''))}</strong>` : ''}${reduccion.pedido ? ` · <a href="orden.html?pedido=${reduccion.pedido.id}">${esc(reduccion.pedido.numero)}</a>` : ''} · ${hace(reduccion.fecha)}</span>` : '<span class="texto-suave">Sin ventas todavía</span>'}</td>
            ${cargaStock ? `<td><button class="boton boton--secundario boton--pequeno" type="button" data-cargar-stock="${esc(p.dbId)}">${icono('mas')}Agregar</button></td>` : ''}
          </tr>`).join('') : `<tr><td colspan="${cargaStock ? 5 : 4}" class="texto-suave">No hay productos con este filtro.</td></tr>`;
        paginar($('#stock-filas', main), 12);
        $('#stock-movimientos', main).innerHTML = movs === null || !movs.length
          ? `<tr><td colspan="7" class="texto-suave">${movs === null ? 'El registro de movimientos todavía no está activo en la base (script 19).' : 'Todavía no hay movimientos. Aparecerán apenas un cliente compre.'}</td></tr>`
          : movs.slice(0, 60).map((m) => { const p = productoPorDbId(m.producto); return `<tr class="${resaltar.has(m.producto) && !vistos.has(m.id) ? 'fila-cambio' : ''}"><td>${fechaHora(m.fecha)}</td><td>${esc(p ? p.nombre : m.producto)}</td><td>${esc(m.talla || 'Única')}</td><td>${esc(m.motivo)}${m.bodega ? `<span class="texto-suave d-bloque">Bodega ${esc(m.bodega.replace('ATHLETIX ', ''))}</span>` : ''}</td><td class="num"><strong class="${m.cantidad < 0 ? 'menos' : 'mas'}">${m.cantidad > 0 ? '+' : ''}${m.cantidad}</strong></td><td>${m.antes} → <strong>${m.despues}</strong></td><td>${m.pedido ? `<a href="orden.html?pedido=${m.pedido.id}">${esc(m.pedido.numero)}</a>` : '—'}</td></tr>`; }).join('');
        paginar($('#stock-movimientos', main), 10);
      };
      pintar();
      $('#filtro-stock', main).addEventListener('input', () => { $('#stock-filas', main).dataset.pagina = 1; pintar(); });
      // Agregar stock: el administrador y el gestor de inventario, en la bodega de la tienda que elijan (o la suya)
      main.addEventListener('click', (e) => {
        const b = e.target.closest('[data-cargar-stock]');
        if (!b) return;
        const p = productoPorDbId(b.dataset.cargarStock);
        if (!p) return;
        const tallas = datos.tallas.filter((t) => t.producto === p.dbId).sort((a, c) => String(a.talla).localeCompare(String(c.talla), 'es', { numeric: true }));
        const fija = estado.rol && estado.rol.tienda ? Number(estado.rol.tienda) : null;
        const tiendas = fija ? [fija] : [1, 2, 3];
        const elegidaFiltro = { 'ATHLETIX Quicentro': 1, 'ATHLETIX El Recreo': 2, 'ATHLETIX Mall del Sol': 3 }[$('#tienda-stock', main).value];
        const porTienda = (t, n) => Number((t.bodegas || {})['ATHLETIX ' + nombreTiendaCorto(n)] || 0);
        abrirDialogo(`
          <h2 class="dialogo__titulo" id="dialogo-titulo">Agregar stock</h2>
          <div class="stock-producto" style="margin-bottom:1rem">${foto(img(p), { ancho: 48, alto: 48, sizes: 48 })}<span><strong>${esc(p.nombre)}</strong><span class="texto-suave">Cód. ${esc(p.dbId)}</span></span></div>
          <form id="form-cargar" class="formulario" novalidate style="display:grid;gap:1rem">
            <div class="campo"><label for="cs-talla">Talla</label><select id="cs-talla">${tallas.map((t) => `<option value="${esc(t.talla || 'U')}">${t.talla ? 'Talla ' + esc(t.talla) : 'Única'} · hay ${tiendas.map((n) => `${nombreTiendaCorto(n)} ${porTienda(t, n)}`).join(', ')}</option>`).join('')}</select></div>
            <div class="campo"><label for="cs-tienda">Tienda (bodega)</label><select id="cs-tienda" ${fija ? 'disabled' : ''}>${tiendas.map((n) => `<option value="${n}" ${n === (fija || elegidaFiltro) ? 'selected' : ''}>${esc(nombreTiendaCorto(n))} (B00${n}${n === 3 ? ', servidor Guayaquil' : ', servidor Quito'})</option>`).join('')}</select></div>
            <div class="campo"><label for="cs-cantidad">Unidades que llegan</label><input id="cs-cantidad" type="number" min="1" max="1000" value="5" inputmode="numeric"><p class="campo__ayuda" id="cs-ayuda"></p></div>
            <p class="alerta" id="cs-error" role="alert" hidden></p>
            <div class="dialogo__botones">
              <button class="boton boton--secundario" type="button" data-cerrar-dialogo>Cancelar</button>
              <button class="boton boton--principal" type="submit">${icono('mas')}Agregar al stock</button>
            </div>
          </form>`, {
          alAbrir: (d) => {
            const f = $('#form-cargar', d);
            const ayuda = () => {
              const t = tallas.find((x) => (x.talla || 'U') === $('#cs-talla', f).value);
              const n = Number($('#cs-tienda', f).value);
              const sum = Number($('#cs-cantidad', f).value) || 0;
              const hay = t ? porTienda(t, n) : 0;
              $('#cs-ayuda', f).textContent = `En ${nombreTiendaCorto(n)} hay ${hay}; quedarán ${hay + Math.max(0, sum)}. Queda registrado en el kardex como AJUSTE ENTRADA.`;
            };
            f.addEventListener('input', ayuda); f.addEventListener('change', ayuda); ayuda();
            $('#cs-cantidad', f).focus(); $('#cs-cantidad', f).select();
            f.addEventListener('submit', async (ev) => {
              ev.preventDefault();
              const n = Number($('#cs-cantidad', f).value);
              const err = $('#cs-error', f);
              if (!Number.isInteger(n) || n < 1 || n > 1000) { err.hidden = false; err.textContent = 'Escribe una cantidad entre 1 y 1000.'; $('#cs-cantidad', f).focus(); return; }
              const tienda = Number($('#cs-tienda', f).value);
              const talla = $('#cs-talla', f).value;
              const rc = await conEspera($('button[type="submit"]', f), 'Guardando…', () => Api.admin.agregarStock(p.dbId, talla, tienda, n));
              if (!rc) return;
              if (rc.error) { err.hidden = false; err.textContent = rc.error; return; }
              cerrarDialogo();
              aviso(`Listo: ${p.nombre}${talla !== 'U' ? ' talla ' + talla : ''} en ${nombreTiendaCorto(tienda)} ahora tiene ${rc.datos}.`);
              const r2 = await Api.admin.stock();
              if (!r2.error && main.isConnected) { datos = r2.datos; vistos = new Set((datos.movimientos || []).map((m) => m.id)); resaltar = new Set([p.dbId]); pintar(); }
              cargarCatalogo();
            });
          }
        });
      });
      const reloj = setInterval(async () => {
        if (!main.isConnected) { clearInterval(reloj); return; }
        const r2 = await Api.admin.stock();
        if (r2.error || !main.isConnected) return;
        const nuevos = (r2.datos.movimientos || []).filter((m) => !vistos.has(m.id));
        resaltar = new Set(nuevos.map((m) => m.producto));
        datos = r2.datos;
        pintar();
        vistos = new Set((datos.movimientos || []).map((m) => m.id));
        $('#stock-actualizado', main).textContent = `Actualizado a las ${new Date().toLocaleTimeString('es-EC', { hour: '2-digit', minute: '2-digit', second: '2-digit' })}`;
        const ventas = nuevos.filter((m) => m.motivo === 'Venta');
        if (ventas.length) aviso(`Stock actualizado: se vendieron ${ventas.reduce((s, m) => s - m.cantidad, 0)} unidades.`);
      }, SEGUNDOS_STOCK * 1000);
    }
  };
}
