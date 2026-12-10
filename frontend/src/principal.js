/* ATHLETIX · Arranque, encabezado, sesión y enrutador */
'use strict';

/* ======================= Catálogo desde la base de datos ======================= */
// La base es la fuente oficial de todos los productos (los que crea el administrador también)
const ORDEN_TALLAS = (a, b) => parseFloat(a) - parseFloat(b);
function desdeBase(f, anterior) {
  const tallas = (f.producto_tallas || []).map((t) => t.talla).filter((t) => t !== 'U').sort(ORDEN_TALLAS);
  const vistas = f.imagenes.length ? f.imagenes.map((i) => i.descripcion) : (anterior ? anterior.vistas : ['vista principal']);
  const claves = anterior ? anterior.claves : normalizar([f.nombre, f.descripcion].join(' ')).split(/[^a-zñ0-9]+/).filter((x) => x.length > 2);
  return {
    id: f.id, dbId: f.id, nombre: f.nombre, categoria: f.categoria, publico: f.publico === 'Unisex' ? null : f.publico,
    precio: Number(f.precio), activo: f.activo, etiqueta: f.etiqueta,
    tallas: f.usa_talla ? tallas : [], vistas, imagenes: f.imagenes.map((i) => i.url),
    descripcion: f.descripcion,
    caracteristicas: f.caracteristicas.length ? f.caracteristicas : (anterior ? anterior.caracteristicas : []),
    ficha: f.ficha.length ? f.ficha : (anterior ? anterior.ficha : []),
    claves,
    stock: Object.fromEntries((f.producto_tallas || []).map((t) => [t.talla, t.stock])),
    // Unidades de cada talla en cada tienda (1 Quicentro, 2 El Recreo, 3 Mall del Sol)
    stockTiendas: Object.fromEntries((f.producto_tallas || []).filter((t) => t.tiendas).map((t) => [t.talla, t.tiendas]))
  };
}
/* Catálogo guardado en el navegador */
const CLAVE_CATALOGO = 'athletix-catalogo-t1';
const CATALOGO_FRESCO_MS = 60 * 1000;  // menos de 1 minuto
let firmaCatalogo = '';
function aplicarCatalogo(filas, notasLista) {
  const notas = new Map((notasLista || []).map((c) => [c.producto_id, c]));
  const anteriores = new Map(PRODUCTOS.map((p) => [p.id, p]));
  const nuevos = filas.map((f) => {
    const p = desdeBase(f, anteriores.get(f.id));
    const n = notas.get(f.id);
    p.rating = n ? Number(n.promedio) : 0;
    p.opiniones = n ? Number(n.opiniones) : 0;
    return p;
  });
  // Se mantiene el orden de datos.js y los productos nuevos del administrador van al final
  const orden = new Map(PRODUCTOS.map((p, i) => [p.id, i]));
  nuevos.sort((a, b) => (orden.has(a.id) ? orden.get(a.id) : 1e6) - (orden.has(b.id) ? orden.get(b.id) : 1e6));
  PRODUCTOS.length = 0;
  PRODUCTOS.push(...nuevos);
}
// Aplica el catálogo guardado (si hay) y devuelve su antigüedad en milisegundos
function catalogoGuardado() {
  try {
    const g = JSON.parse(localStorage.getItem(CLAVE_CATALOGO) || 'null');
    if (!g || !Array.isArray(g.filas) || !g.filas.length) return null;
    aplicarCatalogo(g.filas, g.notas);
    firmaCatalogo = JSON.stringify([g.filas, g.notas || []]);
    return { edad: Date.now() - (g.t || 0) };
  } catch (e) { return null; }
}
// Pide el catálogo a la base
async function cargarCatalogo() {
  const [rp, rc] = await Promise.all([Api.catalogo.productos(), Resenas.calificaciones()]);
  if (rp.error) {
    estado.catalogoConectado = false;
    estado.errorCatalogo = rp.error;
    pintarBannerConexion();
    return false;
  }
  const filas = rp.datos || [];
  const notas = rc.datos || [];
  const firma = JSON.stringify([filas, notas]);
  const cambio = firma !== firmaCatalogo;
  if (filas.length && cambio) {
    aplicarCatalogo(filas, notas);
    firmaCatalogo = firma;
  }
  if (filas.length) { try { localStorage.setItem(CLAVE_CATALOGO, JSON.stringify({ t: Date.now(), filas, notas })); } catch (e) { /* sin espacio: se sigue sin guardar */ } }
  estado.catalogoConectado = filas.length > 0;
  estado.errorCatalogo = filas.length ? '' : 'Los productos todavía no están cargados en la base de datos.';
  pintarBannerConexion();
  return cambio;
}

