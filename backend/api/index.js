require('dotenv').config();

const express = require('express');
const cors = require('cors');
const { isDbConfigured, query } = require('../config/db');
const { isCloudinaryConfigured } = require('../config/cloudinary');
const { errorHandler, notFoundHandler } = require('../middleware/errorHandler');

const authRoutes = require('../routes/auth');
const reportRoutes = require('../routes/reports');
const appointmentRoutes = require('../routes/appointments');
const adminRoutes = require('../routes/admin');

const app = express();

// Header keamanan dasar
app.disable('x-powered-by');
app.use((_req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  next();
});

// Konfigurasi CORS untuk Flutter Web & Mobile
const rawOrigins = (process.env.CORS_ORIGINS || '*').trim();
const allowedOrigins = rawOrigins
  .split(',')
  .map((item) => item.trim())
  .filter(Boolean);

app.use(
  cors({
    origin(origin, callback) {
      // Request dari aplikasi mobile (Android/iOS) / curl tidak membawa header Origin.
      if (!origin || allowedOrigins.includes('*') || allowedOrigins.includes(origin)) {
        return callback(null, true);
      }
      const corsErr = new Error('Origin tidak diizinkan oleh kebijakan CORS.');
      corsErr.statusCode = 403;
      return callback(corsErr);
    },
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: false,
    maxAge: 86400,
  })
);

app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true, limit: '1mb' }));

app.get('/', (_req, res) => {
  res.json({
    service: 'CampusLost API',
    status: 'ok',
    docs: '/api/health',
  });
});

app.get('/api/health', async (req, res) => {
  const payload = {
    status: 'ok',
    service: 'CampusLost API',
    timestamp: new Date().toISOString(),
    db_configured: isDbConfigured(),
    cloudinary_configured: isCloudinaryConfigured(),
    jwt_configured: Boolean(process.env.JWT_SECRET),
  };

  if (req.query.check_db === '1') {
    try {
      await query('SELECT 1 AS ok');
      payload.db_connected = true;
    } catch (err) {
      payload.db_connected = false;
      payload.db_error = err.code || err.message;
      return res.status(503).json(payload);
    }
  }

  return res.json(payload);
});

app.use('/api/auth', authRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/appointments', appointmentRoutes);
app.use('/api/admin', adminRoutes);

app.use(notFoundHandler);
app.use(errorHandler);

// Hanya jalankan HTTP listener saat berjalan lokal (bukan di Vercel Serverless).
if (require.main === module && !process.env.VERCEL) {
  const port = Number(process.env.PORT) || 3000;
  app.listen(port, () => {
    console.log(`CampusLost API berjalan di http://localhost:${port}`);
  });
}

module.exports = app;
