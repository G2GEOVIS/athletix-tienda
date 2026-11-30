// Límite de peticiones por IP: evita que alguien sature el servidor o publique reseñas en masa
import { rateLimit } from 'express-rate-limit';

const mensaje = { error: 'Hiciste demasiadas peticiones seguidas. Espera unos minutos e intenta de nuevo.' };

export const limitadorGeneral = rateLimit({ windowMs: 15 * 60 * 1000, limit: 1000, standardHeaders: 'draft-7', legacyHeaders: false, message: mensaje });
export const limitadorEscritura = rateLimit({ windowMs: 15 * 60 * 1000, limit: 20, standardHeaders: 'draft-7', legacyHeaders: false, message: mensaje });
