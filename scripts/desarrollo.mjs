/* ATHLETIX · Servidor de desarrollo del frontend (Vite) en http://localhost:5173 */
import { createRequire } from 'node:module';
import { existsSync, watch } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { construir, FRONTEND, DIST, PUBLICO } from './construir.mjs';

const requerir = createRequire(join(FRONTEND, 'package.json'));
const { createServer } = await import(pathToFileURL(requerir.resolve('vite')).href);

// Las fotos, fuentes y librerías se sirven directo desde publico (no se copian 240 MB a dist)
await construir({ copiarPublico: false });

const servidor = await createServer({
  root: DIST,
  configFile: false,
  publicDir: PUBLICO,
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
      await construir({ silencioso: true, copiarPublico: false, react: /componentes|\.jsx$/.test(archivo || '') });
      servidor.ws.send({ type: 'full-reload' });
      console.log(`Cambios aplicados (${archivo || 'archivo'}).`);
    } catch (e) { console.error('Error al construir:', e.message); }
  }, 200);
};
for (const carpeta of ['src', 'paginas']) watch(join(FRONTEND, carpeta), { recursive: true }, (_, archivo) => reconstruir(archivo));
for (const archivo of ['plantilla.html', '.env']) if (existsSync(join(FRONTEND, archivo))) watch(join(FRONTEND, archivo), () => reconstruir(archivo));
