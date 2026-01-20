import 'package:flutter/material.dart';

/// A premium verified badge widget that indicates a store has been verified.
/// Can be displayed in different sizes and styles.
class VerifiedBadge extends StatelessWidget {
  /// The size of the badge: 'small', 'medium', or 'large'
  final String size;

  /// Whether to show the label text alongside the icon
  final bool showLabel;

  /// Custom label text (defaults to 'Terverifikasi')
  final String? label;

  const VerifiedBadge({
    super.key,
    this.size = 'medium',
    this.showLabel = true,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    // Size configurations
    final config = _getSizeConfig();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: config['paddingH']!,
        vertical: config['paddingV']!,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF10B981).withValues(alpha: 0.15), // Emerald green
            const Color(0xFF059669).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(config['borderRadius']!),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Verified icon with gradient effect
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF059669)],
            ).createShader(bounds),
            child: Icon(
              Icons.verified_rounded,
              size: config['iconSize'],
              color: Colors.white,
            ),
          ),
          if (showLabel) ...[
            SizedBox(width: config['spacing']),
            Text(
              label ?? 'Terverifikasi',
              style: TextStyle(
                color: const Color(0xFF059669),
                fontSize: config['fontSize'],
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Map<String, double> _getSizeConfig() {
    switch (size) {
      case 'small':
        return {
          'iconSize': 12.0,
          'fontSize': 9.0,
          'paddingH': 6.0,
          'paddingV': 3.0,
          'spacing': 3.0,
          'borderRadius': 6.0,
        };
      case 'large':
        return {
          'iconSize': 20.0,
          'fontSize': 14.0,
          'paddingH': 12.0,
          'paddingV': 6.0,
          'spacing': 6.0,
          'borderRadius': 12.0,
        };
      case 'medium':
      default:
        return {
          'iconSize': 14.0,
          'fontSize': 11.0,
          'paddingH': 8.0,
          'paddingV': 4.0,
          'spacing': 4.0,
          'borderRadius': 8.0,
        };
    }
  }
}

/// A compact verified icon for inline use (e.g., next to store name)
class VerifiedIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const VerifiedIcon({
    super.key,
    this.size = 16.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.3),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10B981), Color(0xFF059669)],
        ).createShader(bounds),
        child: Icon(
          Icons.verified_rounded,
          size: size,
          color: color ?? Colors.white,
        ),
      ),
    );
  }
}
