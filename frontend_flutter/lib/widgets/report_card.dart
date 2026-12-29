import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/report.dart';
import '../theme/app_tokens.dart';
import '../utils/date_formatters.dart';
import 'image_stage.dart';
import 'status_badge.dart';

/// Amicro Minimal Expanded Card:
/// - Clean rounded 16:10 visual stage (no text clutter overlaid on image)
/// - Minimal footer: item name, status badge, short description, location & date
/// - Subtle 2px hover lift & 1.025 image zoom (< 250ms)
class ReportCard extends StatefulWidget {
  const ReportCard({
    super.key,
    required this.report,
    required this.onTap,
  });

  final Report report;
  final VoidCallback onTap;

  @override
  State<ReportCard> createState() => _ReportCardState();
}

class _ReportCardState extends State<ReportCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);
    final r = widget.report;
    final lift = _pressed ? 0.0 : (_hovered ? -2.0 : 0.0);
    final scale = _pressed ? 0.988 : 1.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: AppTokens.durationFast,
          curve: AppTokens.curveEaseOutExpo,
          transform: Matrix4.identity()
            ..translateByDouble(0.0, lift, 0.0, 1.0)
            ..scaleByDouble(scale, scale, 1.0, 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            border: Border.all(
              color: _hovered ? c.borderHover : c.border,
            ),
            boxShadow: c.cardShadow,
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImageStage(
                itemName: r.itemName,
                imageUrl: r.imageUrl,
                zoomScale: _hovered ? 1.028 : 1.0,
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            r.itemName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 16.5,
                              color: c.ink,
                              letterSpacing: -0.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge.forReport(
                          r.status,
                          isDark: c.isDark,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      r.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        color: c.muted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 14,
                          color: c.subtle,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${r.location}  ·  ${DateFormatters.formatShortDate(r.eventDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: c.subtle,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
