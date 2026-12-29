/// Riwayat serah terima sederhana — sengaja TANPA kolom foto sesuai spesifikasi.
class HandoverRecord {
  const HandoverRecord({
    required this.id,
    required this.reportId,
    required this.reportCode,
    required this.itemName,
    required this.finderName,
    required this.receiverName,
    required this.adminId,
    required this.adminName,
    required this.handoverDate,
    this.notes,
  });

  final int id;
  final int reportId;
  final String reportCode;
  final String itemName;
  final String finderName;
  final String receiverName;
  final int adminId;
  final String adminName;
  final String handoverDate;
  final String? notes;

  factory HandoverRecord.fromJson(Map<String, dynamic> json) {
    return HandoverRecord(
      id: (json['id'] as num).toInt(),
      reportId: (json['report_id'] as num).toInt(),
      reportCode: json['report_code'] as String? ?? '-',
      itemName: json['item_name'] as String? ?? '',
      finderName: json['finder_name'] as String? ?? '',
      receiverName: json['receiver_name'] as String? ?? '',
      adminId: (json['admin_id'] as num).toInt(),
      adminName: json['admin_name'] as String? ?? '',
      handoverDate: json['handover_date'] as String? ?? '',
      notes: json['notes'] as String?,
    );
  }
}
