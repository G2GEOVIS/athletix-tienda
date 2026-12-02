/* ATHLETIX · Modelo del carrito y de los favoritos guardados en la cuenta (tablas CARRITO y FAVORITO) */
'use strict';

const CarritoModelo = (() => {
  const { sb, ejecutar, lineas } = Conexion;

  /* ---------- Favoritos y carrito de la cuenta (tablas FAVORITO y CARRITO) ---------- Se guardan en la base para que el cliente vea lo mismo en la computadora y en el celular */
  const cuenta = {
    async favoritos() {
      const r = await ejecutar(sb.from('favorito').select('prd_codigo').order('fav_fecha'));
      return r.error ? r : { datos: (r.datos || []).map((x) => x.prd_codigo) };
    },
    async carrito() {
      const r = await ejecutar(sb.from('carrito').select('prd_codigo, car_talla, car_cantidad').order('car_fecha'));
      return r.error ? r : { datos: (r.datos || []).map((x) => ({ id: x.prd_codigo, talla: x.car_talla === 'U' ? null : x.car_talla, cantidad: x.car_cantidad })) };
    },
    /* Deja en la base exactamente la lista de la pantalla */
    async guardarFavoritos(cedula, ids) {
      if (ids.length) {
        const r = await ejecutar(sb.from('favorito').upsert(ids.map((id) => ({ cli_cedula: cedula, prd_codigo: id })), { onConflict: 'cli_cedula,prd_codigo', ignoreDuplicates: true }));
        if (r.error) return r;
      }
      let q = sb.from('favorito').delete().eq('cli_cedula', cedula);
      if (ids.length) q = q.not('prd_codigo', 'in', `(${ids.map((x) => `"${x}"`).join(',')})`);
      return ejecutar(q);
    },
    // Después de comprar
    async vaciarCarrito(cedula) { return ejecutar(sb.from('carrito').delete().eq('cli_cedula', cedula)); },
    async guardarCarrito(cedula, lineas) {
      const filas = lineas.map((l) => ({ cli_cedula: cedula, prd_codigo: l.id, car_talla: l.talla || 'U', car_cantidad: l.cantidad }));
      if (filas.length) {
        const r = await ejecutar(sb.from('carrito').upsert(filas, { onConflict: 'cli_cedula,prd_codigo,car_talla' }));
        if (r.error) return r;
      }
      const r2 = await ejecutar(sb.from('carrito').select('prd_codigo, car_talla').eq('cli_cedula', cedula));
      if (r2.error) return r2;
      const sobran = (r2.datos || []).filter((x) => !filas.some((f) => f.prd_codigo === x.prd_codigo && f.car_talla === x.car_talla));
      for (const x of sobran) {
        const r3 = await ejecutar(sb.from('carrito').delete().eq('cli_cedula', cedula).eq('prd_codigo', x.prd_codigo).eq('car_talla', x.car_talla));
        if (r3.error) return r3;
      }
      return { datos: true };
    }
  };

  return cuenta;
})();
