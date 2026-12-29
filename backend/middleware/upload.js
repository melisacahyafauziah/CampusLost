const multer = require('multer');

const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
]);

const MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024; // 5 MB

// WAJIB memoryStorage: filesystem Vercel bersifat read-only.
const storage = multer.memoryStorage();

const imageUpload = multer({
  storage,
  limits: {
    fileSize: MAX_FILE_SIZE_BYTES,
    files: 1,
  },
  fileFilter: (_req, file, cb) => {
    if (!ALLOWED_MIME_TYPES.has((file.mimetype || '').toLowerCase())) {
      const err = new Error('Format foto harus JPG, PNG, atau WebP.');
      err.statusCode = 400;
      return cb(err, false);
    }
    return cb(null, true);
  },
});

function optionalImageUpload(req, res, next) {
  const contentType = (req.headers['content-type'] || '').toLowerCase();
  if (!contentType.includes('multipart/form-data')) {
    return next();
  }
  return imageUpload.single('image')(req, res, (err) => {
    if (err) {
      if (err instanceof multer.MulterError) {
        if (err.code === 'LIMIT_FILE_SIZE') {
          return res.status(400).json({
            error: 'Ukuran foto maksimal 5 MB.',
          });
        }
        return res.status(400).json({
          error: 'Gagal membaca lampiran foto.',
        });
      }
      return res.status(err.statusCode || 400).json({
        error: err.message || 'Berkas foto tidak valid.',
      });
    }
    return next();
  });
}

module.exports = {
  imageUpload,
  optionalImageUpload,
  MAX_FILE_SIZE_BYTES,
};
