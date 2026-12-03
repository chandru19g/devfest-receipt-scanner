import 'package:material_ui/material_ui.dart';

/// The blue-to-violet gradient used for the hero cards and the logo.
///
/// Fixed colours (not from the theme) so it looks the same in light and dark
/// mode. Text and icons on it are always [onBrand].
const brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1A73E8), Color(0xFF5B5BEA), Color(0xFF8E5CF0)],
);

/// The colour for text and icons on [brandGradient].
const onBrand = Colors.white;

/// The small rounded logo next to the app title.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        gradient: brandGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.document_scanner, size: 19, color: onBrand),
    );
  }
}

/// A gradient card with soft decorative circles, for the top of a screen.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.icon});

  final Widget child;

  /// A large, faded icon in the corner.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final glow = onBrand.withValues(alpha: 0.08);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: brandGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: CircleAvatar(radius: 80, backgroundColor: glow),
          ),
          Positioned(
            right: 40,
            bottom: -60,
            child: CircleAvatar(radius: 60, backgroundColor: glow),
          ),
          if (icon != null)
            Positioned(
              right: 16,
              top: 16,
              child: Icon(
                icon,
                size: 44,
                color: onBrand.withValues(alpha: 0.35),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: onBrand),
              child: IconTheme.merge(
                data: IconThemeData(color: onBrand),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small translucent pill with a coloured dot, shown on a [HeroCard].
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.dotColor});

  final String label;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onBrand.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 4, backgroundColor: dotColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: onBrand,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small bold heading above a group of fields.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          letterSpacing: 1.1,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
