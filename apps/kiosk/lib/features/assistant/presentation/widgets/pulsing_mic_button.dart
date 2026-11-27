import 'package:material_ui/material_ui.dart';

import '../assistant_design.dart';

/// Glowing microphone button. Pulses crimson while listening.
class PulsingMicButton extends StatefulWidget {
  const PulsingMicButton({
    super.key,
    required this.isListening,
    required this.onPressed,
    this.tooltipListening = 'جاري الاستماع',
    this.tooltipIdle = 'تحدث بسؤالك',
  });

  final bool isListening;
  final VoidCallback? onPressed;
  final String tooltipListening;
  final String tooltipIdle;

  @override
  State<PulsingMicButton> createState() => _PulsingMicButtonState();
}

class _PulsingMicButtonState extends State<PulsingMicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant PulsingMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isListening != widget.isListening) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    if (widget.isListening) {
      _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listening = widget.isListening;
    final enabled = widget.onPressed != null;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
      side: BorderSide(
        color: listening
            ? AssistantDesign.statusListening
            : AssistantDesign.accentCyan.withValues(
                alpha: enabled ? 0.55 : 0.2,
              ),
      ),
    );

    return Tooltip(
      message: listening ? widget.tooltipListening : widget.tooltipIdle,
      child: SizedBox(
        width: AssistantDesign.touchTarget,
        height: AssistantDesign.touchTarget,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (listening)
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final t = _pulse.value;
                  return Opacity(
                    opacity: 1 - t,
                    child: Transform.scale(
                      scale: 1 + 0.55 * t,
                      child: Container(
                        width: AssistantDesign.touchTarget,
                        height: AssistantDesign.touchTarget,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AssistantDesign.controlRadius,
                          ),
                          border: Border.all(
                            color: AssistantDesign.statusListening,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            Material(
              color: listening
                  ? AssistantDesign.statusListening
                  : AssistantDesign.panelElevated,
              shape: shape,
              child: InkWell(
                customBorder: shape,
                onTap: widget.onPressed,
                child: SizedBox(
                  width: AssistantDesign.touchTarget,
                  height: AssistantDesign.touchTarget,
                  child: Icon(
                    listening ? Icons.mic : Icons.mic_none_rounded,
                    size: 30,
                    color: listening
                        ? Colors.white
                        : (enabled
                              ? AssistantDesign.accentCyan
                              : AssistantDesign.textSecondary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
