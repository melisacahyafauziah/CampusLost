const express = require('express');
const { getPool, query } = require('../config/db');
const { uploadBufferToCloudinary } = require('../config/cloudinary');
const { authenticateAdmin } = require('../middleware/auth');
const { optionalImageUpload } = require('../middleware/upload');
const {
  APPOINTMENT_STATUSES,
  REPORT_STATUSES,
  formatDateOnly,
  formatDateTimeIso,
  generateReportCode,
  parseBooleanFlag,
  parsePositiveInt,
  validateHandoverPayload,
  validateReportPayload,
} = require('../utils/validators');

const router = express.Router();

// Semua endpoint /api/admin/* wajib dilindungi JWT Admin.
router.use(authenticateAdmin);

function serializeAdminReport(row) {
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
    private_contact: row.private_contact || null,
    is_published: Boolean(row.is_published),
    created_at: formatDateTimeIso(row.created_at),
    updated_at: formatDateTimeIso(row.updated_at),
  };
}

function serializeAppointment(row) {
  return {
    id: row.id,
    report_id: row.report_id,
    report_code: row.report_code,
    item_name: row.item_name,
    report_status: row.report_status,
    requester_alias: row.requester_alias,
    private_contact: row.private_contact,
    scheduled_date: formatDateOnly(row.scheduled_date),
    scheduled_time: row.scheduled_time ? String(row.scheduled_time).slice(0, 5) : '',
    notes: row.notes || null,
    status: row.status,
    created_at: formatDateTimeIso(row.created_at),
  };
}

function serializeHandover(row) {
  return {
    id: row.id,
    report_id: row.report_id,
    report_code: row.report_code,
    item_name: row.item_name,
    finder_name: row.finder_name,
    receiver_name: row.receiver_name,
    admin_id: row.admin_id,
    admin_name: row.admin_name,
    handover_date: formatDateTimeIso(row.handover_date),
    notes: row.notes || null,
  };
}

// GET /api/admin/stats — Ringkasan metrik dashboard Admin
router.get('/stats', async (_req, res, next) => {
  try {
    const [reportStats] = await query(
      `SELECT
         COUNT(*) AS total_reports,
         SUM(CASE WHEN is_published = 0 AND status <> 'ditutup' THEN 1 ELSE 0 END) AS pending_moderation,
         SUM(CASE WHEN status = 'ditemukan' THEN 1 ELSE 0 END) AS found_active,
         SUM(CASE WHEN status = 'hilang' THEN 1 ELSE 0 END) AS lost_active,
         SUM(CASE WHEN status = 'diproses' THEN 1 ELSE 0 END) AS in_process,
         SUM(CASE WHEN status = 'dikembalikan' THEN 1 ELSE 0 END) AS returned_count
       FROM reports`
    );

    const [appointmentStats] = await query(
      `SELECT COUNT(*) AS pending_appointments
       FROM appointments
       WHERE status = 'menunggu'`
    );

    const [handoverStats] = await query(
      `SELECT COUNT(*) AS handover_count
       FROM handover_records`
    );

    return res.json({
      data: {
        total_reports: Number(reportStats?.total_reports || 0),
        pending_moderation: Number(reportStats?.pending_moderation || 0),
        found_active: Number(reportStats?.found_active || 0),
        lost_active: Number(reportStats?.lost_active || 0),
        in_process: Number(reportStats?.in_process || 0),
        returned_count: Number(reportStats?.returned_count || 0),
        pending_appointments: Number(appointmentStats?.pending_appointments || 0),
        handover_count: Number(handoverStats?.handover_count || 0),
      },
    });
  } catch (err) {
    return next(err);
  }
});

// GET /api/admin/reports — Semua laporan (termasuk belum dipublikasikan & private_contact)
router.get('/reports', async (_req, res, next) => {
  try {
    const rows = await query(
      `SELECT
         id, report_code, type, item_name, description, location,
         event_date, image_url, status, private_contact, is_published,
         created_at, updated_at
       FROM reports
       ORDER BY is_published ASC, created_at DESC, id DESC
       LIMIT 200`
    );

    return res.json({
      data: rows.map(serializeAdminReport),
      total: rows.length,
    });
  } catch (err) {
    return next(err);
  }
});

