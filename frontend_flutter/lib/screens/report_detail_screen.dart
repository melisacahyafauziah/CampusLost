import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/report.dart';
import '../theme/app_tokens.dart';
import '../utils/date_formatters.dart';
import '../widgets/campus_header.dart';
import '../widgets/image_stage.dart';
import '../widgets/motion_primitives.dart';
import '../widgets/status_badge.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    required this.report,
    required this.onToggleTheme,
    required this.onScheduleAppointment,
  });

  final Report report;
  final VoidCallback onToggleTheme;
  final VoidCallback onScheduleAppointment;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 880;
    final hPad = screenWidth >= AppTokens.breakpointDesktop
        ? 40.0
        : (screenWidth >= AppTokens.breakpointTablet ? 28.0 : 18.0);

    return Scaffold(
      body: Column(
        children: [
          CampusHeader(
            onToggleTheme: onToggleTheme,
            showBackButton: true,
            pageTitle: 'Detail Barang',
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 28, hPad, 48),
                    child: QuickEntrance(
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: _VisualCard(report: report),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 5,
                                  child: _InfoColumn(
                                    report: report,
                                    onScheduleAppointment: onScheduleAppointment,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _VisualCard(report: report),
                                const SizedBox(height: 22),
                                _InfoColumn(
                                  report: report,
                                  onScheduleAppointment: onScheduleAppointment,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisualCard extends StatelessWidget {
  const _VisualCard({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: c.border),
        boxShadow: c.cardShadow,
      ),
      child: ImageStage(
        itemName: report.itemName,
        imageUrl: report.imageUrl,
        aspectRatio: 16 / 10,
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({
    required this.report,
    required this.onScheduleAppointment,
  });

  final Report report;
  final VoidCallback onScheduleAppointment;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge.forReport(report.status, isDark: c.isDark),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: c.stageBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                border: Border.all(color: c.border),
              ),
              child: Text(
                report.reportCode,
                style: TextStyle(
                  fontSize: 12,
                  color: c.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          report.itemName,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: c.ink,
            fontSize: 28,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          report.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: c.muted,
            fontSize: 15,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border),
          ),
          child: Column(
            children: [
              _MetaRow(
                icon: Icons.place_outlined,
                label: 'Lokasi',
                value: report.location,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: c.border),
              ),
              _MetaRow(
                icon: Icons.calendar_today_outlined,
                label: 'Tanggal Kejadian',
                value: DateFormatters.formatShortDate(report.eventDate),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: c.border),
              ),
              _MetaRow(
                icon: Icons.label_outline_rounded,
                label: 'Jenis Laporan',
                value: report.type.label,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.stageBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 17, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Identitas pelapor dan penemu dirahasiakan. Semua koordinasi klaim dilakukan melalui Admin kampus.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: c.muted,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (report.canScheduleAppointment) ...[
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              onScheduleAppointment();
            },
            icon: const Icon(Icons.event_available_outlined, size: 19),
            label: const Text('Atur Jadwal Ketemuan'),
          ),
          const SizedBox(height: 10),
          Text(
            'Verifikasi kepemilikan barang dilakukan secara tatap muka saat ketemuan dengan Admin.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
          ),
        ] else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border),
            ),
            child: Text(
              _statusNote(report.status),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: c.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  String _statusNote(ReportStatus status) {
    switch (status) {
      case ReportStatus.hilang:
        return 'Laporan kehilangan sedang aktif. Jika menemukan barang ini, serahkan ke pos petugas atau Admin kampus.';
      case ReportStatus.diproses:
        return 'Barang ini sedang dalam tahap jadwal ketemuan dan verifikasi tatap muka oleh Admin.';
      case ReportStatus.dikembalikan:
        return 'Barang ini telah selesai diserahkan kembali kepada pemiliknya.';
      case ReportStatus.ditutup:
        return 'Laporan ini telah ditutup oleh Admin.';
      case ReportStatus.ditemukan:
        return 'Barang siap diajukan jadwal ketemuan.';
    }
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    return Row(
      children: [
        Icon(icon, size: 18, color: c.subtle),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(fontSize: 13.5, color: c.subtle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13.5,
              color: c.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
