/* ATHLETIX · Servidor de desarrollo del frontend
   Construye frontend/dist (sin prerender), la sirve en http://localhost:5173 y la vuelve a construir
   cada vez que guardas un archivo de frontend/src, la plantilla, la carpeta publico o el .env.
   Uso (dentro de frontend):  npm run dev */
import { createServer } from 'node:http';
import { readFileSync, existsSync, statSync, watch } from 'node:fs';
import { join, extname, normalize } from 'node:path';
import { construir, FRONTEND, DIST } from './construir.mjs';

const PUERTO = Number(process.env.PORT) || 5173;
const TIPOS = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml',
  '.avif': 'image/avif', '.webp': 'image/webp', '.jpg': 'image/jpeg', '.png': 'image/png', '.woff2': 'font/woff2' };

await construir();

createServer((req, res) => {
  const ruta = normalize(decodeURIComponent(new URL(req.url, 'http://x').pathname)).replace(/^(\.\.[/\\])+/, '');
  let archivo = join(DIST, ruta);
  if (existsSync(archivo) && statSync(archivo).isDirectory()) archivo = join(archivo, 'index.html');
  if (!existsSync(archivo)) archivo = join(DIST, '404.html');
  res.writeHead(archivo.endsWith('404.html') && !ruta.endsWith('404.html') ? 404 : 200, { 'Content-Type': TIPOS[extname(archivo)] || 'application/octet-stream', 'Cache-Control': 'no-store' });
  res.end(readFileSync(archivo));
}).listen(PUERTO, () => console.log(`\nTienda en http://localhost:${PUERTO}  (Ctrl + C para detener)`));

let espera = null;
const reconstruir = (archivo) => {
  clearTimeout(espera);
  espera = setTimeout(async () => {
    try { await construir({ silencioso: true }); console.log(`Cambios aplicados (${archivo || 'archivo'}). Recarga el navegador.`); }
    catch (e) { console.error('Error al construir:', e.message); }
  }, 200);
};
for (const carpeta of ['src', 'publico']) watch(join(FRONTEND, carpeta), { recursive: true }, (_, archivo) => reconstruir(archivo));
for (const archivo of ['plantilla.html', '.env']) if (existsSync(join(FRONTEND, archivo))) watch(join(FRONTEND, archivo), () => reconstruir(archivo));
