/* ATHLETIX · Partes de HTML que comparten las pantallas de la compra */
'use strict';

function botonesEntrega() {
  return `<button class="boton boton--principal boton--bloque" type="submit" form="form-retiro">Continuar al pago</button><a class="boton boton--texto boton--bloque" href="carrito.html">${icono('izquierda')}Volver al carrito</a>`;
}
function textoEntrega(e, tienda) {
  return `<strong style="font-size:1rem">Retiro en ${esc(tienda ? tienda.nombre : '')} · listo ${diaRetiro(listoEstimado(tienda, minutosRetiro(estado.carrito)).toISOString())}</strong><p class="texto-suave">${esc(tienda ? tienda.direccion : '')}</p>`;
}
function textoPago(pago, datosTarjeta) {
  if (!pago) return '';
  if (pago.tarjeta === null) return 'Efectivo en la tienda al retirar (pendiente)';
  if (datosTarjeta) return `Tarjeta ${datosTarjeta.registro.marca} terminada en ${datosTarjeta.registro.ultimos4}`;
  return 'Tarjeta guardada';
}
const horaCorta = (f) => new Date(f).toLocaleTimeString('es-EC', { hour: '2-digit', minute: '2-digit' });
