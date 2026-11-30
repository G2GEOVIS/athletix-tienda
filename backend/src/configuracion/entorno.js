// Lee las variables del archivo .env y avisa si falta alguna obligatoria
import 'dotenv/config';

const obligatorias = ['DB_HOST', 'DB_USER', 'DB_NAME', 'SUPABASE_URL', 'SUPABASE_CLAVE_PUBLICA'];
const faltan = obligatorias.filter((nombre) => !process.env[nombre]);
if (faltan.length) {
  console.error(`Faltan variables en el archivo .env: ${faltan.join(', ')}. Copia .env.ejemplo como .env y complétalo.`);
  process.exit(1);
}

export const entorno = {
  puerto: Number(process.env.PORT) || 3000,
  frontendUrl: (process.env.FRONTEND_URL || 'http://localhost:5173').split(',').map((u) => u.trim()),
  db: {
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME
  },
  supabase: {
    url: process.env.SUPABASE_URL.replace(/\/+$/, ''),
    clave: process.env.SUPABASE_CLAVE_PUBLICA
  }
};
