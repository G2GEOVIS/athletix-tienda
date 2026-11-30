/* Íconos SVG usados por los componentes de reseñas (mismos trazos que nucleo.js) */
const TRAZOS = {
  estrella: <path d="M12 2.8l2.8 5.9 6.4.8-4.7 4.4 1.2 6.4L12 17.2l-5.7 3.1 1.2-6.4L2.8 9.5l6.4-.8z" />,
  check: <path d="m5 12.5 4.5 4.5L19 7.5" />,
  alerta: <><path d="M12 3 2 20h20z" /><path d="M12 10v4M12 17v.01" /></>
};

export default function Icono({ nombre, clase = '' }) {
  return (
    <svg className={clase} viewBox="0 0 24 24" aria-hidden="true" focusable="false">
      {TRAZOS[nombre]}
    </svg>
  );
}
