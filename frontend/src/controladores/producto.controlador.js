/* ATHLETIX · Controlador de productos: inicio, catálogo con filtros y detalle con reseñas */
'use strict';

/* ======================= Inicio ======================= */
function controladorInicio() {
  const destacado = producto('vx');
  const cats = [
    ['calzado', 'Calzado', 'Para entrenar y competir', 'sf', 'Ver calzado', 'Par de zapatillas de running azules'],
    ['tecnologia', 'Tecnología e implementos', 'Relojes, sensores, audio e hidratación', 'pt', 'Ver tecnología e implementos', 'Reloj GPS deportivo negro'],
    ['entrenamiento', 'Entrenamiento', 'Fuerza, velocidad y agilidad', 'fl', 'Ver entrenamiento', 'Kit de tubos de resistencia con manijas']
  ];
  return {
    titulo: 'Tienda deportiva en línea',
    seccion: 'inicio',
    html: vistaInicio({ destacado, cats, vistos: productosVistos() })
  };
}
/* El filtro de género se muestra en «Todas» y en «Calzado» */
function usaFiltroGenero(cat) { return cat === 'todas' || cat === 'calzado'; }
const textoBotonFiltros = (cat) => (usaFiltroGenero(cat) ? 'Género y precio' : 'Precio');
/* Lo elegido en género y precio, para verlo en el celular sin abrir el panel */
function resumenFiltros(f) {
  const partes = [];
  if (f.pub && f.pub !== 'todos' && usaFiltroGenero(f.cat)) partes.push(f.pub);
  if (f.precio && f.precio !== 'todos') partes.push(RANGOS[f.precio][0]);
  return partes.length ? partes.join(' · ') : 'Todos';
}
function controladorProductos(partes, params) {
  const f = filtrar(params);
  const radio = (grupo, valor, texto, actual) =>
    `<label class="opcion"><input type="radio" name="${grupo}" value="${valor}" ${valor === actual ? 'checked' : ''}> ${texto}</label>`;
  return {
    titulo: f.q ? `Resultados para ${f.q}` : (f.cat !== 'todas' ? CATEGORIAS[f.cat] : 'Productos'),
    seccion: 'productos',
    html: vistaProductos({ f, radio }),
    montar(main) {
      const form = $('#filtros-cuerpo', main);
      const abrir = $('.filtros__abrir', main);
      const mas = $('#filtros-mas', main);
      abrir.addEventListener('click', () => {
        const ab = abrir.getAttribute('aria-expanded') !== 'true';
        abrir.setAttribute('aria-expanded', ab);
        mas.classList.toggle('abierto', ab);
      });
      // Al tocar un filtro se deja la búsqueda escrita y se muestra la categoría elegida
      const aplicar = (conBusqueda) => {
        const p = new URLSearchParams();
        const q = leerRuta().params.get('q');
        if (q && conBusqueda === true) p.set('q', q);
        else { const campo = $('#buscar-texto'); if (campo) campo.value = ''; }
        const d = new FormData(form);
        const cat = d.get('cat');
        if (cat !== 'todas') p.set('cat', cat);
        if (usaFiltroGenero(cat) && d.get('pub') !== 'todos') p.set('pub', d.get('pub'));
        if (d.get('precio') !== 'todos') p.set('precio', d.get('precio'));
        const orden = $('#orden', main).value;
        if (orden !== 'relevancia') p.set('orden', orden);
        history.replaceState(null, '', 'productos.html' + (p.toString() ? '?' + p : ''));
        recordarCatalogo();
        const f2 = filtrar(p);
        // En tecnología y entrenamiento se oculta el género y se vuelve a "Todos"
        const grupoGenero = $('#grupo-publico', main);
        grupoGenero.hidden = !usaFiltroGenero(f2.cat);
        $('#texto-filtros', main).textContent = textoBotonFiltros(f2.cat);
        if (grupoGenero.hidden) $('input[name=pub][value=todos]', grupoGenero).checked = true;
        $('#resultados', main).innerHTML = htmlResultados(f2);
        $('#titulo-catalogo', main).innerHTML = tituloCatalogo(f2);
        $('#conteo', main).textContent = plural(f2.lista.length, 'producto', 'productos');
        document.title = `${f2.cat !== 'todas' ? CATEGORIAS[f2.cat] : 'Productos'} | ATHLETIX`;
        // En celular el panel de filtros se cierra para dejar ver los productos (el botón «Filtros» sigue arriba)
        if (abrir.offsetParent && abrir.getAttribute('aria-expanded') === 'true') { abrir.setAttribute('aria-expanded', 'false'); mas.classList.remove('abierto'); }
        $('#filtros-resumen', main).textContent = resumenFiltros(f2);
        // Lleva la vista al inicio de los productos para ver el resultado del filtro
        const reducir = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
        $('#resultados', main).scrollIntoView({ behavior: reducir ? 'auto' : 'smooth', block: 'start' });
      };
      form.addEventListener('change', () => aplicar(false));
      $('#orden', main).addEventListener('change', () => aplicar(true));
      $('#limpiar-filtros', main).addEventListener('click', () => {
        history.replaceState(null, '', 'productos.html');
        render();
        anunciar('Filtros limpiados. Se muestran todos los productos.');
      });
    }
  };
}
/* ======================= Detalle de producto ======================= */
function controladorProducto(partes) {
  const p = producto(partes[1]);
  if (!p || p.activo === false) return controladorNoEncontrada();
  const tieneTallas = p.tallas.length > 0;
  // Agotado: sin tallas y sin unidades, o con tallas y ninguna con unidades
  const sinStock = tieneTallas ? p.tallas.every((t) => stockDe(p, t) <= 0) : stockDe(p, null) <= 0;
  const vistos = productosVistos(p.id);
  registrarVisto(p.id);
  return {
    titulo: p.nombre,
    seccion: 'productos',
    html: vistaProducto({ p, tieneTallas, sinStock, vistos }),
    montar(main) {
      let vista = 1;
      let cantidad = 1;
      const foto = $('#foto-principal', main);
      const mostrar = (v) => {
        const n = p.vistas.length;
        vista = ((v - 1 + n) % n) + 1;
        cambiarFoto(foto, img(p, vista));
        foto.alt = `${p.nombre}, ${p.vistas[vista - 1]}`;
        $$('.galeria__miniatura', main).forEach((b) => {
          if (Number(b.dataset.vista) === vista) b.setAttribute('aria-current', 'true'); else b.removeAttribute('aria-current');
        });
      };
      $$('[data-paso]', main).forEach((b) => b.addEventListener('click', () => { mostrar(vista + Number(b.dataset.paso)); anunciar(`Foto ${vista} de ${p.vistas.length}: ${p.vistas[vista - 1]}`); }));
      $$('.galeria__miniatura', main).forEach((b) => {
        b.addEventListener('click', () => mostrar(Number(b.dataset.vista)));
        b.addEventListener('mouseenter', () => mostrar(Number(b.dataset.vista)));
      });
      $('#volver', main).addEventListener('click', () => { if (history.length > 1) history.back(); else ir('productos.html'); });

      // Pestañas accesibles
      const tabs = $$('[role="tab"]', main);
      const activar = (tab, enfocar = true) => {
        tabs.forEach((t) => {
          const activa = t === tab;
          t.setAttribute('aria-selected', activa);
          t.tabIndex = activa ? 0 : -1;
          $('#' + t.getAttribute('aria-controls'), main).hidden = !activa;
        });
        if (enfocar) tab.focus();
      };
      tabs.forEach((t, i) => {
        t.addEventListener('click', () => activar(t));
        t.addEventListener('keydown', (e) => {
          const mov = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
          if (mov) { e.preventDefault(); activar(tabs[(i + mov + tabs.length) % tabs.length]); }
          if (e.key === 'Home') { e.preventDefault(); activar(tabs[0]); }
          if (e.key === 'End') { e.preventDefault(); activar(tabs[tabs.length - 1]); }
        });
      });
      main.addEventListener('click', (e) => {
        if (!e.target.closest('[data-ir-opiniones]')) return;
        const t = $('#pestana-opin', main);
        activar(t, false);
        t.scrollIntoView({ behavior: 'smooth', block: 'start' });
        t.focus({ preventScroll: true });
      });

      // Cantidad: se puede llevar todo el stock disponible
      const salida = $('#cantidad', main);
      const [menos, mas] = $$('[data-cambio]', main);
      const grupoTallas = $('#grupo-tallas', main);
      const tallaElegida = () => { const t = $('input[name="talla"]:checked', main); return t ? t.value : null; };
      const maximo = () => Math.max(1, maxPorTienda(p, tieneTallas ? tallaElegida() : null) || 1);
      const pintarCantidad = () => {
        cantidad = Math.min(cantidad, maximo());
        salida.textContent = cantidad;
        menos.disabled = cantidad <= 1;
        mas.disabled = cantidad >= maximo();
        const stock = stockDe(p, tieneTallas ? tallaElegida() : null);
        $('#limite-cantidad', main).textContent = tieneTallas && !tallaElegida()
          ? 'Elige tu talla para ver cuántas unidades hay'
          : stock > 0 && stock <= POCAS_UNIDADES
            ? (stock === 1 ? `¡Queda solo 1 unidad${tieneTallas ? ' en esta talla' : ''}!` : `¡Quedan solo ${stock} unidades${tieneTallas ? ' en esta talla' : ''}! Puedes llevarlas todas.`)
            : maximo() < stock
              ? `Disponibles: ${plural(stock, 'unidad', 'unidades')}${tieneTallas ? ' en esta talla' : ''}. En un pedido llevas hasta ${maximo()}, lo que tiene la tienda con más.`
              : `Disponibles: ${plural(stock, 'unidad', 'unidades')}${tieneTallas ? ' en esta talla' : ''}. Puedes llevarlas todas.`;
        $('#limite-cantidad', main).classList.toggle('limite--pocas', stock > 0 && stock <= POCAS_UNIDADES && !(tieneTallas && !tallaElegida()));
        const todo = $('#llevar-todo', main);
        if (todo) { todo.hidden = (tieneTallas && !tallaElegida()) || maximo() < 2; todo.textContent = `Llevar todo (${maximo()})`; }
        // Cuánto hay en cada tienda: se retira en una sola, así que el total no siempre se puede llevar junto
        const zonaTiendas = $('#por-tienda', main);
        const talla = tieneTallas ? tallaElegida() : null;
        if (zonaTiendas) {
          const ver = (!tieneTallas || talla) && hayDatosTienda(p, talla) && stock > 0;
          zonaTiendas.hidden = !ver;
          if (ver) {
            zonaTiendas.innerHTML = `${icono('tienda')}<span>Por tienda: ${[1, 2, 3].map((t) => `${esc(nombreTiendaCorto(t))} <strong>${stockEnTienda(p, talla, t)}</strong>`).join(' · ')}</span>`;
          }
        }
      };
      const todo = $('#llevar-todo', main);
      if (todo) todo.addEventListener('click', () => { cantidad = maximo(); pintarCantidad(); anunciar(`Cantidad: ${cantidad}`); });
      [menos, mas].forEach((b) => b.addEventListener('click', () => {
        cantidad = Math.min(maximo(), Math.max(1, cantidad + Number(b.dataset.cambio)));
        pintarCantidad();
        if (b.disabled) (b === menos ? mas : menos).focus();
      }));
      pintarCantidad();

      if (grupoTallas) {
        grupoTallas.addEventListener('change', (e) => {
          $('#talla-elegida', main).textContent = `Elegida: ${e.target.value}`;
          $('#error-talla', main).hidden = true;
          grupoTallas.classList.remove('campo-error');
          pintarCantidad();
        });
        $('#guia-tallas', main).addEventListener('click', () => abrirGuiaTallas(p));
      }

      $('#form-compra', main).addEventListener('submit', (e) => {
        e.preventDefault();
        let talla = null;
        if (grupoTallas) {
          talla = tallaElegida();
          if (!talla) {
            $('#error-talla', main).hidden = false;
            grupoTallas.classList.add('campo-error');
            const primera = $('input[name="talla"]:not(:disabled)', main);
            if (primera) primera.focus();
            anunciar('Selecciona una talla para agregar el calzado al carrito.');
            return;
          }
        }
        const agregadas = agregarAlCarrito(p.id, talla, cantidad);
        cantidad = 1;
        pintarCantidad();
        mostrarProductoAgregado(p, talla, agregadas);
      });

      cargarResenas(p, main);
    }
  };
}
function abrirGuiaTallas(p) {
  abrirDialogo(`
    <h2 class="dialogo__titulo" id="dialogo-titulo">Guía de tallas${p && p.nombre ? ` · ${esc(p.nombre)}` : ''}</h2>
    ${htmlGuiaTallas(p)}
    <button class="boton boton--principal boton--bloque" type="button" data-cerrar-dialogo style="margin-top:1.25rem">Entendido</button>`, { ancho: true });
}
/* ======================= Reseñas de compra verificada =======================
   Los datos vienen del servicio Resenas (COMELE.RESENA en Supabase) y la lista y el formulario
   los dibujan los componentes de React (componentes/Opiniones.jsx y componentes/FormularioResena.jsx). */
