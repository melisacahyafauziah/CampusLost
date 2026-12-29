import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_feedback.dart';
import '../widgets/campus_header.dart';
import '../widgets/motion_primitives.dart';
import '../widgets/report_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onToggleTheme,
    required this.onOpenLostForm,
    required this.onOpenDetail,
    required this.onOpenAdmin,
    required this.isAdminLoggedIn,
    this.reportService,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback onOpenLostForm;
  final ValueChanged<Report> onOpenDetail;
  final VoidCallback onOpenAdmin;
  final bool isAdminLoggedIn;
  final ReportService? reportService;

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  late final ReportService _reportService;
  List<Report> _reports = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reportService = widget.reportService ?? ReportService();
    refresh();
  }

  Future<void> refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final items = await _reportService.fetchPublicReports();
      if (!mounted) return;
      setState(() {
        _reports = items;
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 600;
    final hPad = screenWidth >= AppTokens.breakpointDesktop
        ? 40.0
        : (screenWidth >= AppTokens.breakpointTablet ? 28.0 : 18.0);

    final foundCount = _reports.where((r) => r.status == ReportStatus.ditemukan).length;
    final lostCount = _reports.where((r) => r.status == ReportStatus.hilang).length;

    return Scaffold(
      body: Column(
        children: [
          CampusHeader(
            onToggleTheme: widget.onToggleTheme,
            onLogoTap: refresh,
            trailing: OutlinedButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                widget.onOpenAdmin();
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: EdgeInsets.symmetric(horizontal: isCompact ? 14 : 18),
              ),
              child: Text(widget.isAdminLoggedIn ? 'Panel Admin' : 'Masuk Admin'),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: c.ink,
              backgroundColor: c.cardBg,
              onRefresh: refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(hPad, isCompact ? 28 : 44, hPad, 24),
                          child: QuickEntrance(
                            child: _HeroSection(
                              totalCount: _reports.length,
                              foundCount: foundCount,
                              lostCount: lostCount,
                              loading: _loading,
                              hasError: _error != null,
                              isCompact: isCompact,
                              onOpenLostForm: widget.onOpenLostForm,
                              onRefresh: refresh,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: Divider(height: 1, color: c.border),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 26, hPad, 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Pengumuman & Status Laporan',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: c.ink,
                                    fontSize: isCompact ? 18 : 20,
                                  ),
                                ),
                              ),
                              if (!_loading && _error == null)
                                Text(
                                  '${_reports.length} barang',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: c.subtle,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 48),
                          child: _buildCatalogBody(context),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppTokens.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 36),
                          child: Column(
                            children: [
                              Divider(height: 1, color: c.border),
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'CampusLost · Verifikasi kepemilikan dilakukan tatap muka oleh petugas Admin.',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: c.subtle,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogBody(BuildContext context) {
    final c = context.campus;

    if (_loading) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final cols = _columnCount(constraints.maxWidth);
          const spacing = 20.0;
          final itemWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
          final stageHeight = (itemWidth - 24) * 10 / 16;

          return Wrap(
            spacing: spacing,
            runSpacing: 24,
            children: List.generate(
              cols * 2,
              (_) => SizedBox(
                width: itemWidth,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: stageHeight.clamp(120, 260),
                        decoration: BoxDecoration(
                          color: c.stageBg,
                          borderRadius: BorderRadius.circular(AppTokens.radiusStage),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: itemWidth * 0.62,
                        height: 14,
                        decoration: BoxDecoration(
                          color: c.stageBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: itemWidth * 0.85,
                        height: 11,
                        decoration: BoxDecoration(
                          color: c.stageBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    if (_error != null) {
      return EmptyStateCard(
        icon: Icons.cloud_off_outlined,
        title: 'Pengumuman belum dapat dimuat',
        description: _error!,
        actionLabel: 'Coba Muat Ulang',
        onAction: refresh,
      );
    }

    if (_reports.isEmpty) {
      return EmptyStateCard(
        icon: Icons.inventory_2_outlined,
        title: 'Belum ada pengumuman aktif',
        description:
            'Daftar barang temuan dan laporan kehilangan yang sudah dimoderasi Admin akan tampil di sini.',
        actionLabel: 'Lapor Barang Hilang',
        onAction: widget.onOpenLostForm,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = _columnCount(constraints.maxWidth);
        final spacing = cols == 3 ? 24.0 : 18.0;
        final itemWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final stageHeight = ((itemWidth - 24).clamp(160.0, 600.0)) * 10 / 16;
        final footerHeight = (132.0 * textScale).clamp(132.0, 190.0);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _reports.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 26,
            mainAxisExtent: stageHeight + footerHeight + 24,
          ),
          itemBuilder: (context, index) {
            final report = _reports[index];
            return QuickEntrance(
              index: index,
              child: ReportCard(
                report: report,
                onTap: () => widget.onOpenDetail(report),
              ),
            );
          },
        );
      },
    );
  }

  int _columnCount(double width) {
    if (width >= 1000) return 3;
    if (width >= 620) return 2;
    return 1;
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.totalCount,
    required this.foundCount,
    required this.lostCount,
    required this.loading,
    required this.hasError,
    required this.isCompact,
    required this.onOpenLostForm,
    required this.onRefresh,
  });

  final int totalCount;
  final int foundCount;
  final int lostCount;
  final bool loading;
  final bool hasError;
  final bool isCompact;
  final VoidCallback onOpenLostForm;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    final statusSummary = loading
        ? 'Memuat data pengumuman kampus...'
        : (hasError
            ? 'Menunggu koneksi ke layanan CampusLost.'
            : '$foundCount barang siap diklaim  ·  $lostCount laporan kehilangan  ·  Tanpa perlu login');

    final copyBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Barang Hilang &\nTemuan Kampus',
          style: theme.textTheme.displaySmall?.copyWith(
            color: c.ink,
            fontSize: isCompact ? 32 : 42,
            letterSpacing: isCompact ? -0.9 : -1.25,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Pantau status barang temuan dan kirim laporan kehilangan dengan kontak privat yang hanya dapat dilihat Admin.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: c.muted,
              fontSize: isCompact ? 14.5 : 15.5,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: hasError
                    ? const Color(0xFFD97706)
                    : (c.isDark ? const Color(0xFF34D399) : const Color(0xFF059669)),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                statusSummary,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: c.subtle,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    final actions = Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            onOpenLostForm();
          },
          icon: const Icon(Icons.add_rounded, size: 19),
          label: const Text('Lapor Barang Hilang'),
        ),
        IconButton.outlined(
          tooltip: 'Muat Ulang',
          onPressed: () {
            HapticFeedback.lightImpact();
            onRefresh();
          },
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            side: BorderSide(color: c.borderHover),
          ),
          icon: Icon(Icons.refresh_rounded, size: 20, color: c.ink),
        ),
      ],
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          copyBlock,
          const SizedBox(height: 22),
          actions,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: copyBlock),
        const SizedBox(width: 24),
        actions,
      ],
    );
  }
}
