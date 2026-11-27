import 'package:material_ui/material_ui.dart';

/// Dark Futuristic AI Kiosk design tokens for UniMind AI (15.6" Full HD).
abstract final class AssistantDesign {
  // Spacing (8 pt grid).
  static const double space1 = 8;
  static const double space2 = 16;
  static const double space3 = 24;

  // Radii.
  static const double panelRadius = 22;
  static const double controlRadius = 16;
  static const double chipRadius = 14;

  // Touch sizes.
  static const double touchTarget = 64;
  static const double chipMinHeight = 56;
  static const double actionMinHeight = 46;

  // Text sizes.
  static const double textTitle = 28;
  static const double textHeading = 22;
  static const double textBody = 19;
  static const double textChip = 17;
  static const double textMeta = 13;

  // Dark Midnight Navy & Glowing Cyan-Teal Palette (matches UniMind Robot).
  static const Color canvasTop = Color(0xFF0A1428);
  static const Color canvasBottom = Color(0xFF050A14);
  static const Color panelSurface = Color(0xFF0F1B30);
  static const Color panelElevated = Color(0xFF162642);
  static const Color panelBorder = Color(0xFF22395E);

  static const Color accentCyan = Color(0xFF22D3EE);
  static const Color accentTeal = Color(0xFF14B8A6);
  static const Color userBubbleStart = Color(0xFF0284C7);
  static const Color userBubbleEnd = Color(0xFF0D9488);

  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);

  // Status colours (header pill and microphone).
  static const Color statusReady = Color(0xFF14B8A6);
  static const Color statusListening = Color(0xFFEF4444);
  static const Color statusThinking = Color(0xFFF59E0B);
  static const Color statusSpeaking = Color(0xFF38BDF8);

  // Error bubble.
  static const Color errorSurface = Color(0xFF2B141A);
  static const Color errorBorder = Color(0xFF7F1D1D);
  static const Color errorText = Color(0xFFFCA5A5);

  static const LinearGradient canvasGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [canvasTop, canvasBottom],
  );

  static const LinearGradient userBubbleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [userBubbleStart, userBubbleEnd],
  );
}
