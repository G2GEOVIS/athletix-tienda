// Revisa la sesión del cliente: el frontend envía el token de Supabase en la cabecera Authorization
import { obtenerUsuarioPorToken, obtenerClientePorUsuario } from '../modelos/cliente.modelo.js';

function leerToken(req) {
  const cabecera = req.get('Authorization') || '';
  const [tipo, token] = cabecera.split(' ');
  return tipo === 'Bearer' && token && token.length < 4096 ? token : null;
}

async function buscarCliente(token) {
  const usuario = await obtenerUsuarioPorToken(token);
  if (!usuario) return null;
  const cliente = await obtenerClientePorUsuario(usuario.id, token);
  return cliente ? { ...cliente, token } : null;
}

// La ruta exige sesión con perfil de cliente completo
export async function requerirSesion(req, res, next) {
  const token = leerToken(req);
  if (!token) return res.status(401).json({ error: 'Inicia sesión para continuar.' });
  const cliente = await buscarCliente(token);
  if (!cliente) return res.status(401).json({ error: 'Tu sesión venció o tu perfil está incompleto. Vuelve a iniciar sesión.' });
  req.cliente = cliente;
  next();
}

// La ruta funciona con o sin sesión (con sesión se marca cuál reseña es del cliente)
export async function sesionOpcional(req, res, next) {
  const token = leerToken(req);
  if (token) req.cliente = await buscarCliente(token);
  next();
}
