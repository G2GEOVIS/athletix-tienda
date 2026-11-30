// Configuración de Vite para los componentes de React (reseñas)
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
