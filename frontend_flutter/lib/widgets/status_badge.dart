import 'package:material_ui/material_ui.dart';
import '../models/appointment.dart';
import '../models/report.dart';
import '../theme/app_tokens.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.dotColor,
    this.compact = false,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color? dotColor;
  final bool compact;

  factory StatusBadge.forReport(ReportStatus status, {required bool isDark, bool compact = false}) {
    switch (status) {
      case ReportStatus.hilang:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
          background: isDark ? const Color(0xFF3B2406) : const Color(0xFFFEF3C7),
          dotColor: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          compact: compact,
        );
      case ReportStatus.ditemukan:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
          background: isDark ? const Color(0xFF063A2B) : const Color(0xFFD1FAE5),
          dotColor: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          compact: compact,
        );
      case ReportStatus.diproses:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF),
          background: isDark ? const Color(0xFF142A4A) : const Color(0xFFDBEAFE),
          dotColor: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          compact: compact,
        );
      case ReportStatus.dikembalikan:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
          background: isDark ? const Color(0xFF222831) : const Color(0xFFE2E8F0),
          dotColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
          compact: compact,
        );
      case ReportStatus.ditutup:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF52525B),
          background: isDark ? const Color(0xFF232326) : const Color(0xFFF4F4F5),
          dotColor: isDark ? const Color(0xFF71717A) : const Color(0xFF71717A),
          compact: compact,
        );
    }
  }

  factory StatusBadge.forAppointment(AppointmentStatus status, {required bool isDark}) {
    switch (status) {
      case AppointmentStatus.menunggu:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
          background: isDark ? const Color(0xFF3B2406) : const Color(0xFFFEF3C7),
          dotColor: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
          compact: true,
        );
      case AppointmentStatus.disetujui:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF),
          background: isDark ? const Color(0xFF142A4A) : const Color(0xFFDBEAFE),
          dotColor: isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB),
          compact: true,
        );
      case AppointmentStatus.selesai:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
          background: isDark ? const Color(0xFF063A2B) : const Color(0xFFD1FAE5),
          dotColor: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
          compact: true,
        );
      case AppointmentStatus.dibatalkan:
        return StatusBadge(
          label: status.label,
          foreground: isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
          background: isDark ? const Color(0xFF3F1313) : const Color(0xFFFEE2E2),
          dotColor: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
          compact: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: compact ? 5.5 : 6,
              height: compact ? 5.5 : 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: compact ? 11.5 : 12,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
