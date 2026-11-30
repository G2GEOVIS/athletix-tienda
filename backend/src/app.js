// Aplicación Express: seguridad, formato de datos y rutas
import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import { entorno } from './configuracion/entorno.js';
import rutasResenas from './rutas/resena.rutas.js';
import { limitadorGeneral } from './middlewares/limitador.js';
import { rutaNoEncontrada, manejarErrores } from './middlewares/errores.js';

const app = express();

app.disable('x-powered-by');
app.set('trust proxy', 1); // en Vercel la IP real del cliente llega en X-Forwarded-For (la usa el límite de peticiones)
app.use(helmet());
// Orígenes permitidos: la tienda publicada y cualquier puerto de localhost (desarrollo y prerender de la tienda)
const LOCAL = /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/;
const origenPermitido = (origen, responder) => responder(null, !origen || entorno.frontendUrl.includes(origen) || LOCAL.test(origen));
app.use(cors({ origin: origenPermitido, methods: ['GET', 'PUT', 'DELETE'], allowedHeaders: ['Content-Type', 'Authorization'] }));
app.use(express.json({ limit: '10kb' }));
app.use(limitadorGeneral);

app.get('/', (req, res) => res.json({ api: 'ATHLETIX · reseñas', salud: '/api/salud' }));
app.get('/api/salud', (req, res) => res.json({ estado: 'ok' }));
app.use('/api', rutasResenas);

app.use(rutaNoEncontrada);
app.use(manejarErrores);

export default app;
