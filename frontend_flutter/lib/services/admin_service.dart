import '../models/admin_stats.dart';
import '../models/appointment.dart';
import '../models/handover_record.dart';
import '../models/report.dart';
import 'api_client.dart';

class AdminService {
  AdminService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AdminStats> fetchStats(String token) async {
    final json = await _client.get('/admin/stats', token: token);
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return AdminStats.fromJson(data);
  }

  Future<List<Report>> fetchAllReports(String token) async {
    final json = await _client.get('/admin/reports', token: token);
    final raw = (json['data'] as List<dynamic>?) ?? const [];
    return raw.whereType<Map<String, dynamic>>().map(Report.fromJson).toList();
  }

  Future<Report> createReport({
    required String token,
    required ReportType type,
    required String itemName,
    required String description,
    required String location,
    required String eventDate,
    required ReportStatus status,
    required bool isPublished,
    String? privateContact,
    UploadFilePayload? image,
  }) async {
    final fields = <String, String>{
      'type': type.value,
      'item_name': itemName.trim(),
      'description': description.trim(),
      'location': location.trim(),
      'event_date': eventDate,
      'status': status.value,
      'is_published': isPublished ? '1' : '0',
      'private_contact': (privateContact ?? '').trim(),
    };

    final json = image != null
        ? await _client.sendMultipart(
            method: 'POST',
            path: '/admin/reports',
            fields: fields,
            image: image,
            token: token,
          )
        : await _client.postJson('/admin/reports', fields, token: token);

    return Report.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<Report> updateReport({
    required String token,
    required int id,
    required ReportType type,
    required String itemName,
    required String description,
    required String location,
    required String eventDate,
    required ReportStatus status,
    required bool isPublished,
    String? privateContact,
    UploadFilePayload? image,
  }) async {
    final fields = <String, String>{
      'type': type.value,
      'item_name': itemName.trim(),
      'description': description.trim(),
      'location': location.trim(),
      'event_date': eventDate,
      'status': status.value,
      'is_published': isPublished ? '1' : '0',
      'private_contact': (privateContact ?? '').trim(),
    };

    final json = image != null
        ? await _client.sendMultipart(
            method: 'PUT',
            path: '/admin/reports/$id',
            fields: fields,
            image: image,
            token: token,
          )
        : await _client.putJson('/admin/reports/$id', fields, token: token);

    return Report.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<void> updateReportStatus({
    required String token,
    required int id,
    required ReportStatus status,
  }) async {
    await _client.patchJson(
      '/admin/reports/$id/status',
      {'status': status.value},
      token: token,
    );
  }

  Future<void> updateReportPublication({
    required String token,
    required int id,
    required bool isPublished,
  }) async {
    await _client.patchJson(
      '/admin/reports/$id/publish',
      {'is_published': isPublished},
      token: token,
    );
  }

  Future<void> deleteReport({
    required String token,
    required int id,
  }) async {
    await _client.delete('/admin/reports/$id', token: token);
  }

  Future<List<Appointment>> fetchAppointments(String token) async {
    final json = await _client.get('/admin/appointments', token: token);
    final raw = (json['data'] as List<dynamic>?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(Appointment.fromJson)
        .toList();
  }

  Future<void> updateAppointmentStatus({
    required String token,
    required int id,
    required AppointmentStatus status,
    bool markProcessing = true,
  }) async {
    await _client.patchJson(
      '/admin/appointments/$id/status',
      {
        'status': status.value,
        'mark_processing': markProcessing,
      },
      token: token,
    );
  }

  Future<List<HandoverRecord>> fetchHandovers(String token) async {
    final json = await _client.get('/admin/handovers', token: token);
    final raw = (json['data'] as List<dynamic>?) ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(HandoverRecord.fromJson)
        .toList();
  }

  Future<HandoverRecord> createHandover({
    required String token,
    required int reportId,
    required String finderName,
    required String receiverName,
    required String handoverDate,
    String? notes,
    bool markAsReturned = true,
  }) async {
    final json = await _client.postJson(
      '/admin/handovers',
      {
        'report_id': reportId,
        'finder_name': finderName.trim(),
        'receiver_name': receiverName.trim(),
        'handover_date': handoverDate,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'mark_as_returned': markAsReturned,
      },
      token: token,
    );

    return HandoverRecord.fromJson(json['data'] as Map<String, dynamic>);
  }
}
