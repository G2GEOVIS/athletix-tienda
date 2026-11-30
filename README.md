# ATHLETIX · Tienda deportiva en línea

Tienda en línea de calzado, tecnología e implementos deportivos y equipo de entrenamiento. El cliente compra y retira su pedido en una tienda física.

- Tienda publicada: https://g2geovis.github.io/athletix-tienda/
- Frontend: HTML, CSS y JavaScript, con React en la sección de reseñas
- Backend: Node.js con Express, organizado con el patrón Modelo-Vista-Controlador (MVC)
- Bases de datos: Supabase (PostgreSQL) para clientes, productos, stock y pedidos, y MySQL (XAMPP) para las reseñas

## Estructura del proyecto

```
athletix-tienda/
├── frontend/                  Lo que ve el cliente
│   ├── plantilla.html         Encabezado y pie comunes; de aquí salen las 27 páginas
│   ├── publico/               Imágenes, fuentes, librerías y service worker (se copian tal cual)
│   ├── src/
│   │   ├── componentes/       React: Opiniones, FormularioResena, Estrellas, Iconos
│   │   ├── servicios/         supabase.js (consultas a Supabase) y resenas.js (fetch al backend)
│   │   ├── vistas/            Pantallas: tienda, cuenta, compra, admin, info
│   │   ├── utilidades/        validaciones.js y factura.js
│   │   ├── estilos/           estilos.css
│   │   ├── configuracion.js   Datos de conexión públicos
│   │   ├── datos.js           Datos fijos (países, tallas, catálogo de respaldo)
│   │   ├── nucleo.js          Estado de la tienda y funciones comunes
│   │   └── principal.js       Arranque: sesión, catálogo y qué pantalla mostrar
│   ├── .env.ejemplo
│   └── package.json
│
├── backend/                   API de reseñas con Express (MVC)
│   ├── src/
│   │   ├── configuracion/     entorno.js (.env), mysql.js, supabase.js
│   │   ├── modelos/           resena.modelo.js (MySQL), cliente.modelo.js y compra.modelo.js (Supabase)
│   │   ├── controladores/     resena.controlador.js
│   │   ├── rutas/             resena.rutas.js
│   │   ├── middlewares/       autenticacion.js, limitador.js, errores.js
│   │   └── app.js
│   ├── servidor.js
│   ├── .env.ejemplo
│   └── package.json
│
├── base-de-datos/
│   ├── postgresql/            Scripts de Supabase en orden (migraciones), modelo y función de correo
│   └── mysql/resenas.sql      Crea la base, la tabla de reseñas y el usuario de la aplicación
│
└── scripts/                   Construcción, prerender, fotos del catálogo y pruebas automáticas
```

## Cómo viaja una reseña (del frontend al backend)

1. El cliente escribe su reseña en el formulario (componente de React `FormularioResena`).
2. `servicios/resenas.js` la envía con `fetch` a `PUT /api/resenas/:codigo`, con el token de su sesión de Supabase.
3. **Ruta** (`resena.rutas.js`): aplica el límite de peticiones y el middleware que revisa la sesión.
4. **Controlador** (`resena.controlador.js`): valida las estrellas (1 a 5) y el comentario (10 a 500 caracteres).
5. **Modelos**:
   - `cliente.modelo.js` y `compra.modelo.js` preguntan a Supabase quién es el cliente y si compró el producto.
   - `resena.modelo.js` guarda la reseña en MySQL.
6. El controlador responde y React vuelve a dibujar la lista de opiniones (componente `Opiniones`).

## Requisitos

- [Node.js](https://nodejs.org/) 18 o superior
- [XAMPP](https://www.apachefriends.org/) con MySQL encendido

## Instalación y uso local

### 1. Base de reseñas en MySQL (XAMPP)

1. Abre XAMPP y enciende **MySQL**.
2. Entra a phpMyAdmin (http://localhost/phpmyadmin), abre la pestaña **SQL** y pega el contenido de `base-de-datos/mysql/resenas.sql`.
3. Antes de ejecutarlo, cambia `CambiaEstaClave` por la contraseña que quieras para el usuario `athletix_app`.

### 2. Backend

```bash
cd backend
cp .env.ejemplo .env        # en Windows: copy .env.ejemplo .env
npm install
npm run dev
```

En `backend/.env`, escribe en `DB_PASSWORD` la misma contraseña que pusiste en el script. Si todo está bien, la terminal muestra:

```
MySQL conectado (localhost:3306/athletix_resenas)
API de reseñas en http://localhost:3000/api
```

### 3. Frontend

En otra terminal:

```bash
cd frontend
cp .env.ejemplo .env        # deja API_RESENAS=http://localhost:3000
npm install
npm run dev
```

Abre http://localhost:5173. Cada vez que guardas un archivo de `frontend/src`, la tienda se vuelve a construir; solo tienes que recargar el navegador.

Si `frontend/.env` no tiene `API_RESENAS`, las reseñas se leen y guardan directamente en Supabase. Así funciona la tienda publicada en GitHub Pages, que no tiene un servidor Express.

## API de reseñas

| Método | Ruta | Sesión | Qué hace |
|---|---|---|---|
| GET | `/api/salud` | No | Comprueba que el servidor responde |
| GET | `/api/calificaciones` | No | Promedio y número de opiniones de cada producto |
| GET | `/api/resenas/producto/:codigo` | Opcional | Opiniones de un producto (con sesión marca cuál es tuya) |
| GET | `/api/resenas/mias` | Sí | Reseñas del cliente (para Mis pedidos) |
| PUT | `/api/resenas/:codigo` | Sí | Crea o edita la reseña del cliente (solo si compró el producto) |
| DELETE | `/api/resenas/:codigo` | Sí | Borra la reseña del cliente |

## Seguridad

- **Variables de entorno**: las contraseñas van en `.env`, que no se sube a GitHub (está en `.gitignore`). Al repositorio solo se suben los archivos `.env.ejemplo`.
- **Inyección SQL**: todas las consultas a MySQL usan parámetros (`?`).
- **Sesión**: el backend valida el token del cliente con Supabase antes de guardar o borrar, y nunca usa la clave secreta de Supabase.
- **Validación**: el frontend y el backend revisan las estrellas, el comentario y el código del producto.
- **CORS**: la API solo acepta peticiones de la dirección del frontend (`FRONTEND_URL`).
- **Helmet**: agrega cabeceras HTTP de seguridad.
- **Límite de peticiones**: 300 cada 15 minutos por IP, y 20 escrituras de reseñas.
- **Errores controlados**: el cliente recibe un mensaje claro, sin detalles internos del servidor.
- **Usuario de MySQL**: la aplicación usa `athletix_app`, que solo puede leer y escribir la tabla de reseñas, nunca `root`.
- En Supabase, las contraseñas de los clientes se guardan cifradas (bcrypt) y las reglas por fila (RLS) hacen que cada cliente vea solo sus datos.

## Publicación

Al subir cambios a `main`, la acción **Publicar la tienda** (`.github/workflows/publicar.yml`) hace dos cosas:

1. Construye `frontend/dist`: código minificado, 27 páginas y contenido previo para que la tienda cargue rápido.
2. Lo publica en GitHub Pages.

Para construir a mano, ejecuta `npm run build` dentro de `frontend`.
