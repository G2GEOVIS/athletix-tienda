/* ATHLETIX · Modelo de reseñas: COMELE.RESENA del servidor Guayaquil (la página las pide al servidor Quito, que las lee por el link) */
'use strict';

const ResenaModelo = (() => {
  const { sb, ejecutar, mapear, aResena } = Conexion;

  const resenas = {
    /* Reseñas que escribió el cliente con sesión abierta (para mostrarlas en Mis pedidos) */
    async mias() { return mapear(await ejecutar(sb.rpc('mis_resenas')), aResena); },
    async deProducto(codigo) { return mapear(await ejecutar(sb.rpc('resenas_producto', { p_codigo: codigo })), aResena); },
    /* Una reseña por cliente y producto: si ya existe se edita, si no se crea (solo quien compró el producto) */
    async guardar(existe, d) {
      const r = await ejecutar(sb.rpc('guardar_resena', { p_producto: d.producto, p_estrellas: d.estrellas, p_comentario: d.comentario }));
      return r.error ? r : { datos: true };
    },
    borrar(cedula, producto) { return ejecutar(sb.rpc('borrar_resena', { p_producto: producto })); }
  };

  return resenas;
})();

// Las vistas usan "Resenas" (antes podía ser el backend Express); ahora todo va a Supabase
const Resenas = {
  calificaciones: () => Api.catalogo.calificaciones(),
  deProducto: (codigo) => Api.resenas.deProducto(codigo),
  mias: () => Api.resenas.mias(),
  guardar: (existe, d) => Api.resenas.guardar(existe, d),
  borrar: (cedula, producto) => Api.resenas.borrar(cedula, producto)
};
