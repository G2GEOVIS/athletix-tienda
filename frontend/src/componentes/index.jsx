/* ATHLETIX · Componentes de React de las reseñas (Vite los compila en js/min/resenas.min.js) */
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

export function desmontar(elemento) {
  const raiz = raices.get(elemento);
  if (raiz) { raiz.unmount(); raices.delete(elemento); }
}

export const montarOpiniones = (elemento, props) => montar(elemento, <Opiniones {...props} />);
export const montarFormulario = (elemento, props) => montar(elemento, <FormularioResena {...props} />);
