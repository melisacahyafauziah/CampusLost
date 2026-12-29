function notFoundHandler(req, res) {
  return res.status(404).json({
    error: `Endpoint ${req.method} ${req.originalUrl} tidak ditemukan.`,
  });
}

function errorHandler(err, _req, res, _next) {
  if (res.headersSent) {
    return;
  }

  // Jangan tampilkan detail sensitif stack trace / kredensial DB di respons produksi.
  const statusCode = Number(err.statusCode) || 500;
  let message = err.message || 'Terjadi kesalahan pada server.';

  if (err.code === 'ER_DUP_ENTRY') {
    return res.status(409).json({
      error: 'Data duplikat terdeteksi. Silakan periksa kembali.',
    });
  }

  if (err.code === 'ER_ROW_IS_REFERENCED_2' || err.code === 'ER_ROW_IS_REFERENCED') {
    return res.status(409).json({
      error: 'Laporan ini masih memiliki riwayat serah terima sehingga tidak dapat dihapus.',
    });
  }

  if (err.code === 'ER_NO_REFERENCED_ROW_2' || err.code === 'ER_NO_REFERENCED_ROW') {
    return res.status(400).json({
      error: 'Referensi data terkait tidak ditemukan.',
    });
  }

  if (statusCode === 500) {
    console.error('[CampusLost API Error]', {
      code: err.code,
      message: err.message,
    });
    if (process.env.NODE_ENV === 'production') {
      message = 'Terjadi gangguan pada layanan server. Silakan coba beberapa saat lagi.';
    }
  }

  return res.status(statusCode).json({ error: message });
}

module.exports = {
  notFoundHandler,
  errorHandler,
};
