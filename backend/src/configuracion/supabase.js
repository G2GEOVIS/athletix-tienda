// Consultas a Supabase por su API REST, siempre con el token del cliente
import { entorno } from './entorno.js';

const TIEMPO_LIMITE_MS = 10000;

export async function consultarSupabase(ruta, token) {
  const respuesta = await fetch(`${entorno.supabase.url}${ruta}`, {
    headers: { apikey: entorno.supabase.clave, Authorization: `Bearer ${token}`, Accept: 'application/json' },
    signal: AbortSignal.timeout(TIEMPO_LIMITE_MS)
  });
  const datos = await respuesta.json().catch(() => null);
  return { ok: respuesta.ok, estado: respuesta.status, datos };
}
