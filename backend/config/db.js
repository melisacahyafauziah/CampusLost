const mysql = require('mysql2/promise');

let pool;

function isDbConfigured() {
  return Boolean(
    process.env.DB_HOST &&
      process.env.DB_USER &&
      process.env.DB_PASSWORD &&
      process.env.DB_NAME
  );
}

function getPool() {
  if (!pool) {
    if (!isDbConfigured()) {
      const err = new Error(
        'Konfigurasi database TiDB Cloud belum lengkap (DB_HOST, DB_USER, DB_PASSWORD, DB_NAME).'
      );
      err.statusCode = 503;
      throw err;
    }

    pool = mysql.createPool({
      host: process.env.DB_HOST,
      port: Number(process.env.DB_PORT) || 4000,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      database: process.env.DB_NAME,
      waitForConnections: true,
      connectionLimit: 5,
      queueLimit: 0,
      enableKeepAlive: true,
      keepAliveInitialDelay: 0,
      connectTimeout: 10000,
      ssl: {
        minVersion: 'TLSv1.2',
        rejectUnauthorized: true,
      },
      timezone: 'Z',
    });
  }

  return pool;
}

async function query(sql, params = []) {
  const db = getPool();
  const [rows] = await db.execute(sql, params);
  return rows;
}

module.exports = {
  getPool,
  query,
  isDbConfigured,
};
