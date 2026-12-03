import 'package:material_ui/material_ui.dart';

import '../models/assistant_reply.dart';
import '../models/chat_message.dart';
import '../models/handover_payload.dart';
import 'assistant_controller.dart';
import 'assistant_feature_flags.dart';
import 'assistant_design.dart';
import 'assistant_strings.dart';
import 'widgets/assistant_avatar.dart';
import 'widgets/chat_input_field.dart';
import 'widgets/chat_message_bubble.dart';
import 'widgets/handover_qr_dialog.dart';
import 'widgets/typing_indicator.dart';

class ChatPanel extends StatefulWidget {
  final AssistantController controller;
  final VoidCallback? onUserActivity;

  const ChatPanel({super.key, required this.controller, this.onUserActivity});

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final ScrollController _scrollController = ScrollController();
  int _lastScrollKey = 0;

  void _openHandover(
    BuildContext context,
    ChatMessage message,
    AssistantReply? replyData,
    bool isArabic,
  ) {
    widget.onUserActivity?.call();
    HandoverPayload buildPayload() => HandoverPayload.fromReply(
      replyText: message.text,
      isArabic: isArabic,
      location: replyData?.suggestedLocation,
      suggestedAction: replyData?.suggestedAction,
    );

    showDialog<void>(
      context: context,
      builder: (_) => HandoverQrDialog(
        initialPayload: buildPayload(),
        isArabic: isArabic,
        onRegenerate: buildPayload,
      ),
    );
  }

  void _sendPrompt(String prompt) {
    final controller = widget.controller;
    if (controller.isLoading || controller.isListening) return;
    controller.sendTextMessage(prompt);
  }

