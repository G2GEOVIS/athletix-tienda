/* ATHLETIX · Configuración de servicios externos
   Los valores process.env.* salen de frontend/.env al construir (ver .env.ejemplo); si no hay .env se usan los de aquí.
   Las claves de este archivo son PÚBLICAS por diseño:
   - La clave "publishable" de Supabase solo permite lo que autorizan las reglas de seguridad (RLS) de la base.
   - La "Public Key" de EmailJS solo permite enviar con las plantillas creadas en tu cuenta. */
'use strict';

const CONFIG = {
  supabase: {
    url: process.env.SUPABASE_URL || 'https://baisrbbblgwaghqnhsow.supabase.co',
    clave: process.env.SUPABASE_CLAVE_PUBLICA || 'sb_publishable_-VYGAp0knzI8pj_CuJAQHQ_YWE1MT8U'
  },
  // Servidor Express de las reseñas (backend/). Vacío: las reseñas se leen y guardan directo en Supabase.
  apiResenas: process.env.API_RESENAS,
  emailjs: {
    servicio: 'service_n3b8qkn',
    plantillaCliente: 'template_xgi77wu',     // correo al cliente: compra confirmada y pedido listo
    plantillaNuevoPedido: 'template_mjzl46j',
    clavePublica: 'byyIpSC8iBjJs4sU3'
  },
  iva: 0.15,
  tiempoEsperaMs: 15000
};

/* Se guarda el fragmento de la URL antes de que Supabase lo procese
   (enlaces de confirmación de correo y de recuperación de contraseña) */
window.HASH_INICIAL = location.hash;
