// Configuración de Vite para los componentes de React (reseñas).
// `npm run build` y `npm run dev` la usan para compilar src/componentes en dist/js/min/resenas.min.js,
// que las páginas de la tienda cargan con un <script> normal.
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  define: { 'process.env.NODE_ENV': JSON.stringify('production') },
  publicDir: false,
  logLevel: 'warn',
  build: {
    outDir: 'dist/js/min',
    emptyOutDir: false,
    target: 'es2019',
    lib: {
      entry: 'src/componentes/index.jsx',
      name: 'ResenasReact',
      formats: ['iife'],
      fileName: () => 'resenas.min.js'
    }
  }
});