  void _scrollToBottom() {
    void scroll() {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      scroll();

      Future<void>.delayed(const Duration(milliseconds: 260), scroll);
    });
  }

  String? _lastAssistantMessageId(List<ChatMessage> messages) {
    for (final message in messages.reversed) {
      if (!message.isFromUser) return message.id;
    }
    return null;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Sleek hero card featuring the 3D UniMind AI robot mascot.
  Widget _buildWelcomeSection(AssistantStrings strings) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AssistantDesign.panelElevated, AssistantDesign.canvasTop],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AssistantDesign.accentCyan.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const AssistantAvatar(size: 108, showGlow: true),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.welcomeTitle,
                  style: const TextStyle(
                    color: AssistantDesign.textPrimary,
                    fontSize: AssistantDesign.textTitle,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.welcomeSubtitle,
                  style: const TextStyle(
                    color: AssistantDesign.textSecondary,
                    fontSize: AssistantDesign.textChip,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPrompts({
    required AssistantStrings strings,
    required bool isDisabled,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AssistantDesign.space3),
        Text(
          strings.quickPromptsTitle,
          style: const TextStyle(
            color: AssistantDesign.textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Opacity(
          opacity: isDisabled ? 0.5 : 1,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: strings.quickPrompts.map((prompt) {
              return Material(
                color: AssistantDesign.panelElevated,
                borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
                child: InkWell(
                  borderRadius: BorderRadius.circular(
                    AssistantDesign.chipRadius,
                  ),
                  onTap: isDisabled ? null : () => _sendPrompt(prompt),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AssistantDesign.chipMinHeight,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AssistantDesign.chipRadius,
                      ),
                      border: Border.all(color: AssistantDesign.panelBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: AssistantDesign.accentCyan,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          prompt,
                          style: const TextStyle(
                            color: AssistantDesign.textPrimary,
                            fontSize: AssistantDesign.textChip,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildBubble({
    required ChatMessage message,
    required String? greetingId,
    required String? lastAssistantId,
    required AssistantStrings strings,
  }) {
    final controller = widget.controller;
    final isError = message.id == controller.errorMessageId;
    final isReply = !message.isFromUser && !isError && message.id != greetingId;
    final replyData = controller.replyFor(message.id);
    final isBusy =
        controller.isLoading || controller.isListening || controller.isSpeaking;

    return ChatMessageBubble(
      key: ValueKey(message.id),
      message: message,
      strings: strings,
      isError: isError,
      locationLabel:
          replyData?.suggestedLocation?.name ??
          (message.id == lastAssistantId
              ? controller.lastReply?.suggestedLocation?.name
              : null),
      onListen: isReply ? () => controller.speakMessage(message) : null,
      listenEnabled: !isBusy,
      isSpeaking:
          controller.isSpeaking && controller.speakingMessageId == message.id,
      onRetry: isError && controller.canRetry ? controller.retryLast : null,
      clarificationOptions: isReply
          ? (replyData?.clarificationOptions ?? const [])
          : const [],
      onSelectClarification: isReply
          ? (option) {
              if (controller.isLoading) return;
              controller.stopSpeaking();
              widget.onUserActivity?.call();
              controller.sendTextMessage(option);
            }
          : null,
      suggestedAction: isReply ? replyData?.suggestedAction : null,
      onActionTap: isReply
          ? (routeName) {
              controller.stopSpeaking();
              Navigator.of(context).pushNamed(routeName);
            }
          : null,
      onContinueOnPhone: isReply
          ? () => _openHandover(context, message, replyData, strings.isArabic)
          : null,
    );
  }

  Widget _buildPromptChip({required String prompt, required bool isDisabled}) {
    return Material(
      color: AssistantDesign.panelElevated,
      borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
        onTap: isDisabled ? null : () => _sendPrompt(prompt),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
            border: Border.all(color: AssistantDesign.panelBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AssistantDesign.accentCyan,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                prompt,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AssistantDesign.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPersistentQuickPrompts({
    required AssistantStrings strings,
    required bool isDisabled,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
      decoration: const BoxDecoration(
        color: AssistantDesign.canvasTop,
        border: Border(top: BorderSide(color: AssistantDesign.panelBorder)),
      ),
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1,
        child: SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: strings.quickPrompts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              return _buildPromptChip(
                prompt: strings.quickPrompts[index],
                isDisabled: isDisabled,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildListeningCaption(AssistantStrings strings) {
    if (!widget.controller.isListening) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AssistantDesign.space3,
        AssistantDesign.space1,
        AssistantDesign.space3,
        AssistantDesign.space1,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.mic,
            size: 20,
            color: AssistantDesign.statusListening,
          ),
          const SizedBox(width: 8),
          Text(
            strings.listeningCaption,
            style: const TextStyle(
              color: AssistantDesign.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final strings = controller.strings;
        final messages = controller.messages;
        final isWelcome = messages.length <= 1;

        final scrollKey = messages.length * 2 + (controller.isLoading ? 1 : 0);
        if (scrollKey != _lastScrollKey) {
          _lastScrollKey = scrollKey;
          if (!isWelcome) {
            _scrollToBottom();
          }
        }

        final greetingId = messages.isEmpty ? null : messages.first.id;
        final lastAssistantId = _lastAssistantMessageId(messages);

        return Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.all(AssistantDesign.space3),
                children: [
                  if (isWelcome) ...[
                    _buildWelcomeSection(strings),
                    _buildQuickPrompts(
                      strings: strings,
                      isDisabled:
                          controller.isLoading || controller.isListening,
                    ),
                  ] else ...[
                    for (final message in messages)
                      _buildBubble(
                        message: message,
                        greetingId: greetingId,
                        lastAssistantId: lastAssistantId,
                        strings: strings,
                      ),
                    if (controller.isLoading) const TypingIndicator(),
                  ],
                ],
              ),
            ),
            if (!isWelcome)
              _buildPersistentQuickPrompts(
                strings: strings,
                isDisabled: controller.isLoading || controller.isListening,
              ),
            _buildListeningCaption(strings),
            ChatInputField(
              strings: strings,
              onSend: controller.sendTextMessage,
              onVoiceSend: (text) {
                controller.sendTextMessage(text, autoSpeak: true);
              },
              onVoice: controller.listenToText,
              onUserActivity: widget.onUserActivity,
              onStopVoice: controller.stopVoiceListening,
              onStopGeneration: controller.stopGeneration,
              isGenerating:
                  controller.isLoading && AssistantFeatureFlags.stopGeneration,
              isBusy: controller.isLoading || controller.isListening,
              isListening: controller.isListening,
              isSpeaking: controller.isSpeaking,
            ),
          ],
        );
      },
    );
  }
}
