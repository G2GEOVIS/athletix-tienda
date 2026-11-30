// Respuestas para rutas que no existen y para errores inesperados (sin mostrar detalles internos)
export function rutaNoEncontrada(req, res) {
  res.status(404).json({ error: 'La ruta solicitada no existe.' });
}

export function manejarErrores(error, req, res, next) {
  if (res.headersSent) return next(error);
  if (error.type === 'entity.parse.failed') return res.status(400).json({ error: 'Los datos enviados no tienen un formato válido.' });
  if (error.type === 'entity.too.large') return res.status(413).json({ error: 'Los datos enviados son demasiado grandes.' });
  console.error(`[${new Date().toISOString()}] ${req.method} ${req.originalUrl}:`, error.message);
  const sinBase = ['ECONNREFUSED', 'ENOTFOUND', 'ETIMEDOUT', '28P01', '3D000', '57P01'].includes(error.code);
  res.status(sinBase ? 503 : 500).json({
    error: sinBase ? 'El servidor no pudo conectarse con la base de datos de reseñas.' : 'Ocurrió un error en el servidor. Intenta de nuevo.'
  });
}
