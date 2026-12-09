/* ATHLETIX · Modelo del carrito y de los favoritos de la cuenta (COMELE.CARRITO, PROD_CARRITO y FAVORITO del servidor Guayaquil) */
'use strict';

const CarritoModelo = (() => {
  const { sb, ejecutar } = Conexion;

  /* Se guardan en la base para que el cliente vea lo mismo en la computadora y en el celular */
  const cuenta = {
    async favoritos() { return ejecutar(sb.rpc('mis_favoritos')); },
    async carrito() {
      const r = await ejecutar(sb.rpc('mi_carrito'));
      return r.error ? r : { datos: (r.datos || []).map((x) => ({ id: x.prd_codigo, talla: x.car_talla === 'U' ? null : x.car_talla, cantidad: x.car_cantidad })) };
    },
    /* Deja en la base exactamente la lista de la pantalla */
    guardarFavoritos(cedula, ids) { return ejecutar(sb.rpc('guardar_favoritos', { p_ids: ids })); },
    // Después de comprar
    vaciarCarrito() { return ejecutar(sb.rpc('vaciar_carrito')); },
    guardarCarrito(cedula, lineas) { return ejecutar(sb.rpc('guardar_carrito', { p_lineas: lineas.map((l) => ({ id: l.id, talla: l.talla || 'U', cantidad: l.cantidad })) })); }
  };

  return cuenta;
})();
