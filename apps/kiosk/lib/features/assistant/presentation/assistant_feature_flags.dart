/// Compile-time rollout switches for UniMind changes.
/// Every new behavior stays off until explicitly enabled for device testing.
abstract final class AssistantFeatureFlags {
  static const bool persistConversationAcrossRoutes = bool.fromEnvironment(
    'UNIMIND_SESSION_CONVERSATION',
    defaultValue: false,
  );

  static const bool stopGeneration = bool.fromEnvironment(
    'UNIMIND_STOP_GENERATION',
    defaultValue: false,
  );

  static const bool structuredReplyMetadata = bool.fromEnvironment(
    'UNIMIND_STRUCTURED_REPLY',
    defaultValue: false,
  );

  static const bool longerInputTimeout = bool.fromEnvironment(
    'UNIMIND_LONGER_INPUT_TIMEOUT',
    defaultValue: false,
  );
}
