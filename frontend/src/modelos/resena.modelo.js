/* ATHLETIX · Modelo de reseñas: el backend Express (Neon) y, si no está configurado, Supabase */
'use strict';

const ResenaModelo = (() => {
  const { sb, ejecutar, mapear, aResena } = Conexion;

  /* ---------- Reseñas ---------- */
  const resenas = {
    /* Reseñas que escribió el cliente con sesión abierta (para mostrarlas en Mis pedidos) */
    async mias() {
      return mapear(await ejecutar(sb.from('vista_resenas').select('*').eq('es_mia', true)), aResena);
    },
    async deProducto(codigo) {
      return mapear(await ejecutar(sb.from('vista_resenas').select('*').eq('prd_codigo', codigo).order('res_fecha', { ascending: false }).limit(50)), aResena);
    },
    /* Una reseña por cliente y producto: si ya existe se edita, si no se crea */
    async guardar(existe, d) {
      const r = existe
        ? await ejecutar(sb.from('resena').update({ res_estrellas: d.estrellas, res_comentario: d.comentario }).eq('cli_cedula', d.cedula).eq('prd_codigo', d.producto))
        : await ejecutar(sb.from('resena').insert({ cli_cedula: d.cedula, prd_codigo: d.producto, res_estrellas: d.estrellas, res_comentario: d.comentario }));
      return r.error ? r : { datos: true };
    },
    borrar(cedula, producto) { return ejecutar(sb.from('resena').delete().eq('cli_cedula', cedula).eq('prd_codigo', producto)); }
  };

  return resenas;
})();

// Reseñas desde el backend Express (CONFIG.apiResenas); sin backend usa el modelo de Supabase de arriba
const Resenas = (() => {
  const API = (CONFIG.apiResenas || '').replace(/\/+$/, '');

  if (!API) {
    return {
      usaServidor: false,
      calificaciones: () => Api.catalogo.calificaciones(),
      deProducto: (codigo) => Api.resenas.deProducto(codigo),
      mias: () => Api.resenas.mias(),
      guardar: (existe, d) => Api.resenas.guardar(existe, d),
      borrar: (cedula, producto) => Api.resenas.borrar(cedula, producto)
    };
  }

  // Petición al servidor con la sesión del cliente (token de Supabase) y tiempo límite
  async function pedir(ruta, { metodo = 'GET', cuerpo, conSesion = false } = {}) {
    const cabeceras = { Accept: 'application/json' };
    if (cuerpo) cabeceras['Content-Type'] = 'application/json';
    const sesion = await Api.auth.sesion();
    if (sesion) cabeceras.Authorization = `Bearer ${sesion.access_token}`;
    else if (conSesion) return { error: 'Inicia sesión para continuar.' };
    const control = new AbortController();
    const temporizador = setTimeout(() => control.abort(), CONFIG.tiempoEsperaMs);
    try {
      const r = await fetch(API + ruta, { method: metodo, headers: cabeceras, body: cuerpo ? JSON.stringify(cuerpo) : undefined, signal: control.signal });
      const datos = r.status === 204 ? null : await r.json().catch(() => null);
      if (!r.ok) return { error: (datos && datos.error) || 'No pudimos completar la acción. Intenta de nuevo.' };
      return { datos };
    } catch (e) {
      return { error: 'No pudimos conectarnos con el servidor de reseñas. Revisa que esté encendido.' };
    } finally {
      clearTimeout(temporizador);
    }
  }

  const aResena = (r) => ({ id: r.producto, mia: !!r.es_mia, autor: r.autor, estrellas: r.estrellas, comentario: r.comentario, creado_en: r.fecha });
  const lista = (r) => (r.error ? r : { datos: (r.datos || []).map(aResena) });

  return {
    usaServidor: true,
    async calificaciones() {
      const r = await pedir('/api/calificaciones');
      return r.error ? r : { datos: (r.datos || []).map((c) => ({ producto_id: c.producto, promedio: c.promedio, opiniones: c.opiniones })) };
    },
    async deProducto(codigo) { return lista(await pedir(`/api/resenas/producto/${encodeURIComponent(codigo)}`)); },
    async mias() { return lista(await pedir('/api/resenas/mias', { conSesion: true })); },
    async guardar(existe, d) {
      const r = await pedir(`/api/resenas/${encodeURIComponent(d.producto)}`, { metodo: 'PUT', conSesion: true, cuerpo: { estrellas: d.estrellas, comentario: d.comentario } });
      return r.error ? r : { datos: true };
    },
    async borrar(cedula, producto) {
      const r = await pedir(`/api/resenas/${encodeURIComponent(producto)}`, { metodo: 'DELETE', conSesion: true });
      return r.error ? r : { datos: true };
    }
  };
})();
