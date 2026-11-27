import 'package:material_ui/material_ui.dart';

import '../assistant_design.dart';
import 'assistant_avatar.dart';

class AssistantStandbyView extends StatelessWidget {
  const AssistantStandbyView({
    super.key,
    required this.isArabic,
    required this.onStart,
    required this.onToggleLanguage,
    this.onBackToMenu,
  });

  final bool isArabic;
  final VoidCallback onStart;
  final VoidCallback onToggleLanguage;
  final VoidCallback? onBackToMenu;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            if (onBackToMenu != null)
              OutlinedButton.icon(
                onPressed: onBackToMenu,
                icon: const Icon(Icons.arrow_back),
                label: Text(isArabic ? 'القائمة الرئيسية' : 'Main menu'),
                style: _topButtonStyle(),
              ),
            const Spacer(),
            OutlinedButton(
              onPressed: onToggleLanguage,
              style: _topButtonStyle(),
              child: Text(isArabic ? 'EN' : 'عربي'),
            ),
          ],
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 42,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AssistantDesign.panelElevated,
                        AssistantDesign.panelSurface,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AssistantDesign.accentCyan.withValues(alpha: 0.35),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AssistantDesign.accentCyan.withValues(
                          alpha: 0.08,
                        ),
                        blurRadius: 40,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AssistantAvatar(
                        size: 164,
                        showGlow: true,
                        assetPath: 'assets/images/unimind_standby_robot.jpg',
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'UniMind AI',
                        style: TextStyle(
                          color: AssistantDesign.textPrimary,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isArabic
                            ? 'مساعدك الذكي داخل جامعة الدلتا التكنولوجية'
                            : 'Your Smart AI Assistant at Delta Technological University',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AssistantDesign.accentCyan,
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _FeaturePill(
                            icon: Icons.mic_none_rounded,
                            label: isArabic
                                ? 'تفاعل صوتي ذكي'
                                : 'Voice interaction',
                          ),
                          _FeaturePill(
                            icon: Icons.map_outlined,
                            label: isArabic
                                ? 'خريطة الحرم الجامعي'
                                : 'Campus map',
                          ),
                          _FeaturePill(
                            icon: Icons.verified_outlined,
                            label: isArabic
                                ? 'إجابات موثّقة'
                                : 'Verified answers',
                          ),
                        ],
                      ),
                      const SizedBox(height: 34),
                      SizedBox(
                        width: 340,
                        height: 68,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AssistantDesign.userBubbleGradient,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: AssistantDesign.accentCyan.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: onStart,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    isArabic
                                        ? 'ابدأ المحادثة'
                                        : 'Start chatting',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  ButtonStyle _topButtonStyle() {
    return OutlinedButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      foregroundColor: AssistantDesign.textPrimary,
      backgroundColor: AssistantDesign.panelElevated,
      side: const BorderSide(color: AssistantDesign.panelBorder),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AssistantDesign.canvasTop,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AssistantDesign.panelBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AssistantDesign.accentCyan, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AssistantDesign.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
