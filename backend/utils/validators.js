const crypto = require('crypto');

const REPORT_TYPES = new Set(['lost', 'found']);
const REPORT_STATUSES = new Set([
  'hilang',
  'ditemukan',
  'diproses',
  'dikembalikan',
  'ditutup',
]);
const APPOINTMENT_STATUSES = new Set([
  'menunggu',
  'disetujui',
  'selesai',
  'dibatalkan',
]);

const DATE_REGEX = /^\d{4}-\d{2}-\d{2}$/;
const TIME_REGEX = /^([01]\d|2[0-3]):([0-5]\d)(:[0-5]\d)?$/;

function cleanText(value, maxLength = 500) {
  if (typeof value !== 'string') return '';
  return value.trim().replace(/\s+/g, ' ').slice(0, maxLength);
}

function cleanMultilineText(value, maxLength = 2000) {
  if (typeof value !== 'string') return '';
  return value.trim().slice(0, maxLength);
}

function isValidDate(dateStr) {
  if (!DATE_REGEX.test(dateStr)) return false;
  const [y, m, d] = dateStr.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  return (
    dt.getUTCFullYear() === y &&
    dt.getUTCMonth() === m - 1 &&
    dt.getUTCDate() === d
  );
}

function isValidTime(timeStr) {
  return TIME_REGEX.test(timeStr);
}

function normalizeTime(timeStr) {
  if (!isValidTime(timeStr)) return null;
  return timeStr.length === 5 ? `${timeStr}:00` : timeStr;
}

function isValidUrl(urlStr) {
  if (!urlStr) return true;
  try {
    const parsed = new URL(urlStr);
    return parsed.protocol === 'https:' || parsed.protocol === 'http:';
  } catch {
    return false;
  }
}

function parsePositiveInt(value) {
  const num = Number(value);
  if (!Number.isInteger(num) || num <= 0) return null;
  return num;
}

function parseBooleanFlag(value, fallback = false) {
  if (typeof value === 'boolean') return value;
  if (value === 1 || value === '1' || value === 'true') return true;
  if (value === 0 || value === '0' || value === 'false') return false;
  return fallback;
}

function generateReportCode(type = 'lost') {
  const prefix = type === 'found' ? 'TM' : 'HL';
  const year = new Date().getUTCFullYear();
  const suffix = crypto.randomBytes(3).toString('hex').toUpperCase();
  return `CL-${prefix}-${year}-${suffix}`;
}

function formatDateOnly(value) {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString().slice(0, 10);
  }
  const str = String(value);
  return DATE_REGEX.test(str.slice(0, 10)) ? str.slice(0, 10) : str;
}

function formatDateTimeIso(value) {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString();
  }
  return String(value);
}

function validateReportPayload(body, { isAdmin = false, isUpdate = false } = {}) {
  const errors = [];
  const data = {};

  if (!isUpdate || body.type !== undefined) {
    const type = isAdmin ? String(body.type || 'found').toLowerCase() : 'lost';
    if (!REPORT_TYPES.has(type)) {
      errors.push('Tipe laporan harus "lost" atau "found".');
    } else {
      data.type = type;
    }
  }

  if (!isUpdate || body.item_name !== undefined) {
    const itemName = cleanText(body.item_name, 120);
    if (itemName.length < 2) {
      errors.push('Nama barang minimal 2 karakter.');
    } else {
      data.item_name = itemName;
    }
  }

  if (!isUpdate || body.description !== undefined) {
    const description = cleanMultilineText(body.description, 1500);
    if (description.length < 5) {
      errors.push('Deskripsi singkat barang minimal 5 karakter.');
    } else {
      data.description = description;
    }
  }

  if (!isUpdate || body.location !== undefined) {
    const location = cleanText(body.location, 150);
    if (location.length < 2) {
      errors.push('Lokasi wajib diisi.');
    } else {
      data.location = location;
    }
  }

  if (!isUpdate || body.event_date !== undefined) {
    const eventDate = cleanText(body.event_date, 20);
    if (!isValidDate(eventDate)) {
      errors.push('Format tanggal tidak valid (gunakan YYYY-MM-DD).');
    } else {
      data.event_date = eventDate;
    }
  }

  if (!isUpdate || body.private_contact !== undefined) {
    const privateContact = cleanText(body.private_contact, 150);
    if (!isAdmin && privateContact.length < 5) {
      errors.push('Kontak privat untuk Admin wajib diisi (minimal 5 karakter).');
    } else {
      data.private_contact = privateContact || null;
    }
  }

  if (isAdmin && body.status !== undefined) {
    const status = String(body.status).toLowerCase();
    if (!REPORT_STATUSES.has(status)) {
      errors.push('Status laporan tidak valid.');
    } else {
      data.status = status;
    }
  }

  if (isAdmin && body.is_published !== undefined) {
    data.is_published = parseBooleanFlag(body.is_published, true) ? 1 : 0;
  }

  if (body.image_url !== undefined) {
    const rawUrl = typeof body.image_url === 'string' ? body.image_url.trim() : '';
    if (rawUrl && !isValidUrl(rawUrl)) {
      errors.push('URL gambar tidak valid.');
    } else {
      data.image_url = rawUrl || null;
    }
  }

  return { errors, data };
}

