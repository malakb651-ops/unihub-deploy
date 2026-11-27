import 'package:material_ui/material_ui.dart';

import '../assistant_controller.dart';
import '../assistant_design.dart';
import '../assistant_strings.dart';

/// Glowing status pill: Ready, Listening, Thinking or Speaking.
class AssistantStatusPill extends StatelessWidget {
  const AssistantStatusPill({
    super.key,
    required this.status,
    this.strings = const AssistantStrings(isArabic: true),
  });

  final AssistantStatus status;
  final AssistantStrings strings;

  String get _label {
    switch (status) {
      case AssistantStatus.ready:
        return strings.statusReady;
      case AssistantStatus.listening:
        return strings.statusListening;
      case AssistantStatus.thinking:
        return strings.statusThinking;
      case AssistantStatus.speaking:
        return strings.statusSpeaking;
    }
  }

  Color get _color {
    switch (status) {
      case AssistantStatus.ready:
        return AssistantDesign.statusReady;
      case AssistantStatus.listening:
        return AssistantDesign.statusListening;
      case AssistantStatus.thinking:
        return AssistantDesign.statusThinking;
      case AssistantStatus.speaking:
        return AssistantDesign.statusSpeaking;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 8),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _label,
            style: const TextStyle(
              color: AssistantDesign.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
