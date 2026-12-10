/* ATHLETIX · Modelo del estado en el navegador: sesión, carrito, favoritos y datos guardados en localStorage */
'use strict';

// En el navegador (localStorage) se guardan el carrito y la última tienda de retiro
const CLAVE_CARRITO = 'athletix-carrito-v2';
const CLAVE_FAVORITOS = 'athletix-favoritos';
const CLAVE_ENTREGA = 'athletix-ultima-entrega';
// Qué puede abrir cada rol del panel (la base revisa lo mismo en cada función)
const PERMISOS = {
  pedidos: ['ADMINISTRADOR', 'ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO', 'FINANCIERO'],
  atender: ['ADMINISTRADOR', 'ENCARGADO_SUCURSAL'],
  productos: ['ADMINISTRADOR', 'GESTOR_INVENTARIO'],
  stock: ['ADMINISTRADOR', 'ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO', 'FINANCIERO'],
  pagos: ['ADMINISTRADOR', 'FINANCIERO'],
  reportes: ['ADMINISTRADOR', 'ENCARGADO_SUCURSAL', 'GESTOR_INVENTARIO', 'FINANCIERO'],
  equipo: ['ADMINISTRADOR'],
  clientes: ['ADMINISTRADOR']
};
const NOMBRE_ROL = { ADMINISTRADOR: 'Administrador', ENCARGADO_SUCURSAL: 'Encargado de tienda', GESTOR_INVENTARIO: 'Gestor de inventario', FINANCIERO: 'Financiero' };
const puede = (accion) => !!(estado.rol && (PERMISOS[accion] || []).includes(estado.rol.rol));
// Enlaces del panel que ve cada rol: [permiso, archivo, icono, texto]
const ENLACES_PANEL = [['pedidos', 'admin.html', 'paquete', 'Pedidos'], ['productos', 'admin-productos.html', 'tienda', 'Productos'], ['stock', 'admin-stock.html', 'grafico', 'Stock'],
  ['pagos', 'admin-pagos.html', 'tarjeta', 'Pagos'], ['reportes', 'admin-reportes.html', 'documento', 'Reportes'], ['clientes', 'admin-clientes.html', 'usuario', 'Clientes'], ['equipo', 'admin-equipo.html', 'usuario', 'Equipo']];
const estado = {
  carrito: leerCarrito(CLAVE_CARRITO),
  favoritos: [],  // los de la cuenta
  sesion: null,  // sesión de Supabase (usuario autenticado)
  cliente: null,  // fila de la tabla clientes
  esAdmin: false,  // true si la cuenta es del personal (cualquier rol del panel)
  rol: null,  // { rol, descripcion, tienda, tienda_nombre } de la tabla EMPLEADO, o null si es cliente
  googleActivo: false,
  tiendas: [],
  catalogoConectado: false,
  errorCatalogo: '',
  invitado: { carrito: [], favoritos: [] },
  cuentaCargada: false
};

/* ---------- localStorage ---------- */
function leerLocal(clave) {
  try { return JSON.parse(localStorage.getItem(clave)); } catch (e) { return null; }  // almacenamiento no disponible o dañado
}
function guardarLocal(clave, valor) {
  try { if (valor === null) localStorage.removeItem(clave); else localStorage.setItem(clave, JSON.stringify(valor)); } catch (e) {}
}
/* ---------- Vistos recientemente (se guardan en este navegador) ---------- */
const CLAVE_VISTOS = 'athletix-vistos';
function registrarVisto(id) {
  const lista = (leerLocal(CLAVE_VISTOS) || []).filter((x) => typeof x === 'string' && x !== id);
  lista.unshift(id);
  guardarLocal(CLAVE_VISTOS, lista.slice(0, 8));
}
// Los últimos productos que abrió el cliente, sin el que está viendo ahora
function productosVistos(excepto = null) {
  const lista = leerLocal(CLAVE_VISTOS);
  if (!Array.isArray(lista)) return [];
  return lista.filter((id) => id !== excepto).map((id) => producto(id)).filter((p) => p && p.activo !== false).slice(0, 4);
}
// Clave propia de la cuenta que inició sesión (o la de invitado si no hay sesión)
const claveCuenta = (base) => (estado.sesion ? `${base}-${estado.sesion.user.id}` : base);

