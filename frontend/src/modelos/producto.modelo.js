/* ATHLETIX · Modelo de productos: catálogo, tallas y stock */
'use strict';

const ProductoModelo = (() => {
  const { sb, ejecutar, mapear, aProducto, aTienda } = Conexion;

  /* ---------- Catálogo ---------- */
  const catalogo = {
    async productos() {
      const r = await ejecutar(sb.from('producto').select('prd_codigo, cat_codigo, prd_nombre, prd_descripcion, prd_genero, prd_precio, prd_visible, prd_tiene_talla, prd_etiqueta, prd_caracteristicas, prd_ficha, producto_talla(pta_talla, pta_cantidad), producto_imagen(pim_orden, pim_url, pim_descripcion)'));
      return mapear(r, aProducto);
    },
    async calificaciones() {
      const r = await ejecutar(sb.from('vista_calificaciones').select('prd_codigo, promedio, opiniones'));
      return mapear(r, (c) => ({ producto_id: c.prd_codigo, promedio: c.promedio, opiniones: c.opiniones }));
    },
    async tiendas() { return mapear(await ejecutar(sb.from('tienda').select('*').order('tie_codigo')), aTienda); }
  };

  return catalogo;
})();