function validateAppointmentPayload(body) {
  const errors = [];
  const reportId = parsePositiveInt(body.report_id);
  const requesterAlias = cleanText(body.requester_alias, 80);
  const privateContact = cleanText(body.private_contact, 150);
  const scheduledDate = cleanText(body.scheduled_date, 20);
  const scheduledTime = normalizeTime(cleanText(body.scheduled_time, 12));
  const notes = cleanMultilineText(body.notes || '', 500);

  if (!reportId) errors.push('ID laporan barang tidak valid.');
  if (requesterAlias.length < 2) {
    errors.push('Nama panggilan/inisial wajib diisi minimal 2 karakter.');
  }
  if (privateContact.length < 5) {
    errors.push('Kontak privat untuk konfirmasi Admin wajib diisi.');
  }
  if (!isValidDate(scheduledDate)) {
    errors.push('Format tanggal ketemuan tidak valid (gunakan YYYY-MM-DD).');
  }
  if (!scheduledTime) {
    errors.push('Format jam ketemuan tidak valid (gunakan HH:mm).');
  }

  return {
    errors,
    data: {
      report_id: reportId,
      requester_alias: requesterAlias,
      private_contact: privateContact,
      scheduled_date: scheduledDate,
      scheduled_time: scheduledTime,
      notes: notes || null,
    },
  };
}

function validateHandoverPayload(body) {
  const errors = [];
  const reportId = parsePositiveInt(body.report_id);
  const finderName = cleanText(body.finder_name, 120);
  const receiverName = cleanText(body.receiver_name, 120);
  const handoverDateRaw = cleanText(body.handover_date, 30);
  const notes = cleanMultilineText(body.notes || '', 500);
  const markAsReturned = parseBooleanFlag(body.mark_as_returned, true);

  if (!reportId) errors.push('Barang/laporan wajib dipilih.');
  if (finderName.length < 2) errors.push('Nama penemu wajib diisi.');
  if (receiverName.length < 2) errors.push('Nama penerima wajib diisi.');

  let handoverDateSql;
  if (!handoverDateRaw) {
    handoverDateSql = new Date().toISOString().slice(0, 19).replace('T', ' ');
  } else if (DATE_REGEX.test(handoverDateRaw) && isValidDate(handoverDateRaw)) {
    handoverDateSql = `${handoverDateRaw} 00:00:00`;
  } else {
    const parsed = new Date(handoverDateRaw);
    if (Number.isNaN(parsed.getTime())) {
      errors.push('Format tanggal serah terima tidak valid.');
    } else {
      handoverDateSql = parsed.toISOString().slice(0, 19).replace('T', ' ');
    }
  }

  return {
    errors,
    data: {
      report_id: reportId,
      finder_name: finderName,
      receiver_name: receiverName,
      handover_date: handoverDateSql,
      notes: notes || null,
      mark_as_returned: markAsReturned,
    },
  };
}

module.exports = {
  REPORT_TYPES,
  REPORT_STATUSES,
  APPOINTMENT_STATUSES,
  cleanText,
  cleanMultilineText,
  isValidDate,
  isValidTime,
  normalizeTime,
  parsePositiveInt,
  parseBooleanFlag,
  generateReportCode,
  formatDateOnly,
  formatDateTimeIso,
  validateReportPayload,
  validateAppointmentPayload,
  validateHandoverPayload,
};
