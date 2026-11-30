/* ATHLETIX · Construcción del frontend
   Arma la carpeta frontend/dist, que es lo que se publica:
   1. Copia frontend/publico (imágenes, fuentes, librerías y el service worker).
   2. Junta y minifica el código de frontend/src por grupos de páginas (js/min/*.min.js) y el CSS.
   3. Compila con Vite los componentes de React de las reseñas (js/min/resenas.min.js, ver frontend/vite.config.js).
   4. Genera una página HTML por pantalla a partir de frontend/plantilla.html.
   Uso:  npm run build (con prerender)  ·  npm run dev (sin prerender y vuelve a construir al guardar) */
import { createRequire } from 'node:module';
import { readFileSync, writeFileSync, mkdirSync, rmSync, cpSync, existsSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { createHash } from 'node:crypto';
import { gzipSync } from 'node:zlib';

const RAIZ = join(dirname(fileURLToPath(import.meta.url)), '..');
export const FRONTEND = join(RAIZ, 'frontend');
export const DIST = join(FRONTEND, 'dist');
const SRC = join(FRONTEND, 'src');
const requerir = createRequire(join(FRONTEND, 'package.json'));
const esbuild = requerir('esbuild');

// Variables del archivo frontend/.env (si existe). Solo valores públicos: todo esto termina en el navegador.
// Las variables también pueden venir del entorno (así las pasa la publicación en GitHub Actions).
function leerEnv() {
  const ruta = join(FRONTEND, '.env');
  const env = Object.fromEntries(['API_RESENAS', 'SUPABASE_URL', 'SUPABASE_CLAVE_PUBLICA'].filter((k) => process.env[k]).map((k) => [k, process.env[k]]));
  if (!existsSync(ruta)) return env;
  for (const linea of readFileSync(ruta, 'utf8').split(/\r?\n/)) {
    const m = linea.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m) env[m[1]] = m[2].replace(/^["']|["']$/g, '');
  }
  return env;
}

// Grupos de código: cada página carga la base y solo los grupos que usa
export const GRUPOS = {
  base: ['configuracion.js', 'utilidades/validaciones.js', 'datos.js', 'servicios/supabase.js', 'servicios/resenas.js', 'nucleo.js', 'vistas/info.js', 'principal.js'],
  tienda: ['vistas/tienda.js'],
  cuenta: ['vistas/cuenta.js'],
  compra: ['vistas/compra.js', 'utilidades/factura.js'],
  admin: ['vistas/admin.js']
};
const TIENDA = ['tienda'], CUENTA = ['tienda', 'cuenta'], COMPRA = ['tienda', 'cuenta', 'compra'], ADMIN = ['tienda', 'cuenta', 'compra', 'admin'], INFO = [];
// Páginas que muestran o escriben reseñas: cargan también los componentes de React
const CON_RESENAS = ['producto.html', 'pedidos.html'];

const PAGINAS = [
  // archivo, pantalla, grupos, título, descripción
  ['index.html', '', TIENDA, 'ATHLETIX | Tienda deportiva en línea', 'Tienda deportiva en línea de calzado, tecnología e implementos deportivos y equipo de entrenamiento. Compra en línea y retira en tienda.'],
  ['productos.html', 'productos', TIENDA, 'Productos | ATHLETIX', 'Catálogo de ATHLETIX: calzado, tecnología e implementos deportivos y equipo de entrenamiento.'],
  ['producto.html', 'producto', TIENDA, 'Producto | ATHLETIX', 'Detalle del producto: fotos, tallas, ficha técnica y opiniones de compradores.'],
  ['carrito.html', 'carrito', TIENDA, 'Carrito | ATHLETIX', 'Revisa los productos de tu carrito antes de comprar.'],
  ['favoritos.html', 'favoritos', TIENDA, 'Mis favoritos | ATHLETIX', 'Productos que guardaste como favoritos.'],
  ['login.html', 'ingresar', CUENTA, 'Iniciar sesión | ATHLETIX', 'Ingresa a tu cuenta de ATHLETIX.'],
  ['registro.html', 'registro', CUENTA, 'Crear cuenta | ATHLETIX', 'Crea tu cuenta de ATHLETIX con tu cédula y tu correo.'],
  ['confirmar-correo.html', 'verifica-correo', CUENTA, 'Confirma tu correo | ATHLETIX', 'Confirma tu correo para activar tu cuenta.'],
  ['completar-perfil.html', 'completar-perfil', CUENTA, 'Completa tu perfil | ATHLETIX', 'Completa tus datos para poder comprar.'],
  ['recuperar.html', 'recuperar', CUENTA, 'Recuperar contraseña | ATHLETIX', 'Recibe un enlace para crear una nueva contraseña.'],
  ['nueva-clave.html', 'nueva-clave', CUENTA, 'Nueva contraseña | ATHLETIX', 'Crea una nueva contraseña para tu cuenta.'],
  ['pedidos.html', 'pedidos', CUENTA, 'Mis pedidos | ATHLETIX', 'Revisa el estado de tus pedidos.'],
  ['perfil.html', 'perfil', CUENTA, 'Mi perfil | ATHLETIX', 'Revisa y edita los datos de tu cuenta.'],
  ['metodos-pago.html', 'perfil/pagos', CUENTA, 'Métodos de pago | ATHLETIX', 'Administra tus tarjetas guardadas.'],
  ['cambiar-clave.html', 'perfil/seguridad', CUENTA, 'Cambiar contraseña | ATHLETIX', 'Cambia la contraseña de tu cuenta.'],
  ['retiro.html', 'retiro', COMPRA, 'Retiro en tienda | ATHLETIX', 'Elige la tienda donde retiras tu pedido: listo de 1 a 3 horas.'],
  ['pago.html', 'pago', COMPRA, 'Pago | ATHLETIX', 'Paga tu pedido con cualquier tarjeta o en efectivo al retirar.'],
  ['confirmacion.html', 'confirmacion', COMPRA, 'Compra realizada | ATHLETIX', 'Tu compra se realizó con éxito.'],
  ['orden.html', 'orden', COMPRA, 'Orden de pedido | ATHLETIX', 'Orden de pedido con el código de retiro y los productos.'],
  ['admin.html', 'admin', ADMIN, 'Panel de pedidos | ATHLETIX', 'Panel del administrador para gestionar los pedidos.'],
  ['admin-productos.html', 'admin-productos', ADMIN, 'Productos (administrador) | ATHLETIX', 'Crear, editar, desactivar y borrar productos.'],
  ['admin-producto.html', 'admin-producto', ADMIN, 'Editar producto | ATHLETIX', 'Formulario del producto: datos, fotos y stock por talla.'],
  ['admin-stock.html', 'admin-stock', ADMIN, 'Stock (administrador) | ATHLETIX', 'Existencias de cada producto, última reducción y movimientos de stock.'],
  ['admin-pagos.html', 'admin-pagos', ADMIN, 'Pagos (administrador) | ATHLETIX', 'Registro de todos los pagos guardados en la base de datos.'],
  ['ayuda.html', 'ayuda', INFO, 'Centro de ayuda | ATHLETIX', 'Preguntas frecuentes sobre compras, pagos, retiro y reseñas.'],
  ['quienes-somos.html', 'quienes-somos', INFO, 'Quiénes somos | ATHLETIX', 'Conoce ATHLETIX: nuestra historia, misión, visión, valores y las tiendas donde retiras tus pedidos.'],
  ['404.html', '404', INFO, 'Página no encontrada | ATHLETIX', 'La página que buscas no existe.']
];

// Foto principal (LCP) pedida desde el <head>: mismos anchos y espacio que usa foto() en nucleo.js
const ANCHOS = [400, 600, 800, 1000, 1200, 1600];
const srcset = (base, formato) => ANCHOS.map((a) => `img/productos/w/${base}-${a}.${formato} ${a}w`).join(', ');
const TAMANO_HERO = '(max-width: 37.5rem) calc(100vw - 2rem), (max-width: 64rem) 40vw, 448px';
const TAMANO_PRINCIPAL = '(max-width: 40rem) 92vw, (max-width: 80rem) 45vw, 574px';
const PRECARGA = {
  'index.html': `  <link rel="preload" as="image" type="image/avif" imagesrcset="${srcset('vx-1', 'avif')}" imagesizes="${TAMANO_HERO}" fetchpriority="high">\n`,
  'producto.html': '  <script>(function(){var id=new URLSearchParams(location.search).get("id");if(!/^[a-z0-9]{1,12}$/.test(id||""))return;' +
    'var l=document.createElement("link");l.rel="preload";l.as="image";l.type="image/avif";l.fetchPriority="high";' +
    `l.imageSizes="${TAMANO_PRINCIPAL}";l.imageSrcset=[${ANCHOS.join(',')}].map(function(a){return "img/productos/w/"+id+"-1-"+a+".avif "+a+"w"}).join(", ");` +
    'document.head.appendChild(l)})();</script>\n'
};

const kb = (n) => (n / 1024).toFixed(1) + ' KB';
const huella = (contenido, largo = 8) => createHash('sha1').update(contenido).digest('hex').slice(0, largo);
const enDist = (ruta) => join(DIST, ruta);

export async function construir({ silencioso = false } = {}) {
  const log = silencioso ? () => {} : console.log;
  const env = leerEnv();

  // 1. Carpeta limpia con los archivos públicos
  // Se vacía el contenido (no la carpeta) para que el servidor de Vite en modo dev siga vigilándola
  mkdirSync(DIST, { recursive: true });
  for (const nombre of readdirSync(DIST)) rmSync(join(DIST, nombre), { recursive: true, force: true });
  cpSync(join(FRONTEND, 'publico'), DIST, { recursive: true });
  mkdirSync(enDist('js/min'), { recursive: true });
  mkdirSync(enDist('css'), { recursive: true });

  // 2. Código de la tienda por grupos. Sin "format": esbuild no renombra las funciones de primer nivel,
  //    que se comparten entre archivos. Las variables del .env reemplazan a process.env.* en configuracion.js.
  const define = {
    'process.env.API_RESENAS': JSON.stringify(env.API_RESENAS || ''),
    'process.env.SUPABASE_URL': JSON.stringify(env.SUPABASE_URL || ''),
    'process.env.SUPABASE_CLAVE_PUBLICA': JSON.stringify(env.SUPABASE_CLAVE_PUBLICA || '')
  };
  for (const [nombre, archivos] of Object.entries(GRUPOS)) {
    const fuente = archivos.map((a) => readFileSync(join(SRC, a), 'utf8')).join('\n;\n');
    const { code } = await esbuild.transform(fuente, { loader: 'js', minify: true, target: 'es2019', legalComments: 'none', define });
    writeFileSync(enDist(`js/min/${nombre}.min.js`), code);
    log(`js/min/${nombre}.min.js  ${kb(fuente.length)} -> ${kb(code.length)} (gzip ${kb(gzipSync(code).length)})`);
  }
  const css = readFileSync(join(SRC, 'estilos/estilos.css'), 'utf8');
  const { code: cssMin } = await esbuild.transform(css, { loader: 'css', minify: true, target: ['chrome90', 'safari14', 'firefox90'] });
  writeFileSync(enDist('css/estilos.min.css'), cssMin);
  log(`css/estilos.min.css  ${kb(css.length)} -> ${kb(cssMin.length)}`);

  // 3. Componentes de React (reseñas), compilados con Vite y su plugin de React
  const vite = await import(pathToFileURL(requerir.resolve('vite')).href);
  await vite.build({ root: FRONTEND, configFile: join(FRONTEND, 'vite.config.js') });
  log(`js/min/resenas.min.js  ${kb(gzipSync(readFileSync(enDist('js/min/resenas.min.js'))).length)} gzip (React)`);

  // 4. Páginas
  let plantilla = readFileSync(join(FRONTEND, 'plantilla.html'), 'utf8');
  const supabaseUrl = env.SUPABASE_URL || 'https://baisrbbblgwaghqnhsow.supabase.co';
  plantilla = plantilla.replace('{{SUPABASE_URL}}', supabaseUrl);
  const version = (ruta) => huella(readFileSync(enDist(ruta)));
  const grupos = ['tienda', 'cuenta', 'compra', 'admin'];
  const propios = [...new Set([...plantilla.matchAll(/(?:src|href)="((?:js|css|fuentes)\/[^"?]+)"/g)].map((m) => m[1]))]
    .filter((a) => a !== 'js/version.js').concat(grupos.map((g) => `js/min/${g}.min.js`), 'js/min/resenas.min.js').sort();
  const VERSION = huella(Buffer.concat(propios.map((a) => readFileSync(enDist(a)))), 10);
  const versionGrupos = Object.fromEntries(grupos.map((g) => [g, `js/min/${g}.min.js?v=${version(`js/min/${g}.min.js`)}`]));
  writeFileSync(enDist('js/version.js'),
    '/* ATHLETIX · Versión publicada (la escribe scripts/construir.mjs) */\n' +
    `window.VERSION_SITIO = '${VERSION}';\n` +
    `window.GRUPOS_SITIO = ${JSON.stringify(versionGrupos)};\n` +
    '(function () {\n' +
    "  var meta = document.querySelector('meta[name=\"version-sitio\"]');\n" +
    '  var pagina = meta && meta.content;\n' +
    '  if (!pagina || pagina === window.VERSION_SITIO) return;\n' +
    "  var marca = 'recarga-' + window.VERSION_SITIO;\n" +
    "  try { if (sessionStorage.getItem(marca)) return; sessionStorage.setItem(marca, '1'); } catch (e) { return; }\n" +
    "  var u = new URL(location.href); u.searchParams.set('v', window.VERSION_SITIO); location.replace(u.toString());\n" +
    '})();\n');
  plantilla = plantilla.replace('{{VERSION}}', VERSION)
    .replace(/((?:src|href)=")((?:js|css)\/[^"?]+)"/g, (_, a, ruta) => `${a}${ruta}?v=${version(ruta)}"`);
  for (const [archivo, pantalla, gruposPagina, titulo, descripcion] of PAGINAS) {
    const extra = [...gruposPagina.map((g) => `js/min/${g}.min.js`), ...(CON_RESENAS.includes(archivo) ? ['js/min/resenas.min.js'] : [])];
    const scripts = extra.map((r) => `  <script src="${r}?v=${version(r)}" defer></script>\n`).join('');
    writeFileSync(enDist(archivo), plantilla.replace('{{TITULO}}', titulo).replace('{{DESCRIPCION}}', descripcion)
      .replace('{{PAGINA}}', pantalla).replace('{{PRECARGA}}', PRECARGA[archivo] || '').replace('{{SCRIPTS}}', scripts));
  }
  log(`${PAGINAS.length} páginas generadas · versión ${VERSION}`);
  return VERSION;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) await construir();
