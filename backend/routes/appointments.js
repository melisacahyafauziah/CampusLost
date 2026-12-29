const express = require('express');
const { query } = require('../config/db');
const { validateAppointmentPayload } = require('../utils/validators');

const router = express.Router();

// POST /api/appointments — Pengguna umum mengajukan jadwal ketemuan untuk barang berstatus 'ditemukan'
router.post('/', async (req, res, next) => {
  try {
    const { errors, data } = validateAppointmentPayload(req.body || {});
    if (errors.length > 0) {
      return res.status(400).json({
        error: errors[0],
        details: errors,
      });
    }

    const reportRows = await query(
      `SELECT id, report_code, item_name, status, is_published
       FROM reports
       WHERE id = ?
       LIMIT 1`,
      [data.report_id]
    );

    if (reportRows.length === 0 || reportRows[0].is_published !== 1) {
      return res.status(404).json({
        error: 'Barang temuan tidak ditemukan atau belum dipublikasikan.',
      });
    }

    if (reportRows[0].status !== 'ditemukan') {
      return res.status(400).json({
        error: 'Jadwal ketemuan hanya dapat diajukan untuk barang berstatus Ditemukan.',
      });
    }

    const result = await query(
      `INSERT INTO appointments
         (report_id, requester_alias, private_contact, scheduled_date, scheduled_time, notes, status)
       VALUES (?, ?, ?, ?, ?, ?, 'menunggu')`,
      [
        data.report_id,
        data.requester_alias,
        data.private_contact,
        data.scheduled_date,
        data.scheduled_time,
        data.notes,
      ]
    );

    // Jangan mengembalikan private_contact pada respons publik.
    return res.status(201).json({
      message:
        'Permintaan jadwal ketemuan terkirim. Admin akan menghubungi kontak privat Anda untuk konfirmasi tatap muka.',
      data: {
        id: result.insertId,
        report_id: data.report_id,
        report_code: reportRows[0].report_code,
        item_name: reportRows[0].item_name,
        scheduled_date: data.scheduled_date,
        scheduled_time: data.scheduled_time.slice(0, 5),
        status: 'menunggu',
      },
    });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
