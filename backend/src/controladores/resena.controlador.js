// Controlador de reseñas: valida lo que llega, consulta los modelos y arma la respuesta
import * as Resena from '../modelos/resena.modelo.js';
import { existeProducto, clienteComproProducto } from '../modelos/compra.modelo.js';

const CODIGO_PRODUCTO = /^[a-z0-9]{1,10}$/;
const MINIMO = 10;
const MAXIMO = 500;

const autorVisible = (c) => `${(c.nombres || '').trim().split(/\s+/)[0]} ${(c.apellidos || '').trim().charAt(0)}.`.trim();

function validarCodigo(req, res) {
  const codigo = String(req.params.codigo || '');
  if (!CODIGO_PRODUCTO.test(codigo)) { res.status(400).json({ error: 'El código del producto no es válido.' }); return null; }
  return codigo;
}

export async function listarCalificaciones(req, res) {
  res.json(await Resena.obtenerCalificaciones());
}

export async function listarPorProducto(req, res) {
  const codigo = validarCodigo(req, res);
  if (!codigo) return;
  res.json(await Resena.obtenerPorProducto(codigo, req.cliente ? req.cliente.cedula : null));
}

export async function listarMias(req, res) {
  res.json(await Resena.obtenerPorCliente(req.cliente.cedula));
}

export async function guardar(req, res) {
  const codigo = validarCodigo(req, res);
  if (!codigo) return;
  const { estrellas, comentario } = req.body || {};
  const texto = typeof comentario === 'string' ? comentario.trim().replace(/\s+/g, ' ') : '';
  if (!Number.isInteger(estrellas) || estrellas < 1 || estrellas > 5) return res.status(400).json({ error: 'Elige de 1 a 5 estrellas.' });
  if (texto.length < MINIMO || texto.length > MAXIMO) return res.status(400).json({ error: `Tu opinión debe tener entre ${MINIMO} y ${MAXIMO} caracteres.` });

  const { cedula, token } = req.cliente;
  if (!(await existeProducto(codigo, token))) return res.status(404).json({ error: 'Ese producto no existe.' });
  if (!(await clienteComproProducto(cedula, codigo, token))) {
    return res.status(403).json({ error: 'No encontramos una compra de este producto en tu cuenta. Solo los clientes que compraron este producto pueden dejar una reseña.' });
  }
  await Resena.guardar({ cedula, producto: codigo, autor: autorVisible(req.cliente), estrellas, comentario: texto });
  res.status(200).json({ mensaje: 'Reseña guardada.' });
}

export async function borrar(req, res) {
  const codigo = validarCodigo(req, res);
  if (!codigo) return;
  const borrada = await Resena.borrar(req.cliente.cedula, codigo);
  if (!borrada) return res.status(404).json({ error: 'No tienes una reseña de este producto.' });
  res.status(204).end();
}
