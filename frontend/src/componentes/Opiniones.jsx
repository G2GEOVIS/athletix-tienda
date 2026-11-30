import { useEffect, useRef } from 'react';
import Estrellas from './Estrellas.jsx';
import Icono from './Iconos.jsx';

export const PALABRA_ESTRELLAS = { 5: 'Excelente', 4: 'Muy bueno', 3: 'Bueno', 2: 'Regular', 1: 'Malo' };
const plural = (n, uno, varios) => `${n} ${n === 1 ? uno : varios}`;
const fecha = (iso) => new Date(iso).toLocaleDateString('es-EC', { day: 'numeric', month: 'long', year: 'numeric' });
const iniciales = (autor) => autor.split(' ').map((w) => w[0] || '').join('').slice(0, 2).toUpperCase();

/* Resumen de calificaciones y lista de opiniones de un producto.
   alMontar: la vista pinta en #zona-escribir el botón para escribir o editar la reseña. */
export default function Opiniones({ resenas, alMontar }) {
  const zonaEscribir = useRef(null);
  const total = resenas.length;
  const promedio = total ? resenas.reduce((s, r) => s + r.estrellas, 0) / total : 0;

  useEffect(() => {
    if (alMontar) alMontar(zonaEscribir.current);
  }, [alMontar]);

  return (
    <div className="opiniones">
      <div>
        {total ? (
          <>
            <p className="resumen-opiniones__nota">{promedio.toFixed(1)}</p>
            <Estrellas valor={promedio} />
            <p className="texto-suave">Basado en {plural(total, 'opinión', 'opiniones')} de clientes que compraron</p>
            <ul className="barras" aria-label="Distribución de calificaciones">
              {[5, 4, 3, 2, 1].map((n) => {
                const cuantas = resenas.filter((r) => r.estrellas === n).length;
                const porcentaje = Math.round((cuantas / total) * 100);
                return (
                  <li className="barra" key={n}>
                    <span>{plural(n, 'estrella', 'estrellas')}</span>
                    <span className="barra__pista" aria-hidden="true"><span className="barra__relleno" style={{ width: `${porcentaje}%` }} /></span>
                    <span>{cuantas}</span>
                  </li>
                );
              })}
            </ul>
          </>
        ) : (
          <>
            <p className="resumen-opiniones__nota" style={{ fontSize: '1.5rem' }}>Aún no hay opiniones</p>
            <p className="texto-suave">Las opiniones solo las pueden dejar clientes que compraron este producto.</p>
          </>
        )}
        <div id="zona-escribir" ref={zonaEscribir} style={{ marginTop: '1.25rem' }} />
      </div>
      <ul className="resenas">
        {resenas.map((r, i) => {
          const autor = r.autor || 'Cliente';
          return (
            <li className={`resena${r.mia ? ' resena--mia' : ''}`} key={i}>
              <div className="resena__cabecera">
                <span className="resena__avatar" aria-hidden="true">{iniciales(autor)}</span>
                <div>
                  <p className="resena__autor">{autor}{r.mia && <> <span className="resena__tuya">Tu reseña</span></>}</p>
                  <p className="resena__fecha">{fecha(r.creado_en)}</p>
                </div>
              </div>
              <p className="resena__nota">
                <Estrellas valor={r.estrellas} />
                <span className="solo-lector">{r.estrellas} de 5 estrellas</span>
                <strong>{PALABRA_ESTRELLAS[r.estrellas] || ''}</strong>
              </p>
              <p className="resena__texto">{r.comentario}</p>
              <p className="resena__pie">
                <span className="verificada"><Icono nombre="check" />Compra verificada</span>
                <span>Compró este producto en ATHLETIX</span>
              </p>
            </li>
          );
        })}
      </ul>
    </div>
  );
}
