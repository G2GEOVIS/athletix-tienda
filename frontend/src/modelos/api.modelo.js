/* ATHLETIX · Une los modelos en un solo objeto (Api) para que los controladores pidan los datos */
'use strict';

const Api = {
  disponible: Conexion.disponible,
  traducir: Conexion.traducir,
  auth: ClienteModelo.auth,
  cliente: ClienteModelo.cliente,
  catalogo: ProductoModelo,
  cuenta: CarritoModelo,
  pedidos: PedidoModelo,
  admin: AdminModelo,
  resenas: ResenaModelo,
  correo: CorreoModelo
};
