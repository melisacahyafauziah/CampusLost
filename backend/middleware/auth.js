const jwt = require('jsonwebtoken');

function authenticateAdmin(req, res, next) {
  const jwtSecret = process.env.JWT_SECRET;
  if (!jwtSecret) {
    return res.status(503).json({
      error: 'Konfigurasi JWT_SECRET belum tersedia di server.',
    });
  }

  const authHeader = req.headers.authorization || '';
  if (!authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      error: 'Akses ditolak. Token autentikasi Admin wajib disertakan.',
    });
  }

  const token = authHeader.slice(7).trim();
  if (!token) {
    return res.status(401).json({
      error: 'Token autentikasi kosong.',
    });
  }

  try {
    const payload = jwt.verify(token, jwtSecret);
    if (payload.role !== 'admin' || !payload.sub) {
      return res.status(403).json({
        error: 'Token tidak memiliki hak akses Admin.',
      });
    }

    req.admin = {
      id: Number(payload.sub),
      username: payload.username,
      full_name: payload.full_name,
    };
    return next();
  } catch (err) {
    if (err.name === 'TokenExpiredError') {
      return res.status(401).json({
        error: 'Sesi Admin telah berakhir. Silakan masuk kembali.',
      });
    }
    return res.status(401).json({
      error: 'Token autentikasi tidak valid.',
    });
  }
}

module.exports = { authenticateAdmin };
