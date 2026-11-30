// Lee las variables del archivo .env y avisa si falta alguna obligatoria
import 'dotenv/config';

// MySQL se configura con DATABASE_URL (la crea Vercel al conectar la base) o con DB_HOST, DB_USER y DB_NAME
const obligatorias = process.env.DATABASE_URL ? [] : ['DB_HOST', 'DB_USER', 'DB_NAME'];

// Valores públicos por defecto (los mismos de frontend/src/configuracion.js): la clave publishable de Supabase
// no es secreta, solo permite lo que autorizan las reglas de seguridad (RLS) de la base
const SUPABASE_URL = 'https://baisrbbblgwaghqnhsow.supabase.co';
const SUPABASE_CLAVE_PUBLICA = 'sb_publishable_-VYGAp0knzI8pj_CuJAQHQ_YWE1MT8U';
const FRONTEND_URL = 'https://g2geovis.github.io,http://localhost:5173';
const faltan = obligatorias.filter((nombre) => !process.env[nombre]);
if (faltan.length) {
  console.error(`Faltan variables en el archivo .env: ${faltan.join(', ')}. Copia .env.ejemplo como .env y complétalo.`);
  throw new Error(`Faltan variables de entorno: ${faltan.join(', ')}`);
}

export const entorno = {
  puerto: Number(process.env.PORT) || 3000,
  frontendUrl: (process.env.FRONTEND_URL || FRONTEND_URL).split(',').map((u) => u.trim().replace(/\/+$/, '')),
  db: process.env.DATABASE_URL
    ? { uri: process.env.DATABASE_URL }
    : {
        host: process.env.DB_HOST,
        port: Number(process.env.DB_PORT) || 3306,
        user: process.env.DB_USER,
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME
      },
  // Las bases MySQL en la nube exigen conexión cifrada (SSL); XAMPP en local no
  dbSsl: process.env.DB_SSL === 'true' || /tidbcloud|ssl/i.test(process.env.DATABASE_URL || process.env.DB_HOST || ''),
  supabase: {
    url: (process.env.SUPABASE_URL || SUPABASE_URL).replace(/\/+$/, ''),
    clave: process.env.SUPABASE_CLAVE_PUBLICA || SUPABASE_CLAVE_PUBLICA
  }
};
