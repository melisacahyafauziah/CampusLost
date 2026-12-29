const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { query } = require('../config/db');
const { authenticateAdmin } = require('../middleware/auth');
const { cleanText } = require('../utils/validators');

const router = express.Router();

// POST /api/auth/login — Khusus Admin
router.post('/login', async (req, res, next) => {
  try {
    const jwtSecret = process.env.JWT_SECRET;
    if (!jwtSecret) {
      return res.status(503).json({
        error: 'Konfigurasi JWT_SECRET belum tersedia di server.',
      });
    }

    const username = cleanText(req.body?.username, 60);
    const password = typeof req.body?.password === 'string' ? req.body.password : '';

    if (!username || !password) {
      return res.status(400).json({
        error: 'Username dan password wajib diisi.',
      });
    }

    const rows = await query(
      `SELECT id, username, password_hash, full_name, created_at
       FROM admins
       WHERE username = ?
       LIMIT 1`,
      [username]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        error: 'Username atau password tidak sesuai.',
      });
    }

    const admin = rows[0];
    const isMatch = await bcrypt.compare(password, admin.password_hash);
    if (!isMatch) {
      return res.status(401).json({
        error: 'Username atau password tidak sesuai.',
      });
    }

    const expiresIn = process.env.JWT_EXPIRES_IN || '12h';
    const token = jwt.sign(
      {
        sub: String(admin.id),
        username: admin.username,
        full_name: admin.full_name,
        role: 'admin',
      },
      jwtSecret,
      { expiresIn }
    );

    return res.json({
      token,
      expires_in: expiresIn,
      admin: {
        id: admin.id,
        username: admin.username,
        full_name: admin.full_name,
      },
    });
  } catch (err) {
    return next(err);
  }
});

// GET /api/auth/me — Validasi sesi JWT Admin
router.get('/me', authenticateAdmin, async (req, res, next) => {
  try {
    const rows = await query(
      `SELECT id, username, full_name, created_at
       FROM admins
       WHERE id = ?
       LIMIT 1`,
      [req.admin.id]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        error: 'Akun Admin tidak ditemukan.',
      });
    }

    return res.json({
      admin: rows[0],
    });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
