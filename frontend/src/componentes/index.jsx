/* ATHLETIX · Componentes de React de las reseñas
   Se compilan en js/min/resenas.min.js y quedan disponibles como window.ResenasReact
   para que las vistas de la tienda (vistas/tienda.js y vistas/cuenta.js) los monten donde los necesitan. */
import { createRoot } from 'react-dom/client';
import { flushSync } from 'react-dom';
import Opiniones from './Opiniones.jsx';
import FormularioResena from './FormularioResena.jsx';

const raices = new WeakMap();

function montar(elemento, componente) {
  let raiz = raices.get(elemento);
  if (!raiz) { raiz = createRoot(elemento); raices.set(elemento, raiz); }
  flushSync(() => raiz.render(componente));
}

function desmontar(elemento) {
  const raiz = raices.get(elemento);
  if (raiz) { raiz.unmount(); raices.delete(elemento); }
}

window.ResenasReact = {
  montarOpiniones: (elemento, props) => montar(elemento, <Opiniones {...props} />),
  montarFormulario: (elemento, props) => montar(elemento, <FormularioResena {...props} />),
  desmontar
};
