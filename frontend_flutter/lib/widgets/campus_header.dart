import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../theme/app_tokens.dart';

class CampusHeader extends StatelessWidget {
  const CampusHeader({
    super.key,
    required this.onToggleTheme,
    this.onLogoTap,
    this.trailing,
    this.showBackButton = false,
    this.pageTitle,
  });

  final VoidCallback onToggleTheme;
  final VoidCallback? onLogoTap;
  final Widget? trailing;
  final bool showBackButton;
  final String? pageTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: c.pageBg,
        border: Border(
          bottom: BorderSide(color: c.border.withValues(alpha: 0.7)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: _horizontalPadding(MediaQuery.sizeOf(context).width),
                vertical: 12,
              ),
              child: Row(
                children: [
                  if (showBackButton) ...[
                    _HeaderIconButton(
                      tooltip: 'Kembali',
                      icon: Icons.arrow_back_rounded,
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).maybePop();
                      },
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: InkWell(
                      onTap: onLogoTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const _BrandMark(),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                pageTitle ?? 'CampusLost',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.4,
                                  color: c.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIconButton(
                    tooltip: c.isDark ? 'Tema Terang' : 'Tema Gelap',
                    icon: c.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onToggleTheme();
                    },
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static double _horizontalPadding(double width) {
    if (width >= AppTokens.breakpointDesktop) return 40;
    if (width >= AppTokens.breakpointTablet) return 28;
    return 18;
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final fg = c.isDark ? AppTokens.lightInk : Colors.white;

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: c.ink,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(16, 16),
          painter: _ArcDotPainter(color: fg),
        ),
      ),
    );
  }
}

class _ArcDotPainter extends CustomPainter {
  const _ArcDotPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      0.55,
      4.9,
      false,
      stroke,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      2.1,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcDotPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
            border: Border.all(color: c.border),
          ),
          child: Icon(icon, size: 19, color: c.ink),
        ),
      ),
    );
  }
}
