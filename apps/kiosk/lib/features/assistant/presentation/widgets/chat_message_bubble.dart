import 'package:material_ui/material_ui.dart';

import '../../models/chat_message.dart';
import '../assistant_design.dart';
import '../assistant_strings.dart';
import 'assistant_avatar.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    this.strings = const AssistantStrings(isArabic: true),
    this.isError = false,
    this.locationLabel,
    this.onListen,
    this.listenEnabled = true,
    this.isSpeaking = false,
    this.onRetry,
  });

  final ChatMessage message;
  final AssistantStrings strings;
  final bool isError;
  final String? locationLabel;
  final VoidCallback? onListen;
  final bool listenEnabled;
  final bool isSpeaking;
  final VoidCallback? onRetry;

  static const double _maxBubbleWidth = 560;
  static const double _bubbleRadius = 18;
  static const double _tailRadius = 4;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: isUser
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              const AssistantAvatar(size: 44),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  _buildBubble(isUser),
                  if (!isUser) _buildAssistantExtras(),
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(message.timestamp),
                    style: const TextStyle(
                      color: AssistantDesign.textSecondary,
                      fontSize: AssistantDesign.textMeta,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(bool isUser) {
    final radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(_bubbleRadius),
      topEnd: const Radius.circular(_bubbleRadius),
      bottomStart: Radius.circular(isUser ? _bubbleRadius : _tailRadius),
      bottomEnd: Radius.circular(isUser ? _tailRadius : _bubbleRadius),
    );

    if (isUser) {
      return Container(
        constraints: const BoxConstraints(maxWidth: _maxBubbleWidth),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          gradient: AssistantDesign.userBubbleGradient,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: AssistantDesign.accentTeal.withValues(alpha: 0.22),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: AssistantDesign.textBody,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: _maxBubbleWidth),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isError
            ? AssistantDesign.errorSurface
            : AssistantDesign.panelElevated,
        borderRadius: radius,
        border: Border.all(
          color: isError
              ? AssistantDesign.errorBorder
              : AssistantDesign.panelBorder,
        ),
      ),
      child: Text(
        message.text,
        style: TextStyle(
          color: isError
              ? AssistantDesign.errorText
              : AssistantDesign.textPrimary,
          fontSize: AssistantDesign.textBody,
          height: 1.55,
        ),
      ),
    );
  }

  Widget _buildAssistantExtras() {
    final label = locationLabel;
    final hasActions = onListen != null || onRetry != null;

    if (label == null && !hasActions) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) _buildLocationNote(label),
          if (label != null && hasActions) const SizedBox(height: 10),
          if (hasActions)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onListen != null)
                  _ActionButton(
                    icon: isSpeaking
                        ? Icons.stop_rounded
                        : Icons.volume_up_outlined,
                    label: isSpeaking
                        ? (strings.isArabic ? 'إيقاف القراءة' : 'Stop')
                        : strings.listenAction,
                    onPressed: (listenEnabled || isSpeaking) ? onListen : null,
                  ),
                if (onRetry != null)
                  _ActionButton(
                    icon: Icons.refresh,
                    label: strings.retryAction,
                    onPressed: onRetry,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLocationNote(String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.place_outlined,
          color: AssistantDesign.accentCyan,
          size: 20,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            strings.onTheMapLabel(label),
            style: const TextStyle(
              color: AssistantDesign.accentCyan,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  static String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, AssistantDesign.actionMinHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        foregroundColor: AssistantDesign.accentCyan,
        disabledForegroundColor: AssistantDesign.textSecondary.withValues(
          alpha: 0.65,
        ),
        backgroundColor: AssistantDesign.panelElevated,
        side: BorderSide(
          color: AssistantDesign.accentCyan.withValues(alpha: 0.4),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AssistantDesign.chipRadius),
        ),
      ),
    );
  }
}
