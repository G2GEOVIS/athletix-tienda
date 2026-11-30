/* ATHLETIX · Servidor de desarrollo del frontend (Vite)
   Construye frontend/dist (sin prerender) y la sirve con el servidor de Vite en http://localhost:5173.
   Cada vez que guardas un archivo de frontend/src, la plantilla, la carpeta publico o el .env,
   vuelve a construir y Vite recarga el navegador solo.
   Uso (dentro de frontend):  npm run dev */
import { createRequire } from 'node:module';
import { existsSync, watch } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { construir, FRONTEND, DIST } from './construir.mjs';

const requerir = createRequire(join(FRONTEND, 'package.json'));
const { createServer } = await import(pathToFileURL(requerir.resolve('vite')).href);

await construir();

const servidor = await createServer({
  root: DIST,
  configFile: false,
  publicDir: false,
  appType: 'mpa',
  logLevel: 'info',
  server: { port: Number(process.env.PORT) || 5173, strictPort: false }
});
await servidor.listen();
servidor.printUrls();

let espera = null;
const reconstruir = (archivo) => {
  clearTimeout(espera);
  espera = setTimeout(async () => {
    try {
      await construir({ silencioso: true });
      servidor.ws.send({ type: 'full-reload' });
      console.log(`Cambios aplicados (${archivo || 'archivo'}).`);
    } catch (e) { console.error('Error al construir:', e.message); }
  }, 200);
};
for (const carpeta of ['src', 'publico']) watch(join(FRONTEND, carpeta), { recursive: true }, (_, archivo) => reconstruir(archivo));
for (const archivo of ['plantilla.html', '.env']) if (existsSync(join(FRONTEND, archivo))) watch(join(FRONTEND, archivo), () => reconstruir(archivo));
