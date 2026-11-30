// Modelo de clientes: datos que viven en Supabase (cuenta de Supabase Auth y tabla CLIENTE)
import { consultarSupabase } from '../configuracion/supabase.js';

// Devuelve el usuario dueño del token o null si el token no es válido o ya venció
export async function obtenerUsuarioPorToken(token) {
  const r = await consultarSupabase('/auth/v1/user', token);
  return r.ok && r.datos && r.datos.id ? r.datos : null;
}

// Cliente (cédula y nombre) de un usuario. Las reglas de la base solo dejan ver el propio perfil.
export async function obtenerClientePorUsuario(idUsuario, token) {
  const r = await consultarSupabase(
    `/rest/v1/cliente?select=cli_cedula,cli_nombres,cli_apellidos&cli_usuario=eq.${encodeURIComponent(idUsuario)}&limit=1`, token
  );
  if (!r.ok || !Array.isArray(r.datos) || !r.datos.length) return null;
  const c = r.datos[0];
  return { cedula: c.cli_cedula.trim(), nombres: c.cli_nombres, apellidos: c.cli_apellidos };
}