function pintarBannerConexion() {
  let banner = $('#banner-conexion');
  if (estado.catalogoConectado) { if (banner) banner.remove(); return; }
  if (!banner) {
    banner = document.createElement('div');
    banner.id = 'banner-conexion';
    banner.className = 'banner-conexion';
    banner.setAttribute('role', 'status');
    $('.encabezado').after(banner);
  }
  banner.innerHTML = `<div class="contenedor">${icono('alerta')}<span>${esc(estado.errorCatalogo || 'Sin conexión con la tienda.')} Puedes ver los productos, pero para comprar necesitas conexión.</span>
    <button class="boton-icono" type="button" id="reintentar-conexion">${icono('recargar')}Reintentar</button></div>`;
  $('#reintentar-conexion', banner).addEventListener('click', async (e) => {
    await conEspera(e.currentTarget, 'Conectando…', cargarCatalogo);
    if (estado.catalogoConectado) { aviso('Conexión restablecida.'); render(); }
  });
}

/* ======================= Sesión ======================= */
/* Al iniciar sesión, Supabase avisa (evento SIGNED_IN) y el formulario de ingreso también carga la cuenta */
let cargaDeCuenta = null;
function alIniciarSesion(sesion) {
  const id = sesion && sesion.user ? sesion.user.id : null;
  if (id && cargaDeCuenta && cargaDeCuenta.id === id) return cargaDeCuenta.promesa;
  if (id && estado.sesion && estado.sesion.user.id === id && estado.cliente) { estado.sesion = sesion; return Promise.resolve(); }
  const promesa = cargarCuenta(sesion).finally(() => { if (cargaDeCuenta && cargaDeCuenta.promesa === promesa) cargaDeCuenta = null; });
  cargaDeCuenta = id ? { id, promesa } : null;
  return promesa;
}
async function cargarCuenta(sesion) {
  estado.sesion = sesion;
  estado.cliente = null;
  estado.esAdmin = false; estado.rol = null;
  cargarDatosDeCuenta();
  actualizarContador();
  if (!sesion) { renderCuenta(); return; }
  const r = await Api.cliente.perfil(sesion.user.id);
  if (!r.error && r.datos) {
    estado.cliente = r.datos;
  } else if (!r.error) {
    // Primer ingreso después de confirmar el correo
    const m = sesion.user.user_metadata || {};
    const extranjero = m.pais && m.pais !== 'Ecuador';
    if (m.cedula && m.nombres && m.apellidos && m.telefono && !(extranjero ? Validar.pasaporte(m.cedula) : Validar.cedula(m.cedula))) {
      const rc = await Api.cliente.crear({ id: sesion.user.id, correo: sesion.user.email, cedula: m.cedula, pais: m.pais || 'Ecuador', nombres: m.nombres, apellidos: m.apellidos, telefono: m.telefono, direccion: m.direccion });
      if (!rc.error) estado.cliente = rc.datos;
    }
  }
  if (estado.cliente) {
    [estado.rol] = await Promise.all([Api.cliente.rol(), cargarCuentaDesdeBase()]);
    estado.esAdmin = !!estado.rol;
    actualizarContador();
  }
  estado.nuevos = undefined;
  recordarProveedorCorreo();
  renderCuenta();
  vigilarPedidos();
}

async function cerrarSesion() {
  await Api.auth.salir();
  estado.sesion = null; estado.cliente = null; estado.esAdmin = false; estado.rol = null;
  // El carrito y los favoritos de la cuenta quedan guardados para cuando vuelva a ingresar
  cargarDatosDeCuenta(); actualizarContador();
  clearInterval(vigilanciaPedidos);
  guardarTemporal('tienda', null);
  renderCuenta();
  avisoSesion('salida', 'Cerraste sesión', 'Tu carrito y tus favoritos quedan guardados para cuando vuelvas a ingresar.');
  ir('index.html');
}

/* ======================= Encabezado ======================= */
function actualizarContador() {
  const n = unidadesCarrito();
  $('#contador-carrito').textContent = n;
  $('#contador-carrito-texto').textContent = `, ${plural(n, 'producto', 'productos')}`;
  const f = estado.favoritos.length, cf = $('#contador-favoritos');
  if (cf) { cf.textContent = f; cf.hidden = !f; $('#contador-favoritos-texto').textContent = f ? `, ${plural(f, 'producto', 'productos')}` : ''; }
}