function leerCarrito(clave) {
  const c = leerLocal(clave);
  if (!Array.isArray(c)) return [];
  return c.filter((i) => i && typeof i.id === 'string' && Number.isInteger(i.cantidad) && i.cantidad >= 1 && i.cantidad <= 9999)
    .map((i) => ({ id: i.id, talla: i.talla ? String(i.talla) : null, cantidad: i.cantidad }));
}
function guardarCarrito() { guardarLocal(claveCuenta(CLAVE_CARRITO), estado.carrito); sincronizarCuenta('carrito'); }

function leerFavoritos(clave) {
  const f = leerLocal(clave);
  return Array.isArray(f) ? [...new Set(f.filter((id) => typeof id === 'string' && id.length <= 10))] : [];
}
function guardarFavoritos() {
  if (!estado.sesion) return;  // sin cuenta no hay favoritos
  guardarLocal(claveCuenta(CLAVE_FAVORITOS), estado.favoritos); sincronizarCuenta('favoritos');
}
/* Favoritos sin sesión */
const CLAVE_FAVORITO_PENDIENTE = 'athletix-favorito-pendiente';
function favoritoPendiente() {
  const x = leerLocal(CLAVE_FAVORITO_PENDIENTE);
  return x && typeof x.id === 'string' && x.id.length <= 10 && Date.now() - x.t < 2 * 3600 * 1000 ? x.id : '';
}
function pedirCuentaParaFavorito(id) {
  guardarLocal(CLAVE_FAVORITO_PENDIENTE, { id, t: Date.now() });
  exigirCuenta();
}
// Lleva a iniciar sesión (o a completar el perfil) y vuelve a la página indicada
function exigirCuenta(volver = paginaActual()) {
  if (!estado.sesion) { ir(conVolver('login.html', volver)); return false; }
  if (!estado.cliente) { ir(conVolver('completar-perfil.html', volver)); return false; }
  return true;
}

