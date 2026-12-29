import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/admin_stats.dart';
import '../models/admin_user.dart';
import '../models/appointment.dart';
import '../models/handover_record.dart';
import '../models/report.dart';
import '../services/admin_service.dart';
import '../services/api_client.dart';
import '../theme/app_tokens.dart';
import '../utils/date_formatters.dart';
import '../widgets/app_feedback.dart';
import '../widgets/campus_header.dart';
import '../widgets/pill_segmented_bar.dart';
import '../widgets/report_form_dialog.dart';
import '../widgets/status_badge.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.session,
    required this.onToggleTheme,
    required this.onLogout,
    required this.onDataChanged,
    this.adminService,
  });

  final AuthSession session;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onLogout;
  final VoidCallback onDataChanged;
  final AdminService? adminService;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AdminService _adminService;
  int _activeTab = 0;
  bool _loading = true;
  String? _error;

  AdminStats _stats = AdminStats.empty;
  List<Report> _reports = const [];
  List<Appointment> _appointments = const [];
  List<HandoverRecord> _handovers = const [];

  @override
  void initState() {
    super.initState();
    _adminService = widget.adminService ?? AdminService();
    _loadAll();
  }

  Future<void> _handleAuthError(Object err) async {
    if (err is ApiException && err.isUnauthorized) {
      AppToast.show(context, 'Sesi Admin telah berakhir. Silakan masuk kembali.', isError: true);
      await widget.onLogout();
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (mounted) {
      AppToast.show(context, err.toString(), isError: true);
    }
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = widget.session.token;
      final results = await Future.wait([
        _adminService.fetchStats(token),
        _adminService.fetchAllReports(token),
        _adminService.fetchAppointments(token),
        _adminService.fetchHandovers(token),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as AdminStats;
        _reports = results[1] as List<Report>;
        _appointments = results[2] as List<Appointment>;
        _handovers = results[3] as List<HandoverRecord>;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _handleAuthError(e);
        return;
      }
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _createOrEditReport([Report? existing]) async {
    final form = await showReportFormDialog(context, existing: existing);
    if (form == null || !mounted) return;

    try {
      if (existing == null) {
        await _adminService.createReport(
          token: widget.session.token,
          type: form.type,
          itemName: form.itemName,
          description: form.description,
          location: form.location,
          eventDate: form.eventDate,
          status: form.status,
          isPublished: form.isPublished,
          privateContact: form.privateContact,
          image: form.image,
        );
        if (!mounted) return;
        AppToast.show(context, 'Data barang berhasil ditambahkan.');
      } else {
        await _adminService.updateReport(
          token: widget.session.token,
          id: existing.id,
          type: form.type,
          itemName: form.itemName,
          description: form.description,
          location: form.location,
          eventDate: form.eventDate,
          status: form.status,
          isPublished: form.isPublished,
          privateContact: form.privateContact,
          image: form.image,
        );
        if (!mounted) return;
        AppToast.show(context, 'Data laporan berhasil diperbarui.');
      }
      widget.onDataChanged();
      await _loadAll();
    } catch (err) {
      await _handleAuthError(err);
    }
  }

  Future<void> _togglePublish(Report report) async {
    try {
      await _adminService.updateReportPublication(
        token: widget.session.token,
        id: report.id,
        isPublished: !report.isPublished,
      );
      if (!mounted) return;
      AppToast.show(
        context,
        !report.isPublished
            ? 'Laporan disetujui dan tampil di dashboard publik.'
            : 'Laporan disembunyikan dari publik.',
      );
      widget.onDataChanged();
      await _loadAll();
    } catch (err) {
      await _handleAuthError(err);
    }
  }

  Future<void> _changeReportStatus(Report report, ReportStatus newStatus) async {
    try {
      await _adminService.updateReportStatus(
        token: widget.session.token,
        id: report.id,
        status: newStatus,
      );
      if (!mounted) return;
      AppToast.show(context, 'Status diubah ke ${newStatus.label}.');
      widget.onDataChanged();
      await _loadAll();
    } catch (err) {
      await _handleAuthError(err);
    }
  }

  Future<void> _deleteReport(Report report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: Text('Laporan "${report.itemName}" (${report.reportCode}) akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB91C1C)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _adminService.deleteReport(token: widget.session.token, id: report.id);
      if (!mounted) return;
      AppToast.show(context, 'Laporan berhasil dihapus.');
      widget.onDataChanged();
      await _loadAll();
    } catch (err) {
      await _handleAuthError(err);
    }
  }

  Future<void> _updateAppointment(Appointment appt, AppointmentStatus status) async {
    try {
      await _adminService.updateAppointmentStatus(
        token: widget.session.token,
        id: appt.id,
        status: status,
        markProcessing: status == AppointmentStatus.disetujui,
      );
      if (!mounted) return;
      AppToast.show(context, 'Jadwal ketemuan diperbarui ke ${status.label}.');
      widget.onDataChanged();
      await _loadAll();
    } catch (err) {
      await _handleAuthError(err);
    }
  }

  Future<void> _createHandover() async {
    if (_reports.isEmpty) {
      AppToast.show(context, 'Belum ada data barang untuk dicatat.', isError: true);
      return;
    }

    final result = await showDialog<_HandoverInput>(
      context: context,
      builder: (_) => _HandoverDialog(reports: _reports),
    );
    if (result == null || !mounted) return;

    try {
      await _adminService.createHandover(
        token: widget.session.token,
        reportId: result.reportId,
        finderName: result.finderName,
        receiverName: result.receiverName,
        handoverDate: result.handoverDate,
        notes: result.notes,
        markAsReturned: result.markAsReturned,
      );
      if (!mounted) return;
      AppToast.show(context, 'Riwayat serah terima berhasil dicatat.');
      widget.onDataChanged();
      await _loadAll();
    } catch (err) {
      await _handleAuthError(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 680;
    final hPad = screenWidth >= AppTokens.breakpointDesktop
        ? 40.0
        : (screenWidth >= AppTokens.breakpointTablet ? 28.0 : 18.0);

    return Scaffold(
      body: Column(
        children: [
          CampusHeader(
            onToggleTheme: widget.onToggleTheme,
            showBackButton: true,
            pageTitle: 'Panel Admin',
            trailing: OutlinedButton.icon(
              onPressed: () async {
                HapticFeedback.lightImpact();
                await widget.onLogout();
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16),
              ),
              icon: const Icon(Icons.logout_rounded, size: 17),
              label: Text(isCompact ? 'Keluar' : 'Keluar'),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: c.ink,
              backgroundColor: c.cardBg,
              onRefresh: _loadAll,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 26, hPad, 48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Kelola Barang & Jadwal',
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Masuk sebagai ${widget.session.admin.fullName} (@${widget.session.admin.username})',
                                    style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
                                  ),
                                ],
                              ),
                              if (_activeTab == 0)
                                FilledButton.icon(
                                  onPressed: () => _createOrEditReport(),
                                  icon: const Icon(Icons.add_rounded, size: 19),
                                  label: const Text('Tambah Barang'),
                                )
                              else if (_activeTab == 2)
                                FilledButton.icon(
                                  onPressed: _createHandover,
                                  icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
                                  label: const Text('Catat Serah Terima'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          _KpiRow(stats: _stats),
                          const SizedBox(height: 24),
                          PillSegmentedBar(
                            labels: [
                              'Laporan & Moderasi (${_reports.length})',
                              'Jadwal Ketemuan (${_appointments.length})',
                              'Riwayat Serah Terima (${_handovers.length})',
                            ],
                            selectedIndex: _activeTab,
                            onChanged: (i) => setState(() => _activeTab = i),
                          ),
                          const SizedBox(height: 20),
                          if (_loading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (_error != null)
                            EmptyStateCard(
                              icon: Icons.error_outline_rounded,
                              title: 'Gagal memuat data Admin',
                              description: _error!,
                              actionLabel: 'Muat Ulang',
                              onAction: _loadAll,
                            )
                          else if (_activeTab == 0)
                            _buildReportsTab(context)
                          else if (_activeTab == 1)
                            _buildAppointmentsTab(context)
                          else
                            _buildHandoversTab(context),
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

  Widget _buildReportsTab(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    if (_reports.isEmpty) {
      return EmptyStateCard(
        icon: Icons.inventory_2_outlined,
        title: 'Belum ada data barang',
        description: 'Tambahkan barang temuan baru atau tunggu laporan kehilangan dari pengguna.',
        actionLabel: 'Tambah Barang',
        onAction: () => _createOrEditReport(),
      );
    }

    return Column(
      children: _reports.map((report) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: !report.isPublished
                  ? (c.isDark ? const Color(0xFF92400E) : const Color(0xFFF59E0B))
                  : c.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge.forReport(report.status, isDark: c.isDark, compact: true),
                      StatusBadge(
                        label: report.isPublished ? 'Publik' : 'Menunggu Moderasi',
                        foreground: report.isPublished
                            ? (c.isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46))
                            : (c.isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E)),
                        background: report.isPublished
                            ? (c.isDark ? const Color(0xFF063A2B) : const Color(0xFFD1FAE5))
                            : (c.isDark ? const Color(0xFF3B2406) : const Color(0xFFFEF3C7)),
                        compact: true,
                      ),
                      Text(
                        report.reportCode,
                        style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
                      ),
                    ],
                  ),
                  DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: c.stageBg,
                        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                        border: Border.all(color: c.border),
                      ),
                      child: DropdownButton<ReportStatus>(
                        value: report.status,
                        isDense: true,
                        style: TextStyle(fontSize: 12.5, color: c.ink, fontWeight: FontWeight.w500),
                        dropdownColor: c.cardBg,
                        items: ReportStatus.values
                            .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                            .toList(),
                        onChanged: (next) {
                          if (next != null && next != report.status) {
                            _changeReportStatus(report, next);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                report.itemName,
                style: theme.textTheme.titleMedium?.copyWith(color: c.ink, fontSize: 16.5),
              ),
              const SizedBox(height: 4),
              Text(
                report.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  Text(
                    'Lokasi: ${report.location}',
                    style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
                  ),
                  Text(
                    'Tanggal: ${DateFormatters.formatShortDate(report.eventDate)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
                  ),
                  if (report.privateContact != null && report.privateContact!.isNotEmpty)
                    Text(
                      'Kontak Privat: ${report.privateContact}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!report.isPublished)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                      onPressed: () => _togglePublish(report),
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('Setujui & Tampilkan'),
                    )
                  else
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                      onPressed: () => _togglePublish(report),
                      child: const Text('Sembunyikan'),
                    ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                    onPressed: () => _createOrEditReport(report),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Ubah'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: c.isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () => _deleteReport(report),
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('Hapus'),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAppointmentsTab(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    if (_appointments.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.event_outlined,
        title: 'Belum ada permintaan jadwal',
        description:
            'Saat pengguna mengajukan jadwal ketemuan pada barang berstatus Ditemukan, permintaannya muncul di sini.',
      );
    }

    return Column(
      children: _appointments.map((appt) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge.forAppointment(appt.status, isDark: c.isDark),
                  Text(
                    '${DateFormatters.formatShortDate(appt.scheduledDate)}  ·  ${DateFormatters.formatTimeLabel(appt.scheduledTime)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                appt.itemName,
                style: theme.textTheme.titleMedium?.copyWith(color: c.ink),
              ),
              const SizedBox(height: 4),
              Text(
                '${appt.reportCode}  ·  Pemohon: ${appt.requesterAlias}',
                style: theme.textTheme.bodySmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 4),
              Text(
                'Kontak Privat: ${appt.privateContact}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: c.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (appt.notes != null && appt.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Catatan: ${appt.notes}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
                ),
              ],
              if (appt.status != AppointmentStatus.selesai &&
                  appt.status != AppointmentStatus.dibatalkan) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (appt.status == AppointmentStatus.menunggu)
                      FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                        onPressed: () =>
                            _updateAppointment(appt, AppointmentStatus.disetujui),
                        child: const Text('Setujui Jadwal'),
                      ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                      onPressed: () =>
                          _updateAppointment(appt, AppointmentStatus.selesai),
                      child: const Text('Tandai Selesai'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor:
                            c.isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
                        minimumSize: const Size(0, 42),
                      ),
                      onPressed: () =>
                          _updateAppointment(appt, AppointmentStatus.dibatalkan),
                      child: const Text('Batalkan'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  /// Riwayat Serah Terima sederhana — sengaja TANPA kolom foto.
  Widget _buildHandoversTab(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    if (_handovers.isEmpty) {
      return EmptyStateCard(
        icon: Icons.fact_check_outlined,
        title: 'Belum ada riwayat serah terima',
        description:
            'Pencatatan administrasi sederhana tanpa foto: tanggal, barang, penemu, penerima, dan petugas Admin.',
        actionLabel: 'Catat Serah Terima',
        onAction: _createHandover,
      );
    }

    return Column(
      children: _handovers.map((rec) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      rec.itemName,
                      style: theme.textTheme.titleMedium?.copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormatters.formatDateTime(rec.handoverDate),
                    style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                rec.reportCode,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: c.subtle,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  _CompactFact(label: 'Penemu', value: rec.finderName),
                  _CompactFact(label: 'Penerima', value: rec.receiverName),
                  _CompactFact(label: 'Petugas Admin', value: rec.adminName),
                ],
              ),
              if (rec.notes != null && rec.notes!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  rec.notes!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Menunggu Moderasi', stats.pendingModeration.toString()),
      ('Barang Ditemukan', stats.foundActive.toString()),
      ('Jadwal Menunggu', stats.pendingAppointments.toString()),
      ('Dikembalikan', stats.returnedCount.toString()),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 780 ? 4 : 2;
        const spacing = 12.0;
        final width = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.map((item) {
            final c = context.campus;
            final theme = Theme.of(context);
            return SizedBox(
              width: width,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.$2,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: c.ink,
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.$1,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _CompactFact extends StatelessWidget {
  const _CompactFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: c.subtle),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 13.5, color: c.ink, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _HandoverInput {
  const _HandoverInput({
    required this.reportId,
    required this.finderName,
    required this.receiverName,
    required this.handoverDate,
    required this.markAsReturned,
    this.notes,
  });

  final int reportId;
  final String finderName;
  final String receiverName;
  final String handoverDate;
  final String? notes;
  final bool markAsReturned;
}

class _HandoverDialog extends StatefulWidget {
  const _HandoverDialog({required this.reports});

  final List<Report> reports;

  @override
  State<_HandoverDialog> createState() => _HandoverDialogState();
}

class _HandoverDialogState extends State<_HandoverDialog> {
  final _formKey = GlobalKey<FormState>();
  final _finderController = TextEditingController();
  final _receiverController = TextEditingController();
  final _notesController = TextEditingController();

  late int _reportId;
  DateTime _selectedDate = DateTime.now();
  bool _markReturned = true;

  @override
  void initState() {
    super.initState();
    final preferred = widget.reports.where(
      (r) => r.status == ReportStatus.ditemukan || r.status == ReportStatus.diproses,
    );
    _reportId = (preferred.isNotEmpty ? preferred.first : widget.reports.first).id;
  }

  @override
  void dispose() {
    _finderController.dispose();
    _receiverController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Catat Serah Terima',
                    style: theme.textTheme.titleLarge?.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Administrasi sederhana tanpa lampiran foto.',
                    style: theme.textTheme.bodySmall?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<int>(
                    initialValue: _reportId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Pilih Barang'),
                    items: widget.reports
                        .map(
                          (r) => DropdownMenuItem(
                            value: r.id,
                            child: Text(
                              '${r.itemName} (${r.reportCode})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _reportId = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _finderController,
                    decoration: const InputDecoration(labelText: 'Nama Penemu'),
                    validator: (v) =>
                        (v == null || v.trim().length < 2) ? 'Nama penemu wajib diisi.' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _receiverController,
                    decoration: const InputDecoration(labelText: 'Nama Penerima'),
                    validator: (v) =>
                        (v == null || v.trim().length < 2) ? 'Nama penerima wajib diisi.' : null,
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime.now().add(const Duration(days: 7)),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    borderRadius: BorderRadius.circular(AppTokens.radiusControl),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Serah Terima',
                        suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                      ),
                      child: Text(
                        DateFormatters.formatShortDate(
                          DateFormatters.toApiDate(_selectedDate),
                        ),
                        style: TextStyle(color: c.ink, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _markReturned,
                    onChanged: (v) => setState(() => _markReturned = v ?? true),
                    title: Text(
                      'Ubah status barang menjadi Dikembalikan',
                      style: TextStyle(fontSize: 13.5, color: c.ink),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          Navigator.of(context).pop(
                            _HandoverInput(
                              reportId: _reportId,
                              finderName: _finderController.text.trim(),
                              receiverName: _receiverController.text.trim(),
                              handoverDate: DateFormatters.toApiDate(_selectedDate),
                              notes: _notesController.text.trim(),
                              markAsReturned: _markReturned,
                            ),
                          );
                        },
                        child: const Text('Simpan Riwayat'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
