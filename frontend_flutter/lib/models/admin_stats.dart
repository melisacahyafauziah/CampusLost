class AdminStats {
  const AdminStats({
    required this.totalReports,
    required this.pendingModeration,
    required this.foundActive,
    required this.lostActive,
    required this.inProcess,
    required this.returnedCount,
    required this.pendingAppointments,
    required this.handoverCount,
  });

  final int totalReports;
  final int pendingModeration;
  final int foundActive;
  final int lostActive;
  final int inProcess;
  final int returnedCount;
  final int pendingAppointments;
  final int handoverCount;

  static const empty = AdminStats(
    totalReports: 0,
    pendingModeration: 0,
    foundActive: 0,
    lostActive: 0,
    inProcess: 0,
    returnedCount: 0,
    pendingAppointments: 0,
    handoverCount: 0,
  );

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalReports: (json['total_reports'] as num?)?.toInt() ?? 0,
      pendingModeration: (json['pending_moderation'] as num?)?.toInt() ?? 0,
      foundActive: (json['found_active'] as num?)?.toInt() ?? 0,
      lostActive: (json['lost_active'] as num?)?.toInt() ?? 0,
      inProcess: (json['in_process'] as num?)?.toInt() ?? 0,
      returnedCount: (json['returned_count'] as num?)?.toInt() ?? 0,
      pendingAppointments: (json['pending_appointments'] as num?)?.toInt() ?? 0,
      handoverCount: (json['handover_count'] as num?)?.toInt() ?? 0,
    );
  }
}
