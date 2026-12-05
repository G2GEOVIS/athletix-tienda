/* ATHLETIX · Vista de la portada: arma el HTML con los datos que le pasa controladores/producto.controlador.js */
'use strict';

function vistaInicio({ destacado, cats, vistos }) {
  return `
    <section class="hero" aria-labelledby="hero-titulo">
      <div class="contenedor hero__grilla">
        <div>
          <span class="hero__etiqueta">NUEVO · CARRERA 2026</span>
          <h1 class="hero__titulo" id="hero-titulo">Vuela en cada kilómetro</h1>
          <p class="hero__texto">${esc(destacado.nombre)}: espuma FF Turbo+ y placa de carbono para tus ritmos más rápidos.</p>
          <a class="boton boton--naranja" href="producto.html?id=vx">Comprar ${esc(destacado.nombre)} ${icono('derecha')}</a>
        </div>
        <div class="hero__imagen">${foto(img(destacado), { alt: `Par de zapatillas ${esc(destacado.nombre)} en rojo y naranja`, sizes: 'hero', prioridad: true })}</div>
      </div>
    </section>

    <section class="contenedor beneficios" aria-label="Beneficios de comprar en ATHLETIX">
      <ul class="beneficios__lista">
        <li class="beneficio"><span class="beneficio__icono">${icono('tienda')}</span><p><strong>Retiro gratis en tienda</strong><span>Quito y Guayaquil</span></p></li>
        <li class="beneficio"><span class="beneficio__icono">${icono('correo')}</span><p><strong>Te avisamos por correo</strong><span>Cuando tu pedido esté listo</span></p></li>
        <li class="beneficio"><span class="beneficio__icono">${icono('escudo')}</span><p><strong>Paga como prefieras</strong><span>Todas las tarjetas o efectivo al retirar</span></p></li>
        <li class="beneficio"><span class="beneficio__icono">${icono('estrella')}</span><p><strong>Opiniones reales</strong><span>Solo de clientes que compraron</span></p></li>
      </ul>
    </section>

    <section class="contenedor categorias" aria-labelledby="titulo-categorias">
      <h2 class="titulo-seccion" id="titulo-categorias">Compra por categoría</h2>
      <p class="subtitulo">Elige qué necesitas para entrenar hoy.</p>
      <div class="categorias__grilla">
        ${cats.map(([c, t, d, fotoCat, ver, altFoto]) => `
          <a class="tarjeta-categoria" href="productos.html?cat=${c}">
            ${foto(`img/productos/${fotoCat}-1.jpg`, { alt: altFoto, sizes: 'categoria' })}
            <div class="tarjeta-categoria__texto"><h3>${t}</h3><p>${d}</p><span class="enlace-flecha">${ver} ${icono('derecha')}</span></div>
          </a>`).join('')}
      </div>
    </section>
    ${seccionVistos(vistos)}`;
}
