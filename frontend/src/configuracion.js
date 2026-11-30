/* ATHLETIX · Configuración de servicios externos (API_RESENAS sale de frontend/.env al construir) */
'use strict';

const CONFIG = {
  supabase: {
    url: 'https://baisrbbblgwaghqnhsow.supabase.co',
    clave: 'sb_publishable_-VYGAp0knzI8pj_CuJAQHQ_YWE1MT8U'
  },
  // Servidor Express de las reseñas (backend/)
  apiResenas: process.env.API_RESENAS,
  emailjs: {
    servicio: 'service_n3b8qkn',
    plantillaCliente: 'template_xgi77wu',  // correo al cliente
    plantillaNuevoPedido: 'template_mjzl46j',
    clavePublica: 'byyIpSC8iBjJs4sU3'
  },
  iva: 0.15,
  tiempoEsperaMs: 15000
};

/* Se guarda el fragmento de la URL antes de que Supabase lo procese (enlaces de confirmación de correo y de recuperación de contraseña) */
window.HASH_INICIAL = location.hash;