// Franja bajo la barra de navegación con el rol del personal (los clientes no la ven)
function pintarBarraRol() {
  let barra = $('#barra-rol');
  const primera = estado.sesion && estado.rol ? ENLACES_PANEL.find(([k]) => puede(k)) : null;
  if (!primera) { if (barra) barra.remove(); return; }
  if (!barra) {
    barra = document.createElement('div');
    barra.id = 'barra-rol';
    barra.className = 'barra-rol';
    $('.encabezado').insertAdjacentElement('afterend', barra);
  }
  const r = estado.rol;
  barra.innerHTML = `<div class="contenedor barra-rol__fila">
      <p>${icono('escudo')}<span>Tu rol: <strong>${esc(NOMBRE_ROL[r.rol] || r.rol)}</strong>${r.tienda_nombre ? ` · ${esc(r.tienda_nombre.replace('ATHLETIX ', ''))}` : ' · todas las tiendas'}</span></p>
      <a href="${primera[1]}">Ir al panel${icono('derecha')}</a>
    </div>`;
}
function renderCuenta() {
  pintarBarraRol();
  const zona = $('#zona-cuenta');
  if (!estado.sesion) {
    // Desde el botón Ingresar, después de iniciar sesión se va a la portada
    zona.innerHTML = `<a class="cuenta__boton" href="login.html" data-ruta="ingresar">${icono('usuario')}<span class="cuenta__nombre-largo">Ingresar</span></a>`;
    return;
  }
  const nombre = nombreCliente() || 'Mi cuenta';
  // Etiqueta del rol del personal: siempre visible en la barra y lleva a su primera pestaña del panel
  const primera = estado.rol ? ENLACES_PANEL.find(([k]) => puede(k)) : null;
  const textoRol = estado.rol ? `${NOMBRE_ROL[estado.rol.rol] || estado.rol.rol}${estado.rol.tienda_nombre ? ' · ' + estado.rol.tienda_nombre.replace('ATHLETIX ', '') : ''}` : '';
  zona.innerHTML = `
    <button class="cuenta__boton" type="button" aria-expanded="false" aria-controls="menu-cuenta">
      ${icono('usuario')}<span class="cuenta__nombre cuenta__nombre-largo">Hola, ${esc(nombre)}</span>${icono('chevronAbajo')}
      ${estado.esAdmin ? `<span class="insignia insignia--flotante" data-nuevos ${estado.nuevos ? '' : 'hidden'} aria-hidden="true">${estado.nuevos}</span>` : ''}
    </button>
    <ul class="cuenta__menu" id="menu-cuenta" hidden>
      ${estado.cliente ? `<li class="cuenta__quien" role="presentation"><strong>${esc(`${estado.cliente.nombres} ${estado.cliente.apellidos}`)}</strong><span>${esc(estado.cliente.correo || correoSesion())}</span>${estado.rol ? `<em class="cuenta__rol">${esc(textoRol)}</em>` : ''}</li>` : ''}
      <li><a href="perfil.html">${icono('usuario')}Mi perfil</a></li>
      <li><a href="pedidos.html">${icono('paquete')}Mis pedidos</a></li>
      ${estado.esAdmin ? ENLACES_PANEL.filter(([k]) => puede(k)).map(([k, href, ic, t]) => k === 'pedidos'
        ? `<li><a href="admin.html${puede('atender') ? '?estado=Recibido' : ''}">${icono('ajustes')}Panel de pedidos<span class="insignia" data-nuevos ${estado.nuevos ? '' : 'hidden'}>${estado.nuevos}<span class="solo-lector"> pedidos nuevos</span></span></a></li>`
        : `<li><a href="${href}">${icono(ic)}${t}</a></li>`).join('') : ''}
      <li><button type="button" data-accion="cerrar-sesion">${icono('salir')}Cerrar sesión</button></li>
    </ul>`;
  const boton = $('.cuenta__boton', zona);
  const menu = $('#menu-cuenta');
  boton.addEventListener('click', () => {
    const abrir = boton.getAttribute('aria-expanded') !== 'true';
    boton.setAttribute('aria-expanded', abrir);
    menu.hidden = !abrir;
    if (abrir) $('a', menu).focus();
  });
  menu.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') { cerrarMenuCuenta(); boton.focus(); }
  });
}
/* ======================= Aviso de pedidos nuevos (administrador) ======================= */
let vigilanciaPedidos = null;
async function revisarPedidosNuevos() {
  if (!puede('atender')) return;
  const n = await Api.pedidos.nuevos();
  if (n > (estado.nuevos || 0) && estado.nuevos !== undefined) {
    aviso(n - estado.nuevos === 1 ? '¡Tienes un pedido nuevo!' : `¡Tienes ${n - estado.nuevos} pedidos nuevos!`);
    anunciar('Llegó un pedido nuevo. Revísalo en el panel de pedidos.');
  }
  estado.nuevos = n;
  $$('[data-nuevos]').forEach((el) => { el.hidden = !n; el.firstChild.textContent = n; });
}
function vigilarPedidos() {
  clearInterval(vigilanciaPedidos);
  if (!puede('atender')) return;
  revisarPedidosNuevos();
  vigilanciaPedidos = setInterval(revisarPedidosNuevos, 60000);
}

function cerrarMenuCuenta() {
  const b = $('.cuenta__boton[aria-expanded]');
  if (b) { b.setAttribute('aria-expanded', 'false'); $('#menu-cuenta').hidden = true; }
}

