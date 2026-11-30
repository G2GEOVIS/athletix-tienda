// Rutas de la API de reseñas: a cada dirección le corresponde una función del controlador
import { Router } from 'express';
import * as controlador from '../controladores/resena.controlador.js';
import { requerirSesion, sesionOpcional } from '../middlewares/autenticacion.js';
import { limitadorEscritura } from '../middlewares/limitador.js';

const rutas = Router();

rutas.get('/calificaciones', controlador.listarCalificaciones);
rutas.get('/resenas/producto/:codigo', sesionOpcional, controlador.listarPorProducto);
rutas.get('/resenas/mias', requerirSesion, controlador.listarMias);
rutas.put('/resenas/:codigo', limitadorEscritura, requerirSesion, controlador.guardar);
rutas.delete('/resenas/:codigo', limitadorEscritura, requerirSesion, controlador.borrar);

export default rutas;
