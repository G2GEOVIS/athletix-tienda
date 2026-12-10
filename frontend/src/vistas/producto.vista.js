/* ATHLETIX · Vista del detalle del producto: arma el HTML con los datos que le pasa controladores/producto.controlador.js */
'use strict';

function vistaProducto({ p, tieneTallas, sinStock, vistos = [] }) {
  return `
    <div class="contenedor pagina">
      <div class="migas">
        <button class="boton-volver" type="button" id="volver">${icono('izquierda')}Volver</button>
        <nav aria-label="Ruta de navegación"><ol>
          <li><a href="index.html">Inicio</a></li>
          <li><a href="productos.html?cat=${p.categoria}">${CATEGORIAS[p.categoria]}</a></li>
          <li><span aria-current="page">${esc(p.nombre)}</span></li>
        </ol></nav>
      </div>

      <div class="detalle">
        <section class="galeria" aria-label="Fotos del producto">
          <div class="galeria__principal">
            ${foto(img(p, 1), { id: 'foto-principal', alt: `${esc(p.nombre)}, ${p.vistas[0]}`, sizes: 'principal', prioridad: true })}
            <button class="galeria__flecha galeria__flecha--anterior" type="button" data-paso="-1" aria-label="Foto anterior">${icono('chevronIzq')}</button>
            <button class="galeria__flecha galeria__flecha--siguiente" type="button" data-paso="1" aria-label="Foto siguiente">${icono('chevronDer')}</button>
          </div>
          <ul class="galeria__miniaturas">
            ${p.vistas.map((_, i) => i + 1).map((v) => `<li><button class="galeria__miniatura" type="button" data-vista="${v}" aria-label="Ver ${p.vistas[v - 1]}" ${v === 1 ? 'aria-current="true"' : ''}>${foto(img(p, v), { sizes: 98 })}</button></li>`).join('')}
          </ul>
        </section>

        <section class="compra" aria-labelledby="nombre-producto">
          <div class="compra__encabezado">
            <span class="etiqueta-categoria">${etiquetaCategoria(p)}</span>
            ${p.etiqueta ? `<span class="etiqueta">${p.etiqueta}</span>` : ''}
          </div>
          <h1 id="nombre-producto">${esc(p.nombre)}</h1>
          <div id="calificacion-producto">${calificacionHtml(p)}</div>
          <div class="compra__precio"><p class="precio">${dinero(precioFinal(p))}</p><p class="texto-suave">IVA incluido · Es el precio final que pagas · Retiro gratis</p></div>
          <hr class="separador">

          <form id="form-compra" novalidate>
            ${tieneTallas ? `
            <fieldset class="tallas" id="grupo-tallas" aria-describedby="error-talla talla-elegida">
              <div class="tallas__encabezado">
                <legend>Selecciona tu talla (EU)</legend>
                <button class="boton-icono" type="button" id="guia-tallas">${icono('regla')}Guía de tallas</button>
              </div>
              <div class="tallas__lista">
                ${p.tallas.map((t) => { const s = stockDe(p, t); return `<label class="talla ${s <= 0 ? 'talla--agotada' : ''}"><input type="radio" name="talla" value="${t}" ${s <= 0 ? 'disabled' : ''}><span>${t}${s <= 0 ? '<span class="solo-lector"> (agotada)</span>' : ''}</span></label>`; }).join('')}
              </div>
              <p class="texto-suave" id="talla-elegida" style="margin-top:.5rem" aria-live="polite">Elegida: ninguna</p>
              <p class="campo__error" id="error-talla" hidden>${icono('alerta')}<span>Selecciona una talla para agregar el calzado al carrito.</span></p>
            </fieldset>` : ''}

            <div style="margin-top:1.25rem">
              <p style="font-weight:700;margin-bottom:.5rem" id="etiqueta-cantidad">Cantidad</p>
              <div class="fila-cantidad">
                <div class="cantidad" role="group" aria-labelledby="etiqueta-cantidad">
                  <button type="button" data-cambio="-1" aria-label="Quitar una unidad" disabled>${icono('menos')}</button>
                  <output id="cantidad" aria-live="polite">1</output>
                  <button type="button" data-cambio="1" aria-label="Agregar una unidad">${icono('mas')}</button>
                </div>
                <button class="boton-enlace" type="button" id="llevar-todo" hidden>Llevar todo</button>
                <span class="texto-suave" id="limite-cantidad" aria-live="polite">Elige tu talla para ver cuántas unidades hay</span>
                <span class="por-tienda" id="por-tienda" hidden></span>
              </div>
            </div>

            ${sinStock ? `<p class="alerta" style="margin-top:1.25rem">${icono('info')}<span>Este producto está agotado por ahora.</span></p>` : ''}
            <button class="boton boton--principal boton--bloque" type="submit" style="margin-top:1.25rem" ${sinStock ? 'disabled' : ''}>${icono('carrito')}Agregar al carrito</button>
            ${botonFavorito(p, 'boton boton--secundario boton--bloque boton-favorito--texto', true)}
          </form>

          <ul class="lista-iconos">
            <li>${icono('tienda')}Retiro gratis en tienda, listo de 1 a 3 horas</li>
            <li>${icono('correo')}Te avisamos por correo cuando esté listo</li>
            <li>${icono('escudo')}Paga con cualquier tarjeta o en efectivo al retirar</li>
          </ul>
        </section>
      </div>

      <section class="pestanas" aria-label="Información del producto">
        <div class="pestanas__lista" role="tablist" aria-label="Información del producto">
          <button class="pestanas__boton" role="tab" id="pestana-desc" aria-controls="panel-desc" aria-selected="true">Descripción</button>
          <button class="pestanas__boton" role="tab" id="pestana-ficha" aria-controls="panel-ficha" aria-selected="false" tabindex="-1">Ficha técnica</button>
          <button class="pestanas__boton" role="tab" id="pestana-opin" aria-controls="panel-opin" aria-selected="false" tabindex="-1">Opiniones de clientes</button>
        </div>
        <div class="pestanas__panel" role="tabpanel" id="panel-desc" aria-labelledby="pestana-desc" tabindex="0">
          <p>${esc(p.descripcion)}</p>
          <h2>Características principales</h2>
          <ul class="lista-check">${p.caracteristicas.map((c) => `<li>${icono('check')}${esc(c)}</li>`).join('')}</ul>
        </div>
        <div class="pestanas__panel" role="tabpanel" id="panel-ficha" aria-labelledby="pestana-ficha" tabindex="0" hidden>
          <dl class="ficha">${p.ficha.map(([k, v]) => `<div><dt>${esc(k)}</dt><dd>${esc(v)}</dd></div>`).join('')}</dl>
        </div>
        <div class="pestanas__panel" role="tabpanel" id="panel-opin" aria-labelledby="pestana-opin" tabindex="0" hidden>
          <div id="zona-resenas"><p class="texto-suave">Cargando opiniones…</p></div>
        </div>
      </section>
    </div>
    ${seccionVistos(vistos)}`;
}
