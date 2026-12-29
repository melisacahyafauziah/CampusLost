import 'package:material_ui/material_ui.dart';
import '../theme/app_tokens.dart';

/// Clean visual stage canvas (16:10) matching Amicro's borderless rounded frame.
/// Keeps the visual surface pure without caption overlays.
class ImageStage extends StatelessWidget {
  const ImageStage({
    super.key,
    required this.itemName,
    this.imageUrl,
    this.aspectRatio = 16 / 10,
    this.zoomScale = 1.0,
    this.borderRadius = AppTokens.radiusStage,
  });

  final String itemName;
  final String? imageUrl;
  final double aspectRatio;
  final double zoomScale;
  final double borderRadius;

  IconData _pickIconForItem(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('kunci')) return Icons.key_outlined;
    if (lower.contains('dompet') || lower.contains('kartu')) {
      return Icons.account_balance_wallet_outlined;
    }
    if (lower.contains('botol') || lower.contains('tumbler')) {
      return Icons.water_drop_outlined;
    }
    if (lower.contains('kacamata')) return Icons.visibility_outlined;
    if (lower.contains('jaket') || lower.contains('baju') || lower.contains('topi')) {
      return Icons.checkroom_outlined;
    }
    if (lower.contains('payung')) return Icons.umbrella_outlined;
    if (lower.contains('kalkulator')) return Icons.calculate_outlined;
    if (lower.contains('flashdisk') || lower.contains('usb') || lower.contains('charger')) {
      return Icons.usb_outlined;
    }
    if (lower.contains('laptop') || lower.contains('hp') || lower.contains('ponsel')) {
      return Icons.devices_outlined;
    }
    if (lower.contains('buku') || lower.contains('catatan')) {
      return Icons.menu_book_outlined;
    }
    if (lower.contains('tas') || lower.contains('ransel')) {
      return Icons.backpack_outlined;
    }
    return Icons.inventory_2_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          decoration: BoxDecoration(
            color: c.stageBg,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: AnimatedScale(
            scale: zoomScale,
            duration: AppTokens.durationNormal,
            curve: AppTokens.curveEaseOutExpo,
            child: hasImage
                ? Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return _StudioPlaceholder(
                        icon: _pickIconForItem(itemName),
                        isLoading: true,
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => _StudioPlaceholder(
                      icon: _pickIconForItem(itemName),
                    ),
                  )
                : _StudioPlaceholder(
                    icon: _pickIconForItem(itemName),
                  ),
          ),
        ),
      ),
    );
  }
}

class _StudioPlaceholder extends StatelessWidget {
  const _StudioPlaceholder({
    required this.icon,
    this.isLoading = false,
  });

  final IconData icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.15),
          radius: 0.95,
          colors: c.isDark
              ? const [Color(0xFF1A1A1A), Color(0xFF0D0D0D)]
              : const [Color(0xFFFFFFFF), Color(0xFFECEFF2)],
        ),
      ),
      child: Center(
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.subtle,
                ),
              )
            : Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: c.isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.045),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.border),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: c.muted,
                ),
              ),
      ),
    );
  }
}
