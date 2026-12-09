/* ATHLETIX · Modelo de productos: catálogo, tallas y stock */
'use strict';

const ProductoModelo = (() => {
  const { sb, ejecutar, mapear, aProducto, aTienda } = Conexion;

  /* ---------- Catálogo ---------- */
  const catalogo = {
    async productos() {
      // Catálogo de PROD (servidor Quito); la existencia de cada talla es la suma de las tres bodegas
      const r = await ejecutar(sb.rpc('catalogo'));
      return mapear(r, aProducto);
    },
    async calificaciones() {
      // Reseñas de COMELE (servidor Guayaquil, por el link)
      const r = await ejecutar(sb.rpc('calificaciones'));
      return mapear(r, (c) => ({ producto_id: c.prd_codigo, promedio: c.promedio, opiniones: c.opiniones }));
    },
    async tiendas() { return mapear(await ejecutar(sb.rpc('sucursales')), aTienda); }
  };

  return catalogo;
})();