/* Con sesión, el carrito y los favoritos también se guardan en la base (tablas CARRITO y FAVORITO) */
const esperasCuenta = {};
const CLAVE_CARRITO_COMPRADO = 'athletix-carrito-comprado';
function sincronizarCuenta(que) {
  if (!estado.cliente || !estado.cuentaCargada || typeof Api === 'undefined') return;
  clearTimeout(esperasCuenta[que]);
  esperasCuenta[que] = setTimeout(() => {
    const cedula = estado.cliente.cedula;
    if (que === 'carrito') Api.cuenta.guardarCarrito(cedula, estado.carrito.slice());
    else Api.cuenta.guardarFavoritos(cedula, estado.favoritos.slice());
  }, 400);
}
/* Al iniciar sesión */
async function cargarCuentaDesdeBase() {
  estado.cuentaCargada = false;
  if (!estado.cliente) return;
  const [rc, rf] = await Promise.all([Api.cuenta.carrito(), Api.cuenta.favoritos()]);
  if (rc.error || rf.error) return;  // sin las tablas o sin conexión
  // Lo que quedó en el carrito de la base después de una compra ya fue comprado
  if (leerLocal(claveCuenta(CLAVE_CARRITO_COMPRADO))) {
    rc.datos = [];
    const clave = claveCuenta(CLAVE_CARRITO_COMPRADO);
    Api.cuenta.vaciarCarrito(estado.cliente.cedula).then((r) => { if (!r.error) guardarLocal(clave, null); });
  }
  // Si la cuenta todavía no tiene nada en la base, se sube lo que ya había en este navegador
  const primeraVez = !rc.datos.length && !rf.datos.length && (estado.carrito.length || estado.favoritos.length);
  if (primeraVez) estado.invitado = { carrito: estado.carrito.slice(), favoritos: estado.favoritos.slice() };
  const carrito = rc.datos;
  (estado.invitado.carrito || []).forEach((l) => {
    const igual = carrito.find((x) => x.id === l.id && x.talla === l.talla);
    if (igual) igual.cantidad = Math.min(9999, igual.cantidad + l.cantidad); else carrito.push(l);
  });
  const favoritos = rf.datos;
  (estado.invitado.favoritos || []).forEach((id) => { if (!favoritos.includes(id)) favoritos.push(id); });
  const hayInvitado = (estado.invitado.carrito || []).length || (estado.invitado.favoritos || []).length;
  estado.invitado = { carrito: [], favoritos: [] };
  estado.carrito = carrito; estado.favoritos = favoritos;
  // El producto que quiso guardar antes de iniciar sesión
  const pendiente = favoritoPendiente();
  guardarLocal(CLAVE_FAVORITO_PENDIENTE, null);
  const nuevoFavorito = pendiente && !favoritos.includes(pendiente);
  if (nuevoFavorito) favoritos.push(pendiente);
  estado.cuentaCargada = true;
  guardarLocal(claveCuenta(CLAVE_CARRITO), carrito); guardarLocal(claveCuenta(CLAVE_FAVORITOS), favoritos);
  if (hayInvitado) sincronizarCuenta('carrito');
  if (hayInvitado || nuevoFavorito) sincronizarCuenta('favoritos');
  if (nuevoFavorito) setTimeout(() => { const p = producto(pendiente); aviso(`${p ? p.nombre : 'El producto'} se guardó en tus favoritos.`); }, 800);
}
const esFavorito = (id) => estado.favoritos.includes(id);
function alternarFavorito(id) {
  estado.favoritos = esFavorito(id) ? estado.favoritos.filter((x) => x !== id) : [...estado.favoritos, id];
  guardarFavoritos();
  return esFavorito(id);
}

/* Al iniciar o cerrar sesión se cambia al carrito y a los favoritos de esa cuenta */
function cargarDatosDeCuenta() {
  const carrito = leerCarrito(claveCuenta(CLAVE_CARRITO));
  // Sin sesión no hay favoritos
  const favoritos = estado.sesion ? leerFavoritos(claveCuenta(CLAVE_FAVORITOS)) : [];
  if (estado.sesion) {
    // Lo agregado sin sesión se recuerda para sumarlo también a lo que la cuenta tiene en la base
    estado.invitado = { carrito: leerCarrito(CLAVE_CARRITO), favoritos: leerFavoritos(CLAVE_FAVORITOS) };
    leerCarrito(CLAVE_CARRITO).forEach((l) => {
      const igual = carrito.find((x) => x.id === l.id && x.talla === l.talla);
      if (igual) igual.cantidad = Math.min(9999, igual.cantidad + l.cantidad); else carrito.push(l);
    });
    leerFavoritos(CLAVE_FAVORITOS).forEach((id) => { if (!favoritos.includes(id)) favoritos.push(id); });
    guardarLocal(CLAVE_CARRITO, null);
    guardarLocal(CLAVE_FAVORITOS, null);
  }
  estado.carrito = carrito;
  estado.favoritos = favoritos;
  estado.cuentaCargada = false;
  guardarLocal(claveCuenta(CLAVE_CARRITO), carrito);
  if (estado.sesion) guardarLocal(claveCuenta(CLAVE_FAVORITOS), favoritos);
}
function guardarTemporal(clave, valor) {
  try { if (valor === null) sessionStorage.removeItem(clave); else sessionStorage.setItem(clave, JSON.stringify(valor)); } catch (e) {}
}
function leerTemporal(clave) {
  try { return JSON.parse(sessionStorage.getItem(clave)); } catch (e) { return null; }
}
