import '../models/appointment.dart';
import 'api_client.dart';

class AppointmentService {
  AppointmentService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AppointmentSubmissionResult> submitAppointment({
    required int reportId,
    required String requesterAlias,
    required String privateContact,
    required String scheduledDate,
    required String scheduledTime,
    String? notes,
  }) async {
    final json = await _client.postJson('/appointments', {
      'report_id': reportId,
      'requester_alias': requesterAlias.trim(),
      'private_contact': privateContact.trim(),
      'scheduled_date': scheduledDate,
      'scheduled_time': scheduledTime,
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });

    return AppointmentSubmissionResult.fromJson(json);
  }
}