function iniciarEncabezado() {
  const botonMenu = $('.boton-menu');
  const nav = $('#menu-principal');
  botonMenu.addEventListener('click', () => {
    const abrir = botonMenu.getAttribute('aria-expanded') !== 'true';
    botonMenu.setAttribute('aria-expanded', abrir);
    nav.classList.toggle('abierta', abrir);
  });
  $('.buscador').addEventListener('submit', (e) => {
    e.preventDefault();
    const q = $('#buscar-texto').value.trim().slice(0, 80);
    ir(q ? 'productos.html?q=' + encodeURIComponent(q) : 'productos.html');
  });
  iniciarSugerencias();
  document.addEventListener('click', (e) => {
    if (e.target === dialogo()) cerrarDialogo();  // clic en el fondo del diálogo
    if (e.target.closest('[data-cerrar-dialogo]')) cerrarDialogo();
    if (e.target.closest('[data-accion="cerrar-sesion"]')) { cerrarMenuCuenta(); cerrarSesion(); return; }
    const contacto = e.target.closest('a[href^="mailto:"]:not([data-app-correo])');
    if (contacto) { e.preventDefault(); escribirnos(contacto.getAttribute('href')); return; }
    if (!e.target.closest('#zona-cuenta')) cerrarMenuCuenta();
  });
  $('.saltar').addEventListener('click', (e) => { e.preventDefault(); $('#contenido').focus(); });
}

/* ======================= Sugerencias del buscador ======================= */
// Mientras el cliente escribe se muestran hasta 5 productos; con las flechas se elige y con Enter se abre
function iniciarSugerencias() {
  const form = $('.buscador');
  const campo = $('#buscar-texto');
  const lista = document.createElement('ul');
  lista.id = 'sugerencias';
  lista.className = 'sugerencias';
  lista.setAttribute('role', 'listbox');
  lista.setAttribute('aria-label', 'Sugerencias de búsqueda');
  lista.hidden = true;
  form.appendChild(lista);
  campo.setAttribute('role', 'combobox');
  campo.setAttribute('aria-autocomplete', 'list');
  campo.setAttribute('aria-controls', 'sugerencias');
  campo.setAttribute('aria-expanded', 'false');
  let opciones = [];
  let activa = -1;
  let espera = null;
  const cerrar = () => { lista.hidden = true; campo.setAttribute('aria-expanded', 'false'); campo.removeAttribute('aria-activedescendant'); activa = -1; };
  const marcar = (i) => {
    activa = i;
    $$('[role="option"]', lista).forEach((o, k) => o.setAttribute('aria-selected', k === i));
    if (i >= 0) campo.setAttribute('aria-activedescendant', `sugerencia-${i}`); else campo.removeAttribute('aria-activedescendant');
  };
  const mostrar = () => {
    const q = campo.value.trim().slice(0, 80);
    if (q.length < 2 || !PRODUCTOS.length) { cerrar(); return; }
    const encontrados = buscar(PRODUCTOS.filter((p) => p.activo !== false), q).slice(0, 5);
    opciones = [...encontrados.map((p) => ({ url: `producto.html?id=${p.id}`, p })), { url: 'productos.html?q=' + encodeURIComponent(q), todos: q }];
    lista.innerHTML = opciones.map((o, i) => o.p
      ? `<li id="sugerencia-${i}" role="option" aria-selected="false" class="sugerencia" data-url="${o.url}">${foto(img(o.p), { ancho: 40, alto: 40, sizes: 40, alt: '', lazy: false })}<span class="sugerencia__texto"><strong>${esc(o.p.nombre)}</strong><span class="texto-suave">${CATEGORIAS[o.p.categoria]} · ${dinero(precioFinal(o.p))}</span></span></li>`
      : `<li id="sugerencia-${i}" role="option" aria-selected="false" class="sugerencia sugerencia--todos" data-url="${o.url}">${icono('lupa')}<span>${encontrados.length ? 'Ver todos los resultados para' : 'Buscar'} «${esc(o.todos)}»</span></li>`).join('');
    lista.hidden = false;
    campo.setAttribute('aria-expanded', 'true');
    marcar(-1);
  };
  campo.addEventListener('input', () => { clearTimeout(espera); espera = setTimeout(mostrar, 120); });
  campo.addEventListener('focus', () => { if (campo.value.trim().length >= 2) mostrar(); });
  campo.addEventListener('keydown', (e) => {
    if (lista.hidden) return;
    if (e.key === 'ArrowDown') { e.preventDefault(); marcar((activa + 1) % opciones.length); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); marcar(activa <= 0 ? opciones.length - 1 : activa - 1); }
    else if (e.key === 'Escape') { cerrar(); }
    else if (e.key === 'Enter' && activa >= 0) { e.preventDefault(); const url = opciones[activa].url; cerrar(); ir(url); }
  });
  // mousedown para que el clic llegue antes de que el campo pierda el foco
  lista.addEventListener('mousedown', (e) => {
    const o = e.target.closest('[role="option"]');
    if (!o) return;
    e.preventDefault();
    cerrar();
    ir(o.dataset.url);
  });
  campo.addEventListener('blur', () => setTimeout(cerrar, 150));
}

