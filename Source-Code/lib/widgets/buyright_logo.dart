import 'package:material_ui/material_ui.dart';

class BuyRightLogo extends StatelessWidget {
  const BuyRightLogo({
    super.key,
    this.size = 88,
    this.showBrandText = true,
  });

  final double size;
  final bool showBrandText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final badgeRadius = size * 0.28;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.primary,
                const Color(0xFF1D4E7A),
              ],
            ),
            borderRadius: BorderRadius.circular(badgeRadius),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.directions_car_filled_rounded,
                size: size * 0.54,
                color: Colors.white,
              ),
              Positioned(
                right: size * 0.12,
                bottom: size * 0.12,
                child: Container(
                  padding: EdgeInsets.all(size * 0.04),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF59E0B),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified_rounded,
                    size: size * 0.18,
                    color: const Color(0xFF0F2942),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showBrandText) ...[
          const SizedBox(height: 16),
          Text(
            'BuyRight Auto',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: colors.secondary,
                ),
          ),
        ],
      ],
    );
  }
}
