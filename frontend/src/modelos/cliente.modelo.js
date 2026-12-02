/* ATHLETIX · Modelo del cliente: sesión (inicio, registro, contraseña) y datos del perfil */
'use strict';

const ClienteModelo = (() => {
  const { sb, ejecutar, urlRegreso, mapear, aCliente, aTarjeta } = Conexion;

  /* ---------- Sesión ---------- */
  const auth = {
    async sesion() {
      if (!sb) return null;
      try { const { data } = await sb.auth.getSession(); return data.session; } catch (e) { return null; }
    },
    alCambiar(fn) { if (sb) sb.auth.onAuthStateChange((evento, sesion) => fn(evento, sesion)); },
    registrar(correo, clave, perfil) {
      return ejecutar(sb.auth.signUp({ email: correo, password: clave, options: { data: perfil, emailRedirectTo: urlRegreso() } }));
    },
    ingresar(correo, clave) { return ejecutar(sb.auth.signInWithPassword({ email: correo, password: clave })); },
    /* Ingreso con Google (OAuth): Google confirma el correo y Supabase crea la cuenta */
    ingresarConGoogle() {
      return ejecutar(sb.auth.signInWithOAuth({ provider: 'google', options: { redirectTo: urlRegreso() } }));
    },
    /* El botón de Google solo aparece si el proveedor está activado en Supabase */
    async googleActivo() {
      try {
        const r = await fetch(CONFIG.supabase.url + '/auth/v1/settings', { headers: { apikey: CONFIG.supabase.clave } });
        const d = await r.json();
        return !!(d.external && d.external.google);
      } catch (e) { return false; }
    },
    reenviarConfirmacion(correo) {
      return ejecutar(sb.auth.resend({ type: 'signup', email: correo, options: { emailRedirectTo: urlRegreso() } }));
    },
    recuperarClave(correo) { return ejecutar(sb.auth.resetPasswordForEmail(correo, { redirectTo: urlRegreso() })); },
    cambiarClave(clave) { return ejecutar(sb.auth.updateUser({ password: clave })); },
    salir() { return ejecutar(sb.auth.signOut()); }
  };

  /* ---------- Cliente ---------- */
  const cliente = {
    async cedulaRegistrada(cedula) { const r = await ejecutar(sb.rpc('cedula_registrada', { p_cedula: cedula })); return r.error ? r : { datos: !!r.datos }; },
    // Si la función todavía no existe en la base, se deja pasar (la regla única de la tabla igual lo impide)
    async celularRegistrado(celular) { const r = await ejecutar(sb.rpc('celular_registrado', { p_celular: celular })); return r.error ? { datos: false } : { datos: !!r.datos }; },
    async correoRegistrado(correo) { const r = await ejecutar(sb.rpc('correo_registrado', { p_correo: correo })); return r.error ? r : { datos: !!r.datos }; },
    async perfil(usuario) { return mapear(await ejecutar(sb.from('cliente').select('*').eq('cli_usuario', usuario).maybeSingle()), aCliente); },
    async crear(d) {
      return mapear(await ejecutar(sb.from('cliente').insert({ cli_cedula: d.cedula, ...(d.pais && d.pais !== 'Ecuador' ? { cli_pais: d.pais, cli_tipo_documento: 'Pasaporte' } : {}), cli_usuario: d.id, cli_nombres: d.nombres, cli_apellidos: d.apellidos, cli_celular: d.telefono, cli_direccion: d.direccion || null, cli_correo: d.correo }).select().single()), aCliente);
    },
    async actualizar(usuario, d) {
      return mapear(await ejecutar(sb.from('cliente').update({ cli_nombres: d.nombres, cli_apellidos: d.apellidos, cli_celular: d.telefono, cli_direccion: d.direccion || null }).eq('cli_usuario', usuario).select().single()), aCliente);
    },
    async esAdmin() { const r = await ejecutar(sb.rpc('es_admin')); return !r.error && r.datos === true; },

    async tarjetas() { return mapear(await ejecutar(sb.from('metodo_pago').select('*').order('mtp_codigo', { ascending: false })), aTarjeta); },
    async guardarTarjeta(d) {
      const fila = { cli_cedula: d.cedula, mtp_marca: d.marca, mtp_ultimos4: d.ultimos4, mtp_titular: d.titular, mtp_mes_vence: d.mes_vence, mtp_anio_vence: d.anio_vence };
      const existente = await ejecutar(sb.from('metodo_pago').select('mtp_codigo').match(fila).maybeSingle());
      if (existente.error) return existente;
      if (existente.datos) return { datos: { id: existente.datos.mtp_codigo } };
      return mapear(await ejecutar(sb.from('metodo_pago').insert(fila).select('mtp_codigo').single()), (t) => ({ id: t.mtp_codigo }));
    },
    borrarTarjeta(id) { return ejecutar(sb.from('metodo_pago').delete().eq('mtp_codigo', id)); }
  };

  return { auth, cliente };
})();
