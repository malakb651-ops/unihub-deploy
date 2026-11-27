import 'package:material_ui/material_ui.dart';

import '../assistant_design.dart';

/// Displays the 3D UniMind AI robot mascot with a subtle cyan glow ring.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({
    super.key,
    this.size = 44,
    this.showGlow = false,
    this.assetPath = defaultAssetPath,
  });

  final double size;
  final bool showGlow;
  final String assetPath;

  static const String defaultAssetPath = 'assets/images/unimind_robot.jpg';

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.30);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AssistantDesign.canvasTop,
        borderRadius: radius,
        border: Border.all(
          color: AssistantDesign.accentCyan.withValues(
            alpha: showGlow ? 0.85 : 0.45,
          ),
          width: showGlow ? 2.2 : 1.5,
        ),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AssistantDesign.accentCyan.withValues(alpha: 0.35),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.smart_toy_rounded,
            color: AssistantDesign.accentCyan,
            size: size * 0.55,
          ),
        ),
      ),
    );
  }
}
