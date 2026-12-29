const assert = require('assert');
const http = require('http');

process.env.VERCEL = '1';
process.env.JWT_SECRET = 'smoke-test-secret-do-not-use-in-prod-123456789';

const app = require('../api/index');
const { serializePublicReport } = require('../routes/reports');
const {
  validateReportPayload,
  validateAppointmentPayload,
  validateHandoverPayload,
  generateReportCode,
} = require('../utils/validators');
const multerUpload = require('../middleware/upload');

function requestJson(server, method, path, { headers = {}, body } = {}) {
  return new Promise((resolve, reject) => {
    const addr = server.address();
    const payload = body ? JSON.stringify(body) : null;
    const req = http.request(
      {
        hostname: '127.0.0.1',
        port: addr.port,
        path,
        method,
        headers: {
          ...(payload ? { 'Content-Type': 'application/json', 'Content-Length': Buffer.byteLength(payload) } : {}),
          ...headers,
        },
      },
      (res) => {
        let data = '';
        res.on('data', (chunk) => (data += chunk));
        res.on('end', () => {
          try {
            resolve({ status: res.statusCode, headers: res.headers, body: data ? JSON.parse(data) : null });
          } catch (err) {
            reject(new Error(`Invalid JSON (${res.statusCode}): ${data}`));
          }
        });
      }
    );
    req.on('error', reject);
    if (payload) req.write(payload);
    req.end();
  });
}

async function run() {
  // 1. Export check
  assert.strictEqual(typeof app, 'function', 'api/index.js harus mengekspor Express app');

  // 2. Public serializer privacy check
  const serialized = serializePublicReport({
    id: 1,
    report_code: 'CL-TM-2026-ABCDEF',
    type: 'found',
    item_name: 'Kunci Motor',
    description: 'Gantungan kulit cokelat',
    location: 'Gedung A',
    event_date: new Date('2026-12-20T00:00:00Z'),
    image_url: null,
    status: 'ditemukan',
    private_contact: '081234567890',
    created_at: new Date('2026-12-20T08:00:00Z'),
    updated_at: new Date('2026-12-20T08:00:00Z'),
  });
  assert.strictEqual('private_contact' in serialized, false, 'private_contact bocor di serializePublicReport!');

  // 3. Validator checks
  assert.ok(generateReportCode('lost').startsWith('CL-HL-'));
  assert.ok(generateReportCode('found').startsWith('CL-TM-'));

  const badLost = validateReportPayload({ item_name: 'A' }, { isAdmin: false });
  assert.ok(badLost.errors.length >= 3, 'Validasi laporan kosong harus gagal');

  const okLost = validateReportPayload(
    {
      item_name: 'Dompet Kulit',
      description: 'Warna hitam dengan resleting kecil',
      location: 'Perpustakaan Pusat Lt. 2',
      event_date: '2026-12-28',
      private_contact: 'WA 0812-0000-1111',
      status: 'ditemukan', // user biasa tidak boleh override status
      is_published: 1, // user biasa tidak boleh override publikasi
    },
    { isAdmin: false }
  );
  assert.strictEqual(okLost.errors.length, 0);
  assert.strictEqual(okLost.data.type, 'lost');
  assert.strictEqual(okLost.data.status, undefined);
  assert.strictEqual(okLost.data.is_published, undefined);

  const okAppt = validateAppointmentPayload({
    report_id: 1,
    requester_alias: 'Mahasiswa B',
    private_contact: 'email@kampus.example',
    scheduled_date: '2026-12-30',
    scheduled_time: '10:30',
    notes: 'Ambil di jam istirahat',
  });
  assert.strictEqual(okAppt.errors.length, 0);
  assert.strictEqual(okAppt.data.scheduled_time, '10:30:00');

  const badHandover = validateHandoverPayload({ report_id: 0, finder_name: '', receiver_name: '' });
  assert.ok(badHandover.errors.length >= 3);

  // 4. Multer memory storage check
  assert.ok(multerUpload.MAX_FILE_SIZE_BYTES === 5 * 1024 * 1024);

  // 5. HTTP checks against Express app
  const server = app.listen(0);
  try {
    const root = await requestJson(server, 'GET', '/');
    assert.strictEqual(root.status, 200);
    assert.strictEqual(root.body.service, 'CampusLost API');

    const health = await requestJson(server, 'GET', '/api/health');
    assert.strictEqual(health.status, 200);
    assert.strictEqual(health.body.status, 'ok');
    assert.strictEqual(health.headers['x-content-type-options'], 'nosniff');
    assert.strictEqual(health.headers['x-powered-by'], undefined);

    const adminNoAuthReports = await requestJson(server, 'GET', '/api/admin/reports');
    assert.strictEqual(adminNoAuthReports.status, 401);

    const adminNoAuthStats = await requestJson(server, 'GET', '/api/admin/stats');
    assert.strictEqual(adminNoAuthStats.status, 401);

    const adminBadToken = await requestJson(server, 'GET', '/api/admin/handovers', {
      headers: { Authorization: 'Bearer token-palsu' },
    });
    assert.strictEqual(adminBadToken.status, 401);

    const adminMeNoAuth = await requestJson(server, 'GET', '/api/auth/me');
    assert.strictEqual(adminMeNoAuth.status, 401);

    const badReportId = await requestJson(server, 'GET', '/api/reports/abc');
    assert.strictEqual(badReportId.status, 400);

    const badLostPost = await requestJson(server, 'POST', '/api/reports', {
      body: { item_name: 'X' },
    });
    assert.strictEqual(badLostPost.status, 400);

    const badApptPost = await requestJson(server, 'POST', '/api/appointments', {
      body: { report_id: -1 },
    });
    assert.strictEqual(badApptPost.status, 400);

    const missingRoute = await requestJson(server, 'GET', '/api/tidak-ada');
    assert.strictEqual(missingRoute.status, 404);

    console.log('SEMUA SMOKE TEST BACKEND LULUS (100% OK)');
  } finally {
    server.close();
  }
}

run().catch((err) => {
  console.error('SMOKE TEST GAGAL:', err);
  process.exit(1);
});
