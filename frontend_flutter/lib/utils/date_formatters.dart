/// Pemformat tanggal & waktu Bahasa Indonesia tanpa bergantung pada locale init.
class DateFormatters {
  DateFormatters._();

  static const List<String> _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String toApiDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String toApiTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatShortDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final parsed = DateTime.tryParse(raw.length >= 10 ? raw.substring(0, 10) : raw);
    if (parsed == null) return raw;
    return '${parsed.day} ${_monthsShort[parsed.month - 1]} ${parsed.year}';
  }

  static String formatDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return formatShortDate(raw);
    final local = parsed.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day} ${_monthsShort[local.month - 1]} ${local.year}, $hh:$mm';
  }

  static String formatTimeLabel(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final short = raw.length >= 5 ? raw.substring(0, 5) : raw;
    return '$short WIB';
  }
}
