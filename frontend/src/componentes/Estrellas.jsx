import Icono from './Iconos.jsx';

/* Cinco estrellas: las primeras "valor" llenas y el resto vacías (solo visual; el texto para lectores va aparte) */
export default function Estrellas({ valor }) {
  const llenas = Math.round(valor);
  return (
    <span className="estrellas" aria-hidden="true">
      {[1, 2, 3, 4, 5].map((n) => <Icono key={n} nombre="estrella" clase={n <= llenas ? '' : 'vacia'} />)}
    </span>
  );
}
