/* ATHLETIX · Construcción del frontend: arma la carpeta frontend/dist, que es la que se publica */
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
export const PUBLICO = join(FRONTEND, 'publico');
const requerir = createRequire(join(FRONTEND, 'package.json'));
const esbuild = requerir('esbuild');

// Dirección del backend de reseñas: frontend/.env o variable de entorno (GitHub Actions)
function leerEnv() {
  const ruta = join(FRONTEND, '.env');
  const env = Object.fromEntries(['API_RESENAS'].filter((k) => process.env[k]).map((k) => [k, process.env[k]]));
  if (!existsSync(ruta)) return env;
  for (const linea of readFileSync(ruta, 'utf8').split(/\r?\n/)) {
    const m = linea.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*)\s*$/);
    if (m) env[m[1]] = m[2].replace(/^["']|["']$/g, '');
  }
  return env;
}

// Grupos de código
// Código de la tienda en MVC: modelos (datos), vistas (HTML de cada pantalla) y controladores (lógica y eventos).
// Cada grupo se carga solo en las páginas que lo necesitan; el orden importa (primero lo que los demás usan).
const vistas = (...p) => p.map((n) => `vistas/${n}.vista.js`);
export const GRUPOS = {
  base: ['configuracion.js', 'utilidades/validaciones.js', 'datos.js',
    'modelos/conexion.modelo.js', 'modelos/cliente.modelo.js', 'modelos/producto.modelo.js', 'modelos/carrito.modelo.js',
    'modelos/pedido.modelo.js', 'modelos/admin.modelo.js', 'modelos/resena.modelo.js', 'modelos/correo.modelo.js', 'modelos/api.modelo.js',
    'modelos/estado.modelo.js', 'nucleo.js', 'modelos/busqueda.modelo.js', 'vistas/parciales/comun.parcial.js',
    ...vistas('ayuda', 'quienes-somos', '404'), 'controladores/info.controlador.js', 'principal.js'],
  tienda: ['vistas/parciales/tienda.parcial.js',
    ...vistas('inicio', 'productos', 'producto', 'carrito', 'favoritos'),
    'controladores/producto.controlador.js', 'controladores/carrito.controlador.js'],
  cuenta: ['vistas/parciales/cuenta.parcial.js',
    ...vistas('ingresar', 'registro', 'confirmar-correo', 'completar-perfil', 'recuperar', 'nueva-clave', 'perfil', 'cambiar-clave', 'metodos-pago', 'pedidos'),
    'controladores/cuenta.controlador.js'],
  compra: ['vistas/parciales/compra.parcial.js', ...vistas('retiro', 'pago', 'confirmacion', 'orden'), 'controladores/compra.controlador.js', 'utilidades/factura.js'],
  admin: ['vistas/parciales/admin.parcial.js', ...vistas('admin', 'admin-productos', 'admin-producto', 'admin-pagos', 'admin-stock'), 'controladores/admin.controlador.js']
};
// Páginas: un archivo por página en frontend/paginas con su título, descripción, pantalla y scripts
const PAGINAS_DIR = join(FRONTEND, 'paginas');
const meta = (html, nombre) => ((html.match(new RegExp(`<meta name="${nombre}" content="([^"]*)"`)) || [])[1] || '').replace(/&quot;/g, '"').replace(/&amp;/g, '&');
const leerPaginas = () => readdirSync(PAGINAS_DIR).filter((a) => a.endsWith('.html')).sort().map((archivo) => {
  const html = readFileSync(join(PAGINAS_DIR, archivo), 'utf8');
  const titulo = (html.match(/<title>([^<]*)<\/title>/) || [])[1];
  if (!titulo) throw new Error(`Falta <title> en paginas/${archivo}`);
  const scripts = meta(html, 'scripts').split(',').map((s) => s.trim()).filter(Boolean);
  return { archivo, titulo, descripcion: meta(html, 'description'), pantalla: meta(html, 'pantalla'), scripts };
});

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
// En desarrollo los archivos de publico no se copian: se leen desde su carpeta
const leer = (ruta) => readFileSync(existsSync(enDist(ruta)) ? enDist(ruta) : join(PUBLICO, ruta));

// copiarPublico: false en npm run dev (las fotos se sirven desde publico). react: false si no cambió ningún componente
export async function construir({ silencioso = false, copiarPublico = true, react = true } = {}) {
  const log = silencioso ? () => {} : console.log;
  const env = leerEnv();

  // 1. Carpeta limpia (con los archivos públicos al publicar)
  const reactListo = !react && existsSync(enDist('js/min/resenas.min.js'));
  mkdirSync(DIST, { recursive: true });
  for (const nombre of readdirSync(DIST)) if (!(reactListo && nombre === 'js')) rmSync(join(DIST, nombre), { recursive: true, force: true });
  if (copiarPublico) cpSync(PUBLICO, DIST, { recursive: true });
  mkdirSync(enDist('js/min'), { recursive: true });
  mkdirSync(enDist('css'), { recursive: true });

  // 2. Código de la tienda por grupos, minificado con esbuild
  const define = {
    'process.env.API_RESENAS': JSON.stringify(env.API_RESENAS || '')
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
  if (!reactListo) {
    const vite = await import(pathToFileURL(requerir.resolve('vite')).href);
    await vite.build({ root: FRONTEND, configFile: join(FRONTEND, 'vite.config.js') });
  }
  log(`js/min/resenas.min.js  ${kb(gzipSync(readFileSync(enDist('js/min/resenas.min.js'))).length)} gzip (React)`);

  // 4. Páginas
  let plantilla = readFileSync(join(FRONTEND, 'plantilla.html'), 'utf8');
  const version = (ruta) => huella(leer(ruta));
  const grupos = ['tienda', 'cuenta', 'compra', 'admin'];
  const propios = [...new Set([...plantilla.matchAll(/(?:src|href)="((?:js|css|fuentes)\/[^"?]+)"/g)].map((m) => m[1]))]
    .filter((a) => a !== 'js/version.js').concat(grupos.map((g) => `js/min/${g}.min.js`), 'js/min/resenas.min.js').sort();
  const VERSION = huella(Buffer.concat(propios.map((a) => leer(a))), 10);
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
  const PAGINAS = leerPaginas();
  for (const { archivo, pantalla, scripts: gruposPagina, titulo, descripcion } of PAGINAS) {
    const extra = gruposPagina.map((g) => `js/min/${g}.min.js`);
    const scripts = extra.map((r) => `  <script src="${r}?v=${version(r)}" defer></script>\n`).join('');
    writeFileSync(enDist(archivo), plantilla.replace('{{TITULO}}', titulo).replace('{{DESCRIPCION}}', descripcion)
      .replace('{{PAGINA}}', pantalla).replace('{{PRECARGA}}', PRECARGA[archivo] || '').replace('{{SCRIPTS}}', scripts));
  }
  log(`${PAGINAS.length} páginas generadas · versión ${VERSION}`);
  return VERSION;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) await construir();
