// Modelo de compras: revisa en Supabase los productos y pedidos (tablas PRODUCTO, PEDIDO y DETALLE_PEDIDO)
import { consultarSupabase } from '../configuracion/supabase.js';

export async function existeProducto(codigoProducto, token) {
  const r = await consultarSupabase(`/rest/v1/producto?select=prd_codigo&prd_codigo=eq.${encodeURIComponent(codigoProducto)}&limit=1`, token);
  return r.ok && Array.isArray(r.datos) && r.datos.length > 0;
}

// true si el cliente tiene al menos un pedido no cancelado con ese producto
export async function clienteComproProducto(cedulaCliente, codigoProducto, token) {
  const r = await consultarSupabase(
    '/rest/v1/detalle_pedido?select=ped_numero,pedido!inner(ped_estado,cli_cedula)' +
    `&prd_codigo=eq.${encodeURIComponent(codigoProducto)}` +
    `&pedido.cli_cedula=eq.${encodeURIComponent(cedulaCliente)}&pedido.ped_estado=neq.Cancelado&limit=1`,
    token
  );
  if (!r.ok) throw new Error(`Supabase respondió ${r.estado} al revisar la compra`);
  return Array.isArray(r.datos) && r.datos.length > 0;
}