/* ======================= Contacto por correo ======================= */
/* El correo de la tienda abre el correo web del cliente (Gmail, Outlook/Hotmail o Yahoo) según el correo de su cuenta */
const CORREOS_WEB = {
  gmail: ['Gmail', (a, s) => `https://mail.google.com/mail/?view=cm&fs=1&to=${a}&su=${s}`],
  outlook: ['Outlook / Hotmail', (a, s) => `https://outlook.live.com/mail/0/deeplink/compose?to=${a}&subject=${s}`],
  yahoo: ['Yahoo', (a, s) => `https://compose.mail.yahoo.com/?to=${a}&subject=${s}`]
};
function proveedorDeCorreo(correo) {
  const d = String(correo || '').split('@')[1] || '';
  if (/^(gmail|googlemail)\./.test(d)) return 'gmail';
  if (/^(hotmail|outlook|live|msn)\./.test(d)) return 'outlook';
  if (/^(yahoo|ymail)\./.test(d)) return 'yahoo';
  return '';
}
function escribirnos(mailto) {
  const [destino, consulta = ''] = mailto.replace(/^mailto:/, '').split('?');
  const asunto = new URLSearchParams(consulta).get('subject') || 'Consulta ATHLETIX';
  const a = encodeURIComponent(destino), s = encodeURIComponent(asunto);
  // Proveedor del correo de la cuenta
  let prov = proveedorDeCorreo(estado.cliente ? estado.cliente.correo : correoSesion());
  if (!prov) { try { prov = localStorage.getItem('athletix-proveedor-correo') || ''; } catch (e) { prov = ''; } }
  if (!CORREOS_WEB[prov]) prov = 'gmail';
  aviso(`Abriendo ${CORREOS_WEB[prov][0]} para escribirnos…`);
  window.open(CORREOS_WEB[prov][1](a, s), '_blank', 'noopener');
}
// Se recuerda el proveedor del correo de quien inició sesión, para el botón de contacto aunque luego salga
function recordarProveedorCorreo() {
  const prov = proveedorDeCorreo(estado.cliente ? estado.cliente.correo : correoSesion());
  if (prov) { try { localStorage.setItem('athletix-proveedor-correo', prov); } catch (e) {} }
}

/* ======================= Enrutador ======================= */
/* Cada archivo HTML indica qué pantalla es con <body data-pagina="...">; los datos extra van en la dirección (?id=vx) */
function leerRuta() {
  const params = new URLSearchParams(location.search);
  const pagina = document.body.dataset.pagina || '';
  const partes = pagina.split('/').filter(Boolean);
  if (partes[0] === 'producto') partes[1] = params.get('id') || '';
  return { partes, params };
}

const ARCHIVOS = { '': 'index.html', productos: 'productos.html', producto: 'producto.html', carrito: 'carrito.html', ingresar: 'login.html',
  registro: 'registro.html', 'verifica-correo': 'confirmar-correo.html', 'completar-perfil': 'completar-perfil.html', recuperar: 'recuperar.html',
  'nueva-clave': 'nueva-clave.html', retiro: 'retiro.html', pago: 'pago.html', confirmacion: 'confirmacion.html', pedidos: 'pedidos.html',
  perfil: 'perfil.html', admin: 'admin.html', ayuda: 'ayuda.html', orden: 'orden.html',
  'admin-productos': 'admin-productos.html', 'admin-producto': 'admin-producto.html', 'admin-pagos': 'admin-pagos.html', 'admin-stock': 'admin-stock.html', 'admin-reportes': 'admin-reportes.html', 'admin-equipo': 'admin-equipo.html', 'admin-clientes': 'admin-clientes.html', favoritos: 'favoritos.html', 'quienes-somos': 'quienes-somos.html' };

const ARCHIVO_PERFIL = { '': 'perfil.html', pagos: 'metodos-pago.html', seguridad: 'cambiar-clave.html' };
// Rutas que no muestran productos
const RUTAS_SIN_CATALOGO = new Set(['ingresar', 'registro', 'verifica-correo', 'completar-perfil', 'recuperar', 'nueva-clave', 'perfil', 'ayuda', 'quienes-somos']);
// Rutas que siempre piden el catálogo al día (precios y stock exactos)
const RUTAS_CATALOGO_AL_DIA = new Set(['carrito', 'retiro', 'pago', 'admin', 'admin-productos', 'admin-producto', 'admin-stock', 'admin-pagos', 'admin-reportes', 'admin-equipo', 'admin-clientes']);
const CLAVE_GOOGLE = 'athletix-google-activo';
/* Controlador de cada ruta (cada controlador prepara los datos y llama a su vista en vistas/) */
const CONTROLADORES = {
  '': 'controladorInicio',
  productos: 'controladorProductos',
  producto: 'controladorProducto',
  carrito: 'controladorCarrito',
  ingresar: 'controladorIngresar',
  registro: 'controladorRegistro',
  'verifica-correo': 'controladorVerificaCorreo',
  'completar-perfil': 'controladorCompletarPerfil',
  recuperar: 'controladorRecuperar',
  'nueva-clave': 'controladorNuevaClave',
  retiro: 'controladorRetiro',
  pago: 'controladorPago',
  confirmacion: 'controladorConfirmacion',
  pedidos: 'controladorPedidos',
  perfil: 'controladorPerfil',
  admin: 'controladorAdmin',
  'admin-productos': 'controladorAdminProductos',
  'admin-producto': 'controladorAdminProducto',
  'admin-pagos': 'controladorAdminPagos',
  'admin-stock': 'controladorAdminStock',
  'admin-reportes': 'controladorAdminReportes',
  'admin-equipo': 'controladorAdminEquipo',
  'admin-clientes': 'controladorAdminClientes',
  orden: 'controladorOrden',
  favoritos: 'controladorFavoritos',
  ayuda: 'controladorAyuda',
  'quienes-somos': 'controladorQuienesSomos'
};

