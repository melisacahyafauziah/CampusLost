enum ReportType {
  lost('lost', 'Laporan Hilang'),
  found('found', 'Barang Temuan');

  const ReportType(this.value, this.label);

  final String value;
  final String label;

  static ReportType fromValue(String? raw) {
    return raw == 'found' ? ReportType.found : ReportType.lost;
  }
}

enum ReportStatus {
  hilang('hilang', 'Hilang'),
  ditemukan('ditemukan', 'Ditemukan'),
  diproses('diproses', 'Proses Klaim'),
  dikembalikan('dikembalikan', 'Dikembalikan'),
  ditutup('ditutup', 'Ditutup');

  const ReportStatus(this.value, this.label);

  final String value;
  final String label;

  static ReportStatus fromValue(String? raw) {
    for (final s in ReportStatus.values) {
      if (s.value == raw) return s;
    }
    return ReportStatus.hilang;
  }
}

class Report {
  const Report({
    required this.id,
    required this.reportCode,
    required this.type,
    required this.itemName,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.status,
    this.imageUrl,
    this.privateContact,
    this.isPublished = true,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String reportCode;
  final ReportType type;
  final String itemName;
  final String description;
  final String location;
  final String eventDate;
  final ReportStatus status;
  final String? imageUrl;
  final String? privateContact; // Selalu null pada endpoint publik.
  final bool isPublished;
  final String? createdAt;
  final String? updatedAt;

  bool get canScheduleAppointment => status == ReportStatus.ditemukan && isPublished;

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: (json['id'] as num).toInt(),
      reportCode: json['report_code'] as String? ?? '-',
      type: ReportType.fromValue(json['type'] as String?),
      itemName: json['item_name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      eventDate: json['event_date'] as String? ?? '',
      imageUrl: (json['image_url'] as String?)?.isNotEmpty == true
          ? json['image_url'] as String
          : null,
      status: ReportStatus.fromValue(json['status'] as String?),
      privateContact: json['private_contact'] as String?,
      isPublished: json['is_published'] is bool
          ? json['is_published'] as bool
          : (json['is_published'] == null ? true : json['is_published'] == 1),
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }
}

class LostReportSubmissionResult {
  const LostReportSubmissionResult({
    required this.message,
    required this.reportCode,
    required this.moderationStatus,
  });

  final String message;
  final String reportCode;
  final String moderationStatus;

  factory LostReportSubmissionResult.fromJson(Map<String, dynamic> json) {
    return LostReportSubmissionResult(
      message: json['message'] as String? ?? 'Laporan berhasil dikirim.',
      reportCode: json['report_code'] as String? ?? '-',
      moderationStatus: json['moderation_status'] as String? ?? 'menunggu_moderasi',
    );
  }
}
