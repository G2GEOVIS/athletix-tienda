import { useEffect, useRef, useState } from 'react';
import Icono from './Iconos.jsx';

const plural = (n, uno, varios) => `${n} ${n === 1 ? uno : varios}`;
const MINIMO = 10;
const MAXIMO = 500;

/* Formulario para escribir, editar o borrar la reseña de un producto (se muestra dentro del diálogo de la tienda).
   alGuardar y alBorrar llaman al servicio de reseñas y devuelven { error } si algo falló. */
export default function FormularioResena({ nombreProducto, pedido, mia, alGuardar, alBorrar, alTerminar }) {
  const [estrellas, setEstrellas] = useState(mia ? mia.estrellas : 0);
  const [comentario, setComentario] = useState(mia ? mia.comentario : '');
  const [errores, setErrores] = useState({});
  const [resumen, setResumen] = useState(null);
  const [ocupado, setOcupado] = useState('');
  const primeraEstrella = useRef(null);
  const elegida = useRef(null);
  const cajaResumen = useRef(null);

  useEffect(() => { (elegida.current || primeraEstrella.current).focus(); }, []);
  useEffect(() => { if (resumen && cajaResumen.current) { cajaResumen.current.focus(); cajaResumen.current.scrollIntoView({ block: 'center' }); } }, [resumen]);

  function validar() {
    const texto = comentario.trim().replace(/\s+/g, ' ');
    const nuevos = {};
    if (!estrellas) nuevos['estrella-1'] = 'Elige de 1 a 5 estrellas.';
    if (texto.length < MINIMO) nuevos.comentario = `Escribe al menos ${MINIMO} caracteres.`;
    setErrores(nuevos);
    const lista = Object.entries(nuevos);
    setResumen(lista.length ? { titulo: 'Revisa tu reseña:', lista } : null);
    return lista.length ? null : texto;
  }

  async function enviar(e) {
    e.preventDefault();
    if (ocupado) return;
    const texto = validar();
    if (!texto) return;
    setOcupado('guardar');
    const r = await alGuardar(estrellas, texto);
    setOcupado('');
    if (r && r.error) { setResumen({ titulo: 'No pudimos continuar:', lista: [['', r.error]] }); return; }
    alTerminar('¡Gracias! Tu reseña ya está publicada.');
  }

  async function borrar() {
    if (ocupado) return;
    setOcupado('borrar');
    const r = await alBorrar();
    setOcupado('');
    if (r && r.error) { setResumen({ titulo: 'No pudimos continuar:', lista: [['', r.error]] }); return; }
    alTerminar('Borraste tu reseña.');
  }

  const enfocar = (e, id) => { e.preventDefault(); const campo = document.getElementById(id); if (campo) campo.focus(); };
  const textoBoton = (accion, normal, espera) => (ocupado === accion ? <><span className="mini-carga" aria-hidden="true" />{espera}</> : normal);

  return (
    <>
      <h2 className="dialogo__titulo" id="dialogo-titulo">{mia ? 'Editar mi reseña' : 'Escribir reseña'}</h2>
      <p className="texto-suave" style={{ marginBottom: pedido ? '.5rem' : '1rem' }}>{nombreProducto}</p>
      {pedido && <p className="verificada" style={{ marginBottom: '1rem' }}><Icono nombre="check" />Compra verificada · pedido {pedido}</p>}
      <form className="formulario" id="form-resena" noValidate onSubmit={enviar}>
        <div className="alerta alerta-errores" tabIndex={-1} role="alert" hidden={!resumen} ref={cajaResumen}>
          {resumen && (
            <>
              <Icono nombre="alerta" />
              <div>
                <p>{resumen.titulo}</p>
                <ul>{resumen.lista.map(([id, mensaje]) => <li key={id + mensaje}>{id ? <a href={`#${id}`} onClick={(e) => enfocar(e, id)}>{mensaje}</a> : mensaje}</li>)}</ul>
              </div>
            </>
          )}
        </div>

        <fieldset className="selector-estrellas" aria-describedby="estrellas-error">
          <legend>Tu calificación <span className="requerido" aria-hidden="true">*</span></legend>
          <div className="selector-estrellas__lista">
            {[1, 2, 3, 4, 5].map((n) => (
              <label key={n} className={n <= estrellas ? 'activa' : ''}>
                <input type="radio" name="estrellas" id={`estrella-${n}`} value={n} checked={estrellas === n}
                  aria-invalid={n === 1 && errores['estrella-1'] ? 'true' : undefined}
                  ref={n === 1 ? primeraEstrella : estrellas === n ? elegida : undefined}
                  onChange={() => { setEstrellas(n); setErrores((x) => ({ ...x, 'estrella-1': '' })); }} />
                <span aria-hidden="true"><Icono nombre="estrella" /></span>
                <span className="solo-lector">{plural(n, 'estrella', 'estrellas')}</span>
              </label>
            ))}
          </div>
          <p className="campo__error" id="estrellas-error" hidden={!errores['estrella-1']}><Icono nombre="alerta" /><span>{errores['estrella-1']}</span></p>
        </fieldset>

        <div className="campo">
          <label htmlFor="comentario">Tu opinión <span className="requerido" aria-hidden="true">*</span></label>
          <p className="campo__ayuda" id="comentario-ayuda">Entre {MINIMO} y {MAXIMO} caracteres. Cuéntanos cómo te fue con el producto.</p>
          <textarea id="comentario" name="comentario" rows={4} maxLength={MAXIMO} value={comentario}
            aria-invalid={errores.comentario ? 'true' : undefined}
            aria-describedby="comentario-ayuda comentario-error contador-comentario"
            onChange={(e) => setComentario(e.target.value)} />
          <p className="texto-suave" id="contador-comentario" aria-live="polite">{comentario.length} / {MAXIMO}</p>
          <p className="campo__error" id="comentario-error" hidden={!errores.comentario}><Icono nombre="alerta" /><span>{errores.comentario}</span></p>
        </div>

        <div className="dialogo__botones">
          {mia
            ? <button className="boton boton--secundario" type="button" onClick={borrar} disabled={!!ocupado} aria-busy={ocupado === 'borrar' || undefined}>{textoBoton('borrar', 'Borrar', 'Borrando…')}</button>
            : <button className="boton boton--secundario" type="button" data-cerrar-dialogo>Cancelar</button>}
          <button className="boton boton--principal" type="submit" disabled={!!ocupado} aria-busy={ocupado === 'guardar' || undefined}>{textoBoton('guardar', 'Publicar reseña', 'Publicando…')}</button>
        </div>
      </form>
    </>
  );
}
