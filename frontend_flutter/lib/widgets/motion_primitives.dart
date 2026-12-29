import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../theme/app_tokens.dart';

/// One-shot entrance strictly honoring the Amicro < 300ms budget.
/// Stagger delay is clamped to <= 50ms so entire grids finish fast.
class QuickEntrance extends StatefulWidget {
  const QuickEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 10,
  });

  final Widget child;
  final int index;
  final double offsetY;

  @override
  State<QuickEntrance> createState() => _QuickEntranceState();
}

class _QuickEntranceState extends State<QuickEntrance> {
  bool _visible = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index * 15).clamp(0, 45);
    if (delayMs == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _visible = true);
      });
    } else {
      _timer = Timer(Duration(milliseconds: delayMs), () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) return widget.child;

    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: AppTokens.durationEnter,
      curve: AppTokens.curveEaseOutExpo,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : Offset(0, widget.offsetY / 100),
        duration: AppTokens.durationEnter,
        curve: AppTokens.curveEaseOutExpo,
        child: widget.child,
      ),
    );
  }
}