async function cargarResenas(p, main) {
  const zona = $('#zona-resenas', main);
  if (!p.dbId) { zona.innerHTML = '<p class="texto-suave">Las opiniones no están disponibles en este momento.</p>'; return; }
  const r = await Resenas.deProducto(p.dbId);
  if (!zona.isConnected) return;
  if (r.error) {
    window.ResenasReact.desmontar(zona);
    zona.innerHTML = `<p class="alerta" role="alert">${icono('alerta')}<span>${esc(r.error)}</span></p>`;
    return;
  }
  const lista = r.datos || [];
  const total = lista.length;
  const promedio = total ? lista.reduce((s, x) => s + x.estrellas, 0) / total : 0;
  p.rating = promedio; p.opiniones = total;
  $('#calificacion-producto', main).innerHTML = total
    ? `<p class="calificacion">${estrellas(promedio)}<span>${promedio.toFixed(1)}<span class="solo-lector"> de 5</span> · <button class="enlace-boton" type="button" data-ir-opiniones>Ver ${plural(total, 'opinión', 'opiniones')}</button></span></p>`
    : '<p class="calificacion texto-suave">Sin opiniones todavía</p>';
  const mia = estado.cliente ? lista.find((x) => x.mia) : null;
  window.ResenasReact.montarOpiniones(zona, { resenas: lista, alMontar: () => pintarZonaEscribir(p, main, mia) });
}
async function pintarZonaEscribir(p, main, mia) {
  const zona = $('#zona-escribir', main);
  if (!zona) return;
  // Desde el correo de "pedido retirado" se llega con ?resenar=1
  const desdeCorreo = leerRuta().params.get('resenar') === '1';
  if (!estado.sesion) {
    if (desdeCorreo) { aviso('Inicia sesión para escribir tu reseña.'); ir(conVolver('login.html', paginaActual())); return; }
    zona.innerHTML = `<p class="texto-suave">¿Compraste este producto? <a href="${conVolver('login.html', paginaActual())}">Inicia sesión</a> para dejar tu opinión.</p>`;
    return;
  }
  if (!estado.cliente) { zona.innerHTML = ''; return; }
  zona.innerHTML = `<button class="boton boton--secundario boton--bloque" type="button" id="escribir-resena">${icono(mia ? 'editar' : 'estrella')}${mia ? 'Editar mi reseña' : 'Escribir reseña'}</button>
    <div id="resultado-compra" aria-live="polite"></div>`;
  $('#escribir-resena', zona).addEventListener('click', async (e) => {
    const salida = $('#resultado-compra', zona);
    salida.innerHTML = '';
    if (mia) { abrirFormularioResena(p, main, mia); return; }
    // Antes de abrir el formulario se busca en la base una compra de este producto hecha con esta cuenta
    const r = await conEspera(e.currentTarget, 'Verificando tu compra…', () => Api.pedidos.compro(p.dbId));
    if (!r) return;
    if (r.error) { salida.innerHTML = `<p class="alerta" style="margin-top:.75rem">${icono('alerta')}<span>${esc(r.error)}</span></p>`; return; }
    if (!r.datos) {
      salida.innerHTML = `<p class="alerta alerta--error" style="margin-top:.75rem" role="alert">${icono('alerta')}<span><strong>No encontramos una compra de este producto en tu cuenta.</strong> Solo los clientes que compraron este producto pueden dejar una reseña.</span></p>`;
      return;
    }
    abrirFormularioResena(p, main, null, r.datos);
  });
  if (desdeCorreo) {
    history.replaceState(null, '', `producto.html?id=${encodeURIComponent(p.id)}`);
    const pestana = $('#pestana-opin', main);
    if (pestana) { pestana.click(); pestana.scrollIntoView({ block: 'start' }); }
    $('#escribir-resena', zona).click();
  }
}
/* alTerminar: qué hacer después de guardar o borrar (en el producto se recargan sus reseñas; en Mis pedidos se recarga la lista) */
function abrirFormularioResena(p, main, mia, pedidoVerificado, alTerminar) {
  const terminar = alTerminar || (() => cargarResenas(p, main));
  abrirDialogo('<div id="raiz-formulario-resena"></div>', {
    alAbrir: (d) => {
      const raiz = $('#raiz-formulario-resena', d);
      d.addEventListener('close', () => window.ResenasReact.desmontar(raiz), { once: true });
      window.ResenasReact.montarFormulario(raiz, {
        nombreProducto: p.nombre,
        pedido: pedidoVerificado || null,
        mia,
        alGuardar: (valor, comentario) => Resenas.guardar(!!mia, { cedula: estado.cliente.cedula, producto: p.dbId, estrellas: valor, comentario }),
        alBorrar: () => Resenas.borrar(estado.cliente.cedula, p.dbId),
        alTerminar: (mensaje) => { cerrarDialogo(); aviso(mensaje); terminar(); }
      });
    }
  });
}