/* Prefetch: descarga en segundo plano la página siguiente del flujo de compra */
const SIGUIENTE_PASO = {
  producto: { pagina: 'carrito.html', grupos: [] },
  carrito: { pagina: 'retiro.html', grupos: ['cuenta', 'compra'] },
  retiro: { pagina: 'pago.html', grupos: [] },
  pago: { pagina: 'confirmacion.html', grupos: [] }
};
const adelantados = new Set();
function adelantarSiguientePaso(ruta) {
  const sig = SIGUIENTE_PASO[ruta];
  if (!sig) return;
  const urls = [sig.pagina, ...sig.grupos.map((g) => (window.GRUPOS_SITIO || {})[g]).filter(Boolean)];
  const pedir = () => urls.forEach((u) => {
    if (adelantados.has(u)) return;
    adelantados.add(u);
    const l = document.createElement('link');
    l.rel = 'prefetch';
    l.href = u;
    document.head.appendChild(l);
  });
  if ('requestIdleCallback' in window) requestIdleCallback(pedir, { timeout: 3000 }); else setTimeout(pedir, 1500);
}

let primeraCarga = true;
let turnoRender = 0;
/* Renderizado previo (herramientas/prerenderizar.mjs) */
const hayPrevio = () => $('#contenido').hasAttribute('data-previo') && !document.documentElement.classList.contains('sin-previo');

/* render({ suave: true }): actualiza la página con los datos nuevos de la base sin mover al cliente */
async function render(op) {
  const suave = !!(op && op.suave === true);
  const turno = ++turnoRender;
  window.athletixPintado = true;
  if (!suave) {
    cerrarDialogo();
    cerrarMenuCuenta();
    $('.boton-menu').setAttribute('aria-expanded', 'false');
    $('#menu-principal').classList.remove('abierta');
  }

  const { partes, params } = leerRuta();
  const controlador = window[CONTROLADORES[partes[0] || '']] || controladorNoEncontrada;
  let main = $('#contenido');
  let resultado;
  try {
    const salida = controlador(partes, params);
    if (salida && typeof salida.then === 'function') {
      // Con contenido previo visible no se muestra "Cargando": se deja lo que ya se ve hasta tener la vista
      if (!hayPrevio()) { main.innerHTML = cargandoHtml(); main.removeAttribute('data-previo'); }
      main.setAttribute('aria-busy', 'true');
      resultado = await salida;
      main.removeAttribute('aria-busy');
    } else {
      resultado = salida;
    }
  } catch (error) {
    console.error(error);
    resultado = { titulo: 'Error', html: errorCargaHtml('Ocurrió un problema inesperado. Inténtalo de nuevo.') };
  }
  if (turno !== turnoRender) return;  // el usuario ya fue a otra página
  if (!resultado) return;  // la vista redirigió
  const alturaAntes = window.scrollY;
  const escribiendo = suave && document.activeElement === $('#buscar-texto');
  const elegidos = suave ? $$('input[type="radio"]:checked', main).map((i) => [i.name, i.value]) : [];

  // Cada vista monta sus eventos sobre #contenido: se cambia por uno nuevo para que no se acumulen
  // (antes, cada clic en + o − del carrito volvía a montar el evento y la cantidad saltaba varias unidades)
  const nuevo = main.cloneNode(false);
  nuevo.innerHTML = resultado.html;
  main.replaceWith(nuevo);
  main = nuevo;
  main.removeAttribute('data-previo');
  document.title = `${resultado.titulo} | ATHLETIX`;

  const seccion = resultado.seccion ?? partes[0] ?? 'inicio';
  $$('[data-ruta]').forEach((a) => {
    if (a.dataset.ruta === (seccion || 'inicio')) a.setAttribute('aria-current', 'page');
    else a.removeAttribute('aria-current');
  });
  if (!escribiendo) $('#buscar-texto').value = partes[0] === 'productos' ? (params.get('q') || '') : '';

  try { if (resultado.montar) resultado.montar(main, params); } catch (error) { console.error(error); }
  // Lo que el cliente ya había elegido se vuelve a marcar (si sigue disponible) y se avisa a la vista con "change"
  elegidos.forEach(([nombre, valor]) => {
    const i = $$(`input[type="radio"][name="${nombre}"]`, main).find((x) => x.value === valor && !x.disabled);
    if (i && !i.checked) { i.checked = true; i.dispatchEvent(new Event('change', { bubbles: true })); }
  });
  window.scrollTo(0, suave ? alturaAntes : 0);
  if (partes[0] === 'productos') { recordarCatalogo(); if (!suave) restaurarCatalogo(); }
  recordarPagina();
  adelantarSiguientePaso(partes[0] || '');
  if (!primeraCarga && !suave) {
    const titulo = $('h1', main);
    if (titulo) { titulo.setAttribute('tabindex', '-1'); titulo.focus({ preventScroll: true }); }
  }
  primeraCarga = false;
}