// POST /api/admin/reports — Tambah barang temuan/hilang oleh Admin
router.post('/reports', optionalImageUpload, async (req, res, next) => {
  try {
    const { errors, data } = validateReportPayload(req.body || {}, {
      isAdmin: true,
      isUpdate: false,
    });

    if (errors.length > 0) {
      return res.status(400).json({ error: errors[0], details: errors });
    }

    let imageUrl = data.image_url || null;
    if (req.file && req.file.buffer) {
      const uploadResult = await uploadBufferToCloudinary(req.file.buffer);
      imageUrl = uploadResult.secure_url;
    }

    const type = data.type || 'found';
    const status = data.status || (type === 'found' ? 'ditemukan' : 'hilang');
    const isPublished = data.is_published !== undefined ? data.is_published : 1;
    const reportCode = generateReportCode(type);

    const result = await query(
      `INSERT INTO reports
         (report_code, type, item_name, description, location, event_date, image_url, status, private_contact, is_published)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        reportCode,
        type,
        data.item_name,
        data.description,
        data.location,
        data.event_date,
        imageUrl,
        status,
        data.private_contact || null,
        isPublished,
      ]
    );

    const [created] = await query(
      `SELECT
         id, report_code, type, item_name, description, location,
         event_date, image_url, status, private_contact, is_published,
         created_at, updated_at
       FROM reports WHERE id = ? LIMIT 1`,
      [result.insertId]
    );

    return res.status(201).json({
      message: 'Data barang berhasil ditambahkan.',
      data: serializeAdminReport(created),
    });
  } catch (err) {
    return next(err);
  }
});

// PUT /api/admin/reports/:id — Perbarui data laporan
router.put('/reports/:id', optionalImageUpload, async (req, res, next) => {
  try {
    const reportId = parsePositiveInt(req.params.id);
    if (!reportId) {
      return res.status(400).json({ error: 'ID laporan tidak valid.' });
    }

    const existingRows = await query('SELECT * FROM reports WHERE id = ? LIMIT 1', [reportId]);
    if (existingRows.length === 0) {
      return res.status(404).json({ error: 'Laporan tidak ditemukan.' });
    }

    const { errors, data } = validateReportPayload(req.body || {}, {
      isAdmin: true,
      isUpdate: true,
    });

    if (errors.length > 0) {
      return res.status(400).json({ error: errors[0], details: errors });
    }

    if (req.file && req.file.buffer) {
      const uploadResult = await uploadBufferToCloudinary(req.file.buffer);
      data.image_url = uploadResult.secure_url;
    }

    const allowedFields = [
      'type',
      'item_name',
      'description',
      'location',
      'event_date',
      'image_url',
      'status',
      'private_contact',
      'is_published',
    ];

    const updates = [];
    const params = [];
    for (const field of allowedFields) {
      if (data[field] !== undefined) {
        updates.push(`${field} = ?`);
        params.push(data[field]);
      }
    }

    if (updates.length === 0) {
      return res.status(400).json({ error: 'Tidak ada perubahan data yang dikirim.' });
    }

    params.push(reportId);
    await query(`UPDATE reports SET ${updates.join(', ')} WHERE id = ?`, params);

    const [updated] = await query(
      `SELECT
         id, report_code, type, item_name, description, location,
         event_date, image_url, status, private_contact, is_published,
         created_at, updated_at
       FROM reports WHERE id = ? LIMIT 1`,
      [reportId]
    );

    return res.json({
      message: 'Laporan berhasil diperbarui.',
      data: serializeAdminReport(updated),
    });
  } catch (err) {
    return next(err);
  }
});

// PATCH /api/admin/reports/:id/status — Perbarui status laporan
router.patch('/reports/:id/status', async (req, res, next) => {
  try {
    const reportId = parsePositiveInt(req.params.id);
    if (!reportId) {
      return res.status(400).json({ error: 'ID laporan tidak valid.' });
    }

    const status = String(req.body?.status || '').toLowerCase();
    if (!REPORT_STATUSES.has(status)) {
      return res.status(400).json({ error: 'Status laporan tidak valid.' });
    }

    const result = await query('UPDATE reports SET status = ? WHERE id = ?', [status, reportId]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Laporan tidak ditemukan.' });
    }

    return res.json({
      message: 'Status laporan berhasil diperbarui.',
      data: { id: reportId, status },
    });
  } catch (err) {
    return next(err);
  }
});

// PATCH /api/admin/reports/:id/publish — Moderasi publikasi laporan masuk
router.patch('/reports/:id/publish', async (req, res, next) => {
  try {
    const reportId = parsePositiveInt(req.params.id);
    if (!reportId) {
      return res.status(400).json({ error: 'ID laporan tidak valid.' });
    }

    const isPublished = parseBooleanFlag(req.body?.is_published, true) ? 1 : 0;
    const result = await query('UPDATE reports SET is_published = ? WHERE id = ?', [
      isPublished,
      reportId,
    ]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Laporan tidak ditemukan.' });
    }

    return res.json({
      message: isPublished
        ? 'Laporan disetujui dan tampil di dashboard publik.'
        : 'Laporan disembunyikan dari dashboard publik.',
      data: { id: reportId, is_published: Boolean(isPublished) },
    });
  } catch (err) {
    return next(err);
  }
});

// DELETE /api/admin/reports/:id — Hapus laporan
router.delete('/reports/:id', async (req, res, next) => {
  try {
    const reportId = parsePositiveInt(req.params.id);
    if (!reportId) {
      return res.status(400).json({ error: 'ID laporan tidak valid.' });
    }

    const result = await query('DELETE FROM reports WHERE id = ?', [reportId]);
    if (result.affectedRows === 0) {
      return res.status(404).json({ error: 'Laporan tidak ditemukan.' });
    }

    return res.json({ message: 'Laporan berhasil dihapus.' });
  } catch (err) {
    return next(err);
  }
});

// GET /api/admin/appointments — Daftar seluruh permintaan jadwal ketemuan
router.get('/appointments', async (_req, res, next) => {
  try {
    const rows = await query(
      `SELECT
         a.id, a.report_id, r.report_code, r.item_name, r.status AS report_status,
         a.requester_alias, a.private_contact, a.scheduled_date, a.scheduled_time,
         a.notes, a.status, a.created_at
       FROM appointments a
       INNER JOIN reports r ON r.id = a.report_id
       ORDER BY
         CASE a.status
           WHEN 'menunggu' THEN 0
           WHEN 'disetujui' THEN 1
           WHEN 'selesai' THEN 2
           ELSE 3
         END,
         a.scheduled_date ASC,
         a.scheduled_time ASC`
    );

    return res.json({
      data: rows.map(serializeAppointment),
      total: rows.length,
    });
  } catch (err) {
    return next(err);
  }
});

// PATCH /api/admin/appointments/:id/status — Setujui / selesaikan / batalkan jadwal
router.patch('/appointments/:id/status', async (req, res, next) => {
  let connection;
  try {
    const appointmentId = parsePositiveInt(req.params.id);
    if (!appointmentId) {
      return res.status(400).json({ error: 'ID jadwal tidak valid.' });
    }

    const status = String(req.body?.status || '').toLowerCase();
    if (!APPOINTMENT_STATUSES.has(status)) {
      return res.status(400).json({ error: 'Status jadwal ketemuan tidak valid.' });
    }

    const markProcessing = parseBooleanFlag(req.body?.mark_processing, status === 'disetujui');

    connection = await getPool().getConnection();
    await connection.beginTransaction();

    const [rows] = await connection.execute(
      `SELECT id, report_id FROM appointments WHERE id = ? LIMIT 1`,
      [appointmentId]
    );

    if (rows.length === 0) {
      await connection.rollback();
      return res.status(404).json({ error: 'Jadwal ketemuan tidak ditemukan.' });
    }

    await connection.execute('UPDATE appointments SET status = ? WHERE id = ?', [
      status,
      appointmentId,
    ]);

    if (markProcessing && status === 'disetujui') {
      await connection.execute(
        `UPDATE reports SET status = 'diproses' WHERE id = ? AND status = 'ditemukan'`,
        [rows[0].report_id]
      );
    }

    await connection.commit();

    return res.json({
      message: 'Status jadwal ketemuan berhasil diperbarui.',
      data: { id: appointmentId, status },
    });
  } catch (err) {
    if (connection) {
      await connection.rollback().catch(() => {});
    }
    return next(err);
  } finally {
    if (connection) connection.release();
  }
});

// GET /api/admin/handovers — Riwayat serah terima sederhana (TANPA FOTO)
router.get('/handovers', async (_req, res, next) => {
  try {
    const rows = await query(
      `SELECT
         h.id, h.report_id, r.report_code, r.item_name,
         h.finder_name, h.receiver_name,
         h.admin_id, ad.full_name AS admin_name,
         h.handover_date, h.notes
       FROM handover_records h
       INNER JOIN reports r ON r.id = h.report_id
       INNER JOIN admins ad ON ad.id = h.admin_id
       ORDER BY h.handover_date DESC, h.id DESC
       LIMIT 200`
    );

    return res.json({
      data: rows.map(serializeHandover),
      total: rows.length,
    });
  } catch (err) {
    return next(err);
  }
});

// POST /api/admin/handovers — Catat serah terima barang (admin_id diambil dari JWT, tanpa foto)
router.post('/handovers', async (req, res, next) => {
  let connection;
  try {
    const { errors, data } = validateHandoverPayload(req.body || {});
    if (errors.length > 0) {
      return res.status(400).json({ error: errors[0], details: errors });
    }

    connection = await getPool().getConnection();
    await connection.beginTransaction();

    const [reports] = await connection.execute(
      `SELECT id, report_code, item_name FROM reports WHERE id = ? LIMIT 1`,
      [data.report_id]
    );

    if (reports.length === 0) {
      await connection.rollback();
      return res.status(404).json({ error: 'Laporan barang tidak ditemukan.' });
    }

    const [result] = await connection.execute(
      `INSERT INTO handover_records
         (report_id, finder_name, receiver_name, admin_id, handover_date, notes)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [
        data.report_id,
        data.finder_name,
        data.receiver_name,
        req.admin.id,
        data.handover_date,
        data.notes,
      ]
    );

    if (data.mark_as_returned) {
      await connection.execute(
        `UPDATE reports SET status = 'dikembalikan' WHERE id = ?`,
        [data.report_id]
      );
      await connection.execute(
        `UPDATE appointments SET status = 'selesai'
         WHERE report_id = ? AND status = 'disetujui'`,
        [data.report_id]
      );
    }

    await connection.commit();

    const [createdRows] = await query(
      `SELECT
         h.id, h.report_id, r.report_code, r.item_name,
         h.finder_name, h.receiver_name,
         h.admin_id, ad.full_name AS admin_name,
         h.handover_date, h.notes
       FROM handover_records h
       INNER JOIN reports r ON r.id = h.report_id
       INNER JOIN admins ad ON ad.id = h.admin_id
       WHERE h.id = ?
       LIMIT 1`,
      [result.insertId]
    );

    return res.status(201).json({
      message: 'Riwayat serah terima berhasil dicatat.',
      data: serializeHandover(createdRows),
    });
  } catch (err) {
    if (connection) {
      await connection.rollback().catch(() => {});
    }
    return next(err);
  } finally {
    if (connection) connection.release();
  }
});

module.exports = router;
