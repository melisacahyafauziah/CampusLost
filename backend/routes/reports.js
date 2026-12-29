const express = require('express');
const { query } = require('../config/db');
const { uploadBufferToCloudinary } = require('../config/cloudinary');
const { optionalImageUpload } = require('../middleware/upload');
const {
  formatDateOnly,
  formatDateTimeIso,
  generateReportCode,
  parsePositiveInt,
  validateReportPayload,
} = require('../utils/validators');

const router = express.Router();

// Proyeksi kolom PUBLIK — private_contact DILARANG keras muncul di endpoint publik.
const PUBLIC_REPORT_COLUMNS = `
  id,
  report_code,
  type,
  item_name,
  description,
  location,
  event_date,
  image_url,
  status,
  created_at,
  updated_at
`;

function serializePublicReport(row) {
  return {
    id: row.id,
    report_code: row.report_code,
    type: row.type,
    item_name: row.item_name,
    description: row.description,
    location: row.location,
    event_date: formatDateOnly(row.event_date),
    image_url: row.image_url || null,
    status: row.status,
    created_at: formatDateTimeIso(row.created_at),
    updated_at: formatDateTimeIso(row.updated_at),
  };
}

// GET /api/reports — Daftar publik pengumuman barang hilang & temuan (sudah dimoderasi)
router.get('/', async (_req, res, next) => {
  try {
    const rows = await query(
      `SELECT ${PUBLIC_REPORT_COLUMNS}
       FROM reports
       WHERE is_published = 1
         AND status <> 'ditutup'
       ORDER BY created_at DESC, id DESC
       LIMIT 100`
    );

    return res.json({
      data: rows.map(serializePublicReport),
      total: rows.length,
    });
  } catch (err) {
    return next(err);
  }
});

// GET /api/reports/:id — Detail publik satu laporan (tanpa private_contact)
router.get('/:id', async (req, res, next) => {
  try {
    const reportId = parsePositiveInt(req.params.id);
    if (!reportId) {
      return res.status(400).json({ error: 'ID laporan tidak valid.' });
    }

    const rows = await query(
      `SELECT ${PUBLIC_REPORT_COLUMNS}
       FROM reports
       WHERE id = ?
         AND is_published = 1
         AND status <> 'ditutup'
       LIMIT 1`,
      [reportId]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        error: 'Laporan barang tidak ditemukan atau belum dipublikasikan.',
      });
    }

    return res.json({
      data: serializePublicReport(rows[0]),
    });
  } catch (err) {
    return next(err);
  }
});

// POST /api/reports — Laporan kehilangan anonim dari pengguna umum (Kontak Aman)
router.post('/', optionalImageUpload, async (req, res, next) => {
  try {
    const { errors, data } = validateReportPayload(req.body || {}, {
      isAdmin: false,
      isUpdate: false,
    });

    if (errors.length > 0) {
      return res.status(400).json({
        error: errors[0],
        details: errors,
      });
    }

    let imageUrl = null;
    if (req.file && req.file.buffer) {
      const uploadResult = await uploadBufferToCloudinary(req.file.buffer);
      imageUrl = uploadResult.secure_url;
    }

    const reportCode = generateReportCode('lost');

    // Selalu masuk antrean moderasi Admin (is_published = 0), status = 'hilang'.
    await query(
      `INSERT INTO reports
         (report_code, type, item_name, description, location, event_date, image_url, status, private_contact, is_published)
       VALUES (?, 'lost', ?, ?, ?, ?, ?, 'hilang', ?, 0)`,
      [
        reportCode,
        data.item_name,
        data.description,
        data.location,
        data.event_date,
        imageUrl,
        data.private_contact,
      ]
    );

    // Jangan mengembalikan private_contact pada respons publik.
    return res.status(201).json({
      message:
        'Laporan kehilangan berhasil dikirim secara aman dan sedang menunggu moderasi Admin.',
      report_code: reportCode,
      moderation_status: 'menunggu_moderasi',
    });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
module.exports.serializePublicReport = serializePublicReport;