/* ======================= Regreso desde los enlaces del correo ======================= */
function revisarEnlaceDeRegreso() {
  const h = window.HASH_INICIAL || '';
  if (!/access_token=|error_description=|error=/.test(h)) return null;
  const p = new URLSearchParams(h.replace(/^#/, ''));
  if (p.get('error_description') || p.get('error')) {
    const vencido = /expired|invalid/i.test(p.get('error_code') + ' ' + p.get('error_description'));
    return { error: vencido ? 'Ese enlace ya se usó o venció. Si ya pulsaste "Confirmar mi correo" antes, tu cuenta ya está confirmada: inicia sesión con tu correo y contraseña.' : 'No pudimos completar el ingreso. Inténtalo de nuevo.' };
  }
  return { tipo: p.get('type') || 'login' };
}

/* ======================= Inicio de la aplicación ======================= */
window.addEventListener('error', (e) => { console.error(e.error || e.message); });
window.addEventListener('unhandledrejection', (e) => { console.error(e.reason); e.preventDefault(); aviso('Ocurrió un problema de conexión. Inténtalo de nuevo.', 'error'); });
window.addEventListener('offline', () => aviso('Perdiste la conexión a internet.', 'error'));
window.addEventListener('online', () => { aviso('Volviste a tener conexión.'); if (!estado.catalogoConectado) cargarCatalogo(); });
// Alto real del encabezado fijo
function medirEncabezado() {
  const e = $('.encabezado');
  if (e) document.documentElement.style.setProperty('--alto-encabezado', e.offsetHeight + 'px');
}
window.addEventListener('resize', medirEncabezado);
document.addEventListener('DOMContentLoaded', medirEncabezado);
medirEncabezado();

window.addEventListener('storage', (e) => {
  if (e.key === claveCuenta(CLAVE_CARRITO)) { estado.carrito = leerCarrito(e.key); actualizarContador(); }
  if (estado.sesion && e.key === claveCuenta(CLAVE_FAVORITOS)) { estado.favoritos = leerFavoritos(e.key); actualizarContador(); }
});
// Botón de favorito (corazón) en tarjetas y en el detalle del producto
document.addEventListener('click', (e) => {
  const b = e.target.closest('[data-favorito]');
  if (!b) return;
  if (!estado.cliente) { pedirCuentaParaFavorito(b.dataset.favorito); return; }  // los favoritos se guardan en la cuenta
  const p = producto(b.dataset.favorito);
  const si = alternarFavorito(b.dataset.favorito);
  $$(`[data-favorito="${b.dataset.favorito}"]`).forEach((x) => x.setAttribute('aria-pressed', si));
  actualizarContador();
  const texto = `${p ? p.nombre : 'El producto'} ${si ? 'se guardó en' : 'se quitó de'} tus favoritos.`;
  anunciar(texto);
  if (leerRuta().partes[0] === 'favoritos') render(); else aviso(texto);
});

async function iniciar() {
  iniciarEncabezado();
  actualizarContador();
  renderCuenta();
  mostrarAvisoSesionPendiente();
  const regreso = revisarEnlaceDeRegreso();

  if (!Api.disponible()) {
    if (regreso) history.replaceState(null, '', location.pathname + location.search);
    estado.errorCatalogo = 'No se pudo cargar la conexión con la tienda.';
    pintarBannerConexion();
    render();
    return;
  }
  /* Qué pide cada página a la base (antes */
  const ruta = leerRuta().partes[0] || '';
  const usaCatalogo = !RUTAS_SIN_CATALOGO.has(ruta);
  const guardado = catalogoGuardado();
  if (guardado && guardado.edad < CATALOGO_FRESCO_MS) estado.catalogoConectado = true;
  const pedirCatalogo = usaCatalogo && (!guardado || guardado.edad >= CATALOGO_FRESCO_MS || RUTAS_CATALOGO_AL_DIA.has(ruta));
  const catalogo = pedirCatalogo ? cargarCatalogo() : Promise.resolve(false);
  let catalogoRespondio = false;
  catalogo.then(() => { catalogoRespondio = true; });
  let googleGuardado = null;
  try { googleGuardado = localStorage.getItem(CLAVE_GOOGLE); } catch (e) {}
  if (googleGuardado !== null) estado.googleActivo = googleGuardado === '1';
  // Primera visita con contenido previo
  const previo = hayPrevio();
  if (googleGuardado === null && previo) estado.googleActivo = $('#contenido').dataset.google === '1';
  const googleAntes = estado.googleActivo;
  const preguntaGoogle = ruta === 'ingresar' || ruta === 'registro';
  const google = preguntaGoogle || googleGuardado === null
    ? Api.auth.googleActivo().then((g) => { estado.googleActivo = g; try { localStorage.setItem(CLAVE_GOOGLE, g ? '1' : '0'); } catch (e) {} })
    : Promise.resolve();
  // Supabase lee primero los datos del enlace del correo
  await alIniciarSesion(await Api.auth.sesion());
  if (regreso) history.replaceState(null, '', location.pathname + location.search);

  let esRecuperacion = false;
  Api.auth.alCambiar(async (evento, sesion) => {
    if (evento === 'PASSWORD_RECOVERY') { esRecuperacion = true; estado.sesion = sesion; ir('nueva-clave.html'); return; }
    if (evento === 'SIGNED_OUT') { estado.sesion = null; estado.cliente = null; estado.esAdmin = false; estado.rol = null; cargarDatosDeCuenta(); actualizarContador(); renderCuenta(); return; }
    if (evento === 'TOKEN_REFRESHED' || evento === 'USER_UPDATED') { estado.sesion = sesion; return; }
    if (evento === 'SIGNED_IN' && sesion && (!estado.sesion || estado.sesion.user.id !== sesion.user.id)) {
      await alIniciarSesion(sesion);
      render();
    }
  });

  if (regreso && regreso.error) {
    aviso(regreso.error, 'error');
    ir('login.html'); return;
  } else if (regreso && regreso.tipo === 'recovery') {
    ir('nueva-clave.html'); return;
  } else if (regreso && estado.sesion && !esRecuperacion) {
    guardarTemporal('correo-pendiente', null);
    const volver = leerVolverPendiente();
    const conGoogle = (estado.sesion.user.app_metadata || {}).provider === 'google';
    if (estado.cliente) avisoSesion('entrada', `Iniciaste sesión, ${nombreCliente()}`, conGoogle ? 'Entraste con tu cuenta de Google.' : 'Tu correo quedó confirmado.');
    else avisoSesion('entrada', conGoogle ? 'Iniciaste sesión con Google' : 'Correo confirmado: iniciaste sesión', 'Antes de tu primera compra te pediremos tu cédula y celular.');
    if (!estado.cliente) { const d = destinoSinPerfil(volver); if (d !== 'index.html') { ir(d); return; } }
    guardarVolverPendiente(null);
    const destino = destinoTrasIngreso(volver);
    if (destino !== 'index.html') { ir(destino); return; }
  }
  /* La página se muestra de inmediato con el catálogo guardado (o el de respaldo de datos.js) y se actualiza sola si la base responde con algo distinto */
  // Con contenido previo visible (sin sesión y carrito vacío) no hace falta esperar
  const esperaCatalogo = !previo && pedirCatalogo && RUTAS_CATALOGO_AL_DIA.has(ruta) && (ruta === 'carrito' || estado.sesion);
  const esperaGoogle = !previo && preguntaGoogle && googleGuardado === null;
  if (esperaCatalogo || esperaGoogle) {
    $('#contenido').innerHTML = cargandoHtml();
    $('#contenido').removeAttribute('data-previo');
    await Promise.race([Promise.all([esperaCatalogo ? catalogo : null, esperaGoogle ? google : null]), new Promise((ok) => setTimeout(ok, 5000))]);
  }
  // Si la base ya respondió antes de dibujar (carrito y compra la esperan), ese dibujo ya está al día
  const alDia = catalogoRespondio;
  render();
  mostrarAvisoPendiente();
  const cambio = await catalogo;
  const ahora = leerRuta().partes[0] || '';
  if (cambio && !alDia && ['', 'productos', 'producto', 'carrito', 'favoritos'].includes(ahora) && !$('#dialogo').open) render({ suave: true });
  if (preguntaGoogle && !esperaGoogle) { await google; if (estado.googleActivo !== googleAntes && !$('#dialogo').open) render(); }
}

// Enlaces antiguos con # (por ejemplo index.html#/carrito) se llevan a su página nueva
if ('serviceWorker' in navigator && location.protocol === 'https:') {
  const registrarSw = () => navigator.serviceWorker.register('sw.js').catch(() => { /* sin Service Worker la tienda funciona igual */ });
  // En las páginas con contenido previo los scripts llegan después del pintado
  if (document.readyState === 'complete') registrarSw(); else window.addEventListener('load', registrarSw);
}
// Los scripts se cargan con defer
function redirigirEnlaceAntiguo() {
  const m = location.hash.match(/^#\/([^?]*)(\?.*)?$/);
  if (!m) { iniciar(); return; }
  const [ruta, sub] = m[1].split('/');
  const consulta = (m[2] || '').replace(/^\?/, '');
  let destino = ARCHIVOS[ruta] || 'index.html';
  if (ruta === 'producto' && sub) destino = 'producto.html?id=' + encodeURIComponent(sub);
  else if (ruta === 'perfil' && sub) destino = ARCHIVO_PERFIL[sub] || 'perfil.html';
  if (consulta) destino += (destino.includes('?') ? '&' : '?') + consulta;
  location.replace(destino);
}
/* El arranque espera a que se hayan ejecutado TODOS los scripts de la página (también sus vistas) */
if (window.athletixScriptsListos) window.athletixScriptsListos.then(redirigirEnlaceAntiguo);
else if (document.readyState !== 'complete') document.addEventListener('DOMContentLoaded', redirigirEnlaceAntiguo);
else redirigirEnlaceAntiguo();
