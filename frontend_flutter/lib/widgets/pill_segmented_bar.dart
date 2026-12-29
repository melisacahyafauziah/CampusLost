import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../theme/app_tokens.dart';

/// Amicro Pill Navigation Bar (digunakan pada Panel Admin).
class PillSegmentedBar extends StatelessWidget {
  const PillSegmentedBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: c.pillTrack,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(labels.length, (i) {
            final active = i == selectedIndex;
            return GestureDetector(
              onTap: () {
                if (!active) {
                  HapticFeedback.selectionClick();
                  onChanged(i);
                }
              },
              child: AnimatedContainer(
                duration: AppTokens.durationFast,
                curve: AppTokens.curveEaseOutExpo,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                constraints: const BoxConstraints(minHeight: 42),
                decoration: BoxDecoration(
                  color: active ? c.pillActive : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  boxShadow: active && !c.isDark
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? c.ink : c.muted,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
