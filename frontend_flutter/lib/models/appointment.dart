enum AppointmentStatus {
  menunggu('menunggu', 'Menunggu'),
  disetujui('disetujui', 'Disetujui'),
  selesai('selesai', 'Selesai'),
  dibatalkan('dibatalkan', 'Dibatalkan');

  const AppointmentStatus(this.value, this.label);

  final String value;
  final String label;

  static AppointmentStatus fromValue(String? raw) {
    for (final s in AppointmentStatus.values) {
      if (s.value == raw) return s;
    }
    return AppointmentStatus.menunggu;
  }
}

class Appointment {
  const Appointment({
    required this.id,
    required this.reportId,
    required this.reportCode,
    required this.itemName,
    required this.reportStatus,
    required this.requesterAlias,
    required this.privateContact,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.status,
    this.notes,
    this.createdAt,
  });

  final int id;
  final int reportId;
  final String reportCode;
  final String itemName;
  final String reportStatus;
  final String requesterAlias;
  final String privateContact;
  final String scheduledDate;
  final String scheduledTime;
  final AppointmentStatus status;
  final String? notes;
  final String? createdAt;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: (json['id'] as num).toInt(),
      reportId: (json['report_id'] as num).toInt(),
      reportCode: json['report_code'] as String? ?? '-',
      itemName: json['item_name'] as String? ?? '',
      reportStatus: json['report_status'] as String? ?? '',
      requesterAlias: json['requester_alias'] as String? ?? '',
      privateContact: json['private_contact'] as String? ?? '',
      scheduledDate: json['scheduled_date'] as String? ?? '',
      scheduledTime: json['scheduled_time'] as String? ?? '',
      notes: json['notes'] as String?,
      status: AppointmentStatus.fromValue(json['status'] as String?),
      createdAt: json['created_at'] as String?,
    );
  }
}

class AppointmentSubmissionResult {
  const AppointmentSubmissionResult({
    required this.message,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.itemName,
  });

  final String message;
  final String scheduledDate;
  final String scheduledTime;
  final String itemName;

  factory AppointmentSubmissionResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return AppointmentSubmissionResult(
      message: json['message'] as String? ?? 'Jadwal ketemuan berhasil diajukan.',
      scheduledDate: data['scheduled_date'] as String? ?? '',
      scheduledTime: data['scheduled_time'] as String? ?? '',
      itemName: data['item_name'] as String? ?? '',
    );
  }
}
