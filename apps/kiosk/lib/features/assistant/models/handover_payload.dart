import 'dart:math';

import 'assistant_reply.dart';
import 'campus_location.dart';

/// Temporary, privacy-safe payload for continuing a kiosk result on mobile.
class HandoverPayload {
  HandoverPayload({
    required this.token,
    required this.title,
    required this.summary,
    required this.expiresAt,
    required this.qrData,
    this.location,
    this.suggestedAction,
  });

  final String token;
  final String title;
  final String summary;
  final DateTime expiresAt;
  final String qrData;
  final CampusLocation? location;
  final AssistantAction? suggestedAction;

  static const String _handoverBaseUrl = String.fromEnvironment(
    'HANDOVER_BASE_URL',
    defaultValue: '',
  );

  factory HandoverPayload.fromReply({
    required String replyText,
    required bool isArabic,
    CampusLocation? location,
    AssistantAction? suggestedAction,
    Duration ttl = const Duration(minutes: 5),
  }) {
    final token = _generateToken();
    final expiresAt = DateTime.now().add(ttl);

    final title =
        location?.name ??
        suggestedAction?.label(isArabic: isArabic) ??
        (isArabic
            ? '\u{0645}\u{0644}\u{062E}\u{0635} \u{0625}\u{062C}\u{0627}\u{0628}\u{0629} UniMind AI'
            : 'UniMind AI Result');

    final compactSummary = replyText.trim().length > 220
        ? '${replyText.trim().substring(0, 217)}...'
        : replyText.trim();

    // Use a deep-link format for the Student App.
    // Backend resolution will be added later.
    final qrData = _handoverBaseUrl.isNotEmpty
        ? '$_handoverBaseUrl/handover/$token'
        : 'unihub://handover/$token';

    return HandoverPayload(
      token: token,
      title: title,
      summary: compactSummary,
      expiresAt: expiresAt,
      qrData: qrData,
      location: location,
      suggestedAction: suggestedAction,
    );
  }

  static String _generateToken() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    final code = List.generate(
      6,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
    return 'UH-$code';
  }
}
