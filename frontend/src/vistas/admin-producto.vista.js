/* ATHLETIX · Vista del formulario de producto del administrador: arma el HTML con los datos que le pasa controladores/admin.controlador.js */
'use strict';

function vistaAdminProducto({ nuevo, v, usaTalla, stockUnico, filasTalla, filaTalla, fotos, filaFoto }) {
  return `
    <div class="contenedor pagina">
      ${menuAdmin('productos')}
      <a class="boton boton--texto" href="admin-productos.html">${icono('izquierda')}Volver a productos</a>
      <h1 class="titulo-pagina">${nuevo ? 'Nuevo producto' : `Editar: ${esc(v.nombre)}`}</h1>
      <p class="subtitulo cabecera-pagina">Los campos con <span class="requerido">*</span> son obligatorios. Los cambios se guardan en la base de datos y se ven al instante en la tienda.</p>
      <form class="formulario panel" id="form-producto" novalidate style="max-width:56rem">
        <div class="alerta alerta-errores" tabindex="-1" role="alert" hidden></div>
        <div class="formulario__fila formulario__fila--doble">
          ${campo({ id: 'codigo', etiqueta: 'Código', ayuda: nuevo ? 'De 2 a 10 letras minúsculas o números, sin espacios. No se puede cambiar después.' : 'El código no se puede cambiar.', valor: v.id, max: 10, extra: nuevo ? 'autocomplete="off" autocapitalize="off"' : 'readonly' })}
          ${campo({ id: 'nombre', etiqueta: 'Nombre', valor: v.nombre, max: 80 })}
        </div>
        <div class="formulario__fila formulario__fila--doble">
          <div class="campo"><label for="categoria">Categoría <span class="requerido" aria-hidden="true">*</span></label><select id="categoria">${Object.entries(CATEGORIAS).map(([k, t]) => `<option value="${k}" ${k === v.categoria ? 'selected' : ''}>${t}</option>`).join('')}</select></div>
          ${campo({ id: 'precio', etiqueta: 'Precio (USD, sin IVA)', ayuda: 'Ejemplo: 129.50', valor: v.precio, max: 9, extra: 'inputmode="decimal"' })}
        </div>
        <div class="formulario__fila formulario__fila--doble">
          <div class="campo"><label for="publico">Género <span class="requerido" aria-hidden="true">*</span></label><select id="publico">${['Hombre', 'Mujer', 'Unisex'].map((x) => `<option ${x === (v.publico || 'Unisex') ? 'selected' : ''}>${x}</option>`).join('')}</select></div>
        </div>
        <div class="campo"><label for="descripcion">Descripción <span class="requerido" aria-hidden="true">*</span></label><p class="campo__ayuda" id="descripcion-ayuda">De 20 a 600 caracteres.</p>
          <textarea id="descripcion" rows="4" maxlength="600" aria-describedby="descripcion-ayuda descripcion-error">${esc(v.descripcion)}</textarea><p class="campo__error" id="descripcion-error" hidden>${icono('alerta')}<span></span></p></div>
        <div class="campo"><label for="caracteristicas">Características</label><p class="campo__ayuda" id="caracteristicas-ayuda">Una por línea.</p>
          <textarea id="caracteristicas" rows="3" aria-describedby="caracteristicas-ayuda">${esc((v.caracteristicas || []).join('\n'))}</textarea></div>
        <div class="campo"><label for="ficha">Ficha técnica</label><p class="campo__ayuda" id="ficha-ayuda">Una por línea con el formato «Dato: valor». Ejemplo: Peso: 250 g</p>
          <textarea id="ficha" rows="4" aria-describedby="ficha-ayuda ficha-error">${esc((v.ficha || []).map(([a, b]) => `${a}: ${b}`).join('\n'))}</textarea><p class="campo__error" id="ficha-error" hidden>${icono('alerta')}<span></span></p></div>
        <div class="formulario__fila formulario__fila--doble">
          ${campo({ id: 'etiqueta', etiqueta: 'Etiqueta', ayuda: 'Opcional, por ejemplo: Nuevo', valor: v.etiqueta || '', max: 20, opcional: true })}
          <div><p style="font-weight:700;margin-bottom:.5rem">Visibilidad</p><label class="opcion"><input type="checkbox" id="activo" ${v.activo !== false ? 'checked' : ''}> Mostrar en la tienda</label></div>
        </div>

        <fieldset class="panel panel--gris">
          <legend class="leyenda-panel">Stock</legend>
          <label class="opcion"><input type="checkbox" id="usa-talla" ${usaTalla ? 'checked' : ''}> El producto tiene tallas</label>
          <div id="stock-unico" ${usaTalla ? 'hidden' : ''}>${campo({ id: 'stock-u', etiqueta: 'Unidades disponibles', tipo: 'number', valor: stockUnico, max: 5, extra: 'min="0" max="99999" inputmode="numeric"' })}</div>
          <div id="stock-tallas" ${usaTalla ? '' : 'hidden'}>
            <ul class="lista-filas" id="lista-tallas">${filasTalla.map(([t, s]) => filaTalla(t, s)).join('')}</ul>
            <button class="boton boton--secundario boton--chico" type="button" id="agregar-talla">${icono('mas')}Agregar talla</button>
          </div>
        </fieldset>

        <fieldset class="panel panel--gris">
          <legend class="leyenda-panel">Fotos (hasta 6)</legend>
          <p class="texto-suave">Sube una foto horizontal (proporción 4:3) con fondo blanco (JPG, PNG o WEBP, máximo 3 MB) o escribe la dirección de una foto.</p>
          <ul class="lista-filas" id="lista-fotos">${fotos.map(([u, d]) => filaFoto(u, d)).join('')}</ul>
          <div class="campo"><label for="subir-foto">Subir foto nueva</label><input id="subir-foto" type="file" accept="image/jpeg,image/png,image/webp"></div>
          <p class="texto-suave" id="estado-foto" aria-live="polite"></p>
        </fieldset>

        <div class="botones-fila">
          <button class="boton boton--principal" type="submit">${icono('check')}${nuevo ? 'Crear producto' : 'Guardar cambios'}</button>
          <a class="boton boton--texto" href="admin-productos.html">Cancelar</a>
          ${nuevo ? '' : `<a class="boton boton--texto" href="producto.html?id=${encodeURIComponent(v.id)}">Ver en la tienda</a>`}
        </div>
      </form>
    </div>`;
}
