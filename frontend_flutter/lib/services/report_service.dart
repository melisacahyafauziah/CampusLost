import '../models/report.dart';
import 'api_client.dart';

class ReportService {
  ReportService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Mengambil daftar pengumuman publik (tanpa field private_contact).
  Future<List<Report>> fetchPublicReports() async {
    final json = await _client.get('/reports');
    final rawList = (json['data'] as List<dynamic>?) ?? const [];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(Report.fromJson)
        .toList();
  }

  /// Mengambil detail publik satu laporan.
  Future<Report> fetchPublicReportById(int id) async {
    final json = await _client.get('/reports/$id');
    final data = json['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Data barang tidak ditemukan.');
    }
    return Report.fromJson(data);
  }

  /// Mengirim laporan barang hilang secara anonim (Kontak Aman).
  Future<LostReportSubmissionResult> submitLostReport({
    required String itemName,
    required String description,
    required String location,
    required String eventDate,
    required String privateContact,
    UploadFilePayload? image,
  }) async {
    final fields = <String, String>{
      'item_name': itemName.trim(),
      'description': description.trim(),
      'location': location.trim(),
      'event_date': eventDate,
      'private_contact': privateContact.trim(),
    };

    final Map<String, dynamic> json;
    if (image != null) {
      json = await _client.sendMultipart(
        method: 'POST',
        path: '/reports',
        fields: fields,
        image: image,
      );
    } else {
      json = await _client.postJson('/reports', fields);
    }

    return LostReportSubmissionResult.fromJson(json);
  }
}
