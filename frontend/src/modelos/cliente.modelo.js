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
    async perfil() { return mapear(await ejecutar(sb.rpc('mi_perfil')), aCliente); },
    async crear(d) {
      return mapear(await ejecutar(sb.rpc('crear_cliente', { p_cedula: d.cedula, p_pais: d.pais || 'Ecuador', p_nombres: d.nombres, p_apellidos: d.apellidos, p_celular: d.telefono, p_direccion: d.direccion || null })), aCliente);
    },
    async actualizar(usuario, d) {
      return mapear(await ejecutar(sb.rpc('actualizar_cliente', { p_nombres: d.nombres, p_apellidos: d.apellidos, p_celular: d.telefono, p_direccion: d.direccion || null })), aCliente);
    },
    async esAdmin() { const r = await ejecutar(sb.rpc('es_admin')); return !r.error && r.datos === true; },
    // Rol del personal (tabla EMPLEADO): null si la cuenta es de un cliente
    async rol() { const r = await ejecutar(sb.rpc('mi_rol')); return r.error ? null : (r.datos || null); },

    // Tarjetas guardadas: COMELE.METODO_PAGO (servidor Guayaquil)
    async tarjetas() { return mapear(await ejecutar(sb.rpc('mis_tarjetas')), aTarjeta); },
    async guardarTarjeta(d) {
      const r = await ejecutar(sb.rpc('guardar_tarjeta', { p_marca: d.marca, p_ultimos4: d.ultimos4, p_titular: d.titular, p_mes: d.mes_vence, p_anio: d.anio_vence }));
      return r.error ? r : { datos: { id: r.datos } };
    },
    borrarTarjeta(id) { return ejecutar(sb.rpc('borrar_tarjeta', { p_id: id })); }
  };

  return { auth, cliente };
})();
