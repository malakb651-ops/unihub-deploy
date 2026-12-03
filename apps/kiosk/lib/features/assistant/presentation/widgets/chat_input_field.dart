import 'package:material_ui/material_ui.dart';

import '../assistant_design.dart';
import '../assistant_strings.dart';
import 'pulsing_mic_button.dart';

/// Dark futuristic input bar with text box, glowing mic, stop button, and send button.
class ChatInputField extends StatefulWidget {
  const ChatInputField({
    super.key,
    required this.onSend,
    required this.onVoice,
    required this.onStopVoice,
    required this.onStopGeneration,
    required this.isBusy,
    required this.isGenerating,
    required this.isListening,
    required this.isSpeaking,
    this.strings = const AssistantStrings(isArabic: true),
    this.onUserActivity,
    this.onVoiceSend,
  });

  final ValueChanged<String> onSend;
  final Future<String> Function() onVoice;
  final VoidCallback onStopVoice;
  final VoidCallback onStopGeneration;
  final bool isBusy;
  final bool isGenerating;
  final bool isListening;
  final bool isSpeaking;
  final AssistantStrings strings;
  final VoidCallback? onUserActivity;
  final ValueChanged<String>? onVoiceSend;

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasVoiceTranscript = false;

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty || widget.isBusy) return;

    final cameFromVoice = _hasVoiceTranscript;
    _hasVoiceTranscript = false;

    if (cameFromVoice && widget.onVoiceSend != null) {
      widget.onVoiceSend!(text);
    } else {
      widget.onSend(text);
    }

    _textController.clear();
  }

  Future<void> _handleVoice() async {
    widget.onUserActivity?.call();
    final spoken = (await widget.onVoice()).trim();
    if (!mounted || spoken.isEmpty) return;

    final existing = _textController.text.trim();
    final next = existing.isEmpty ? spoken : '$existing $spoken';
    _textController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    _hasVoiceTranscript = true;
    _focusNode.requestFocus();
    widget.onUserActivity?.call();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color, {double width = 1.2}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final micEnabled = !widget.isBusy && !widget.isSpeaking;

    return Container(
      padding: const EdgeInsets.all(AssistantDesign.space2),
      decoration: const BoxDecoration(
        color: AssistantDesign.panelSurface,
        border: Border(top: BorderSide(color: AssistantDesign.panelBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              onChanged: (value) {
                if (value.trim().isEmpty) {
                  _hasVoiceTranscript = false;
                }
                widget.onUserActivity?.call();
              },
              enabled: !widget.isBusy,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              minLines: 1,
              maxLines: 3,
              cursorColor: AssistantDesign.accentCyan,
              style: const TextStyle(
                color: AssistantDesign.textPrimary,
                fontSize: AssistantDesign.textBody,
              ),
              decoration: InputDecoration(
                hintText: widget.strings.inputHint,
                hintStyle: const TextStyle(
                  color: AssistantDesign.textSecondary,
                  fontSize: AssistantDesign.textBody,
                ),
                filled: true,
                fillColor: AssistantDesign.panelElevated,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                prefixIcon: const Icon(
                  Icons.auto_awesome_outlined,
                  color: AssistantDesign.accentCyan,
                  size: 24,
                ),
                border: _border(AssistantDesign.panelBorder),
                enabledBorder: _border(AssistantDesign.panelBorder),
                disabledBorder: _border(AssistantDesign.panelBorder),
                focusedBorder: _border(AssistantDesign.accentCyan, width: 1.6),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (widget.isGenerating)
            _StopGenerationButton(
              tooltip: widget.strings.stopGenerationTooltip,
              onPressed: widget.onStopGeneration,
            )
          else
            PulsingMicButton(
              isListening: widget.isListening,
              tooltipListening: widget.strings.micTooltipListening,
              tooltipIdle: widget.strings.micTooltipIdle,
              onPressed: micEnabled ? _handleVoice : null,
            ),
          if (widget.isListening) ...[
            const SizedBox(width: 10),
            _StopRecordingButton(
              tooltip: widget.strings.isArabic
                  ? 'إيقاف التسجيل'
                  : 'Stop recording',
              onPressed: widget.onStopVoice,
            ),
          ],
          const SizedBox(width: 12),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _textController,
            builder: (context, value, _) {
              final canSend = !widget.isBusy && value.text.trim().isNotEmpty;
              return _SendButton(
                enabled: canSend,
                tooltip: widget.strings.sendTooltip,
                onPressed: _submit,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StopGenerationButton extends StatelessWidget {
  const _StopGenerationButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
      side: const BorderSide(
        color: AssistantDesign.statusListening,
        width: 1.8,
      ),
    );

    return Tooltip(
      message: tooltip,
      child: Material(
        color: AssistantDesign.statusListening.withValues(alpha: 0.18),
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: const SizedBox(
            width: 54,
            height: 54,
            child: Icon(
              Icons.stop_rounded,
              color: AssistantDesign.statusListening,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

class _StopRecordingButton extends StatelessWidget {
  const _StopRecordingButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
      side: const BorderSide(
        color: AssistantDesign.statusListening,
        width: 1.8,
      ),
    );

    return Tooltip(
      message: tooltip,
      child: Material(
        color: AssistantDesign.statusListening.withValues(alpha: 0.2),
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: const SizedBox(
            width: AssistantDesign.touchTarget,
            height: AssistantDesign.touchTarget,
            child: Icon(
              Icons.stop_rounded,
              size: 34,
              color: AssistantDesign.statusListening,
            ),
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.enabled,
    required this.tooltip,
    required this.onPressed,
  });

  final bool enabled;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AssistantDesign.controlRadius);

    return Tooltip(
      message: tooltip,
      child: Container(
        width: AssistantDesign.touchTarget,
        height: AssistantDesign.touchTarget,
        decoration: BoxDecoration(
          gradient: enabled ? AssistantDesign.userBubbleGradient : null,
          color: enabled ? null : AssistantDesign.panelElevated,
          borderRadius: radius,
          border: enabled
              ? null
              : Border.all(color: AssistantDesign.panelBorder),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onPressed : null,
            child: Icon(
              Icons.arrow_upward_rounded,
              size: 30,
              color: enabled ? Colors.white : AssistantDesign.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
