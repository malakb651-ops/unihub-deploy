import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repositories/assistant_repository.dart';
import '../data/services/voice_service.dart';
import '../models/campus_location.dart';
import 'assistant_controller.dart';
import 'assistant_conversation_store.dart';
import 'assistant_design.dart';
import 'assistant_strings.dart';
import 'chat_panel.dart';
import 'map_panel.dart';
import 'widgets/assistant_avatar.dart';
import 'widgets/assistant_standby_view.dart';
import 'widgets/assistant_status_pill.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({
    super.key,
    required this.repository,
    this.offlineRepository,
    this.conversationStore,
    required this.voiceService,
    this.initialIsArabic = true,
    this.startInStandby = true,
    this.isDemoMode = false,
    this.onBackToMenu,
    this.onEndSession,
    this.onSessionTimeout,
    this.inactivityTimeout,
    this.timeoutWarningDuration = const Duration(seconds: 10),
    this.resolveLocationCoordinates,
  });

  final AssistantRepository repository;
  final AssistantRepository? offlineRepository;
  final AssistantConversationStore? conversationStore;
  final VoiceService voiceService;
  final bool initialIsArabic;
  final bool startInStandby;
  final bool isDemoMode;
  final VoidCallback? onBackToMenu;
  final VoidCallback? onEndSession;
  final VoidCallback? onSessionTimeout;
  final Duration? inactivityTimeout;
  final Duration timeoutWarningDuration;
  final LatLng? Function(CampusLocation location)? resolveLocationCoordinates;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  late final AssistantController _controller;
  late bool _inStandby;
  Timer? _inactivityTimer;
  bool _isWarningDialogOpen = false;
  bool _isEndingSession = false;

  @override
  void initState() {
    super.initState();

    _inStandby = widget.startInStandby;
    _controller = AssistantController(
      repository: widget.repository,
      offlineRepository: widget.offlineRepository,
      conversationStore: widget.conversationStore,
      voiceService: widget.voiceService,
      initialIsArabic: widget.initialIsArabic,
      initialIsDemoMode: widget.isDemoMode,
    );

    _controller.addListener(_onControllerActivity);
    if (!_inStandby) {
      _resetInactivityTimer();
    }
  }

  void _startSessionFromStandby() {
    if (!mounted) return;

    _controller.ensureGreeting();
    setState(() {
      _inStandby = false;
      _isEndingSession = false;
    });

    _resetInactivityTimer();
  }

  void _onControllerActivity() {
    if (!_inStandby && !_isWarningDialogOpen && !_isEndingSession) {
      _resetInactivityTimer();
    }
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();

    if (_inStandby || _isEndingSession) return;

    final timeout = widget.inactivityTimeout;
    if (timeout == null) return;

    _inactivityTimer = Timer(timeout, _onInactivityReached);
  }

  Future<void> _onInactivityReached() async {
    if (!mounted || _inStandby || _isEndingSession) return;

    if (_controller.isListening ||
        _controller.isLoading ||
        _controller.isSpeaking) {
      _resetInactivityTimer();
      return;
    }

    if (_isWarningDialogOpen) return;
    _isWarningDialogOpen = true;

    final stayActive = await _showInactivityWarningDialog();
    _isWarningDialogOpen = false;

    if (!mounted || _inStandby || _isEndingSession) return;

    if (stayActive == true) {
      _resetInactivityTimer();
    } else {
      _handleTimeoutEnd();
    }
  }

  Future<bool?> _showInactivityWarningDialog() {
    final isArabic = _controller.isArabic;
    final totalSeconds = widget.timeoutWarningDuration.inSeconds.clamp(3, 60);

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: _InactivityCountdownDialog(
            isArabic: isArabic,
            initialSeconds: totalSeconds,
            onStay: () => Navigator.of(dialogContext).pop(true),
            onExpire: () => Navigator.of(dialogContext).pop(false),
          ),
        );
      },
    );
  }

  void _handleTimeoutEnd() {
    if (_isEndingSession) return;

    _isEndingSession = true;
    _inactivityTimer?.cancel();

    // End the previous student session and start fresh when the visitor resumes.
    widget.onSessionTimeout?.call();
    _controller.resetForNewSession();

    if (!mounted) return;

    setState(() {
      _inStandby = true;
      _isEndingSession = false;
    });
  }

  void _handleEndSession() {
    if (_isEndingSession) return;

    _isEndingSession = true;
    _inactivityTimer?.cancel();

    _controller.clearConversation();
    widget.onEndSession?.call();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    _controller.removeListener(_onControllerActivity);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmNewChat() async {
    final s = _controller.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: _controller.isArabic
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: AlertDialog(
            backgroundColor: AssistantDesign.panelSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AssistantDesign.panelBorder),
            ),
            title: Text(
              s.newChatDialogTitle,
              style: const TextStyle(
                color: AssistantDesign.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Text(
              s.newChatDialogContent,
              style: const TextStyle(
                color: AssistantDesign.textSecondary,
                fontSize: AssistantDesign.textBody,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AssistantDesign.chipMinHeight),
                  foregroundColor: AssistantDesign.textSecondary,
                  textStyle: const TextStyle(
                    fontSize: AssistantDesign.textChip,
                  ),
                ),
                child: Text(s.keepChat),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AssistantDesign.chipMinHeight),
                  backgroundColor: AssistantDesign.accentTeal,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontSize: AssistantDesign.textChip,
                  ),
                ),
                child: Text(s.confirmNewChat),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true) {
      _controller.clearConversation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetInactivityTimer(),
      onPointerSignal: (_) => _resetInactivityTimer(),
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final isArabic = _controller.isArabic;
          final strings = _controller.strings;
          final activeLocation = _controller.lastReply?.suggestedLocation;
          final targetPosition = activeLocation != null
              ? widget.resolveLocationCoordinates?.call(activeLocation)
              : null;

          return Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: Scaffold(
              backgroundColor: AssistantDesign.canvasBottom,
              body: Container(
                decoration: const BoxDecoration(
                  gradient: AssistantDesign.canvasGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AssistantDesign.space3),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: _inStandby
                          ? AssistantStandbyView(
                              key: const ValueKey('unimind-standby'),
                              isArabic: isArabic,
                              onStart: _startSessionFromStandby,
                              onToggleLanguage: _controller.toggleLanguage,
                              onBackToMenu: widget.onBackToMenu,
                            )
                          : Column(
                              key: const ValueKey('unimind-active'),
                              children: [
                                _AssistantHeader(
                                  controller: _controller,
                                  strings: strings,
                                  isDemoMode: _controller.isDemoMode,
                                  onNewChat: _confirmNewChat,
                                  onBackToMenu: widget.onBackToMenu,
                                  onEndSession: widget.onEndSession != null
                                      ? _handleEndSession
                                      : null,
                                ),
                                if (_controller.isOffline ||
                                    _controller.isDemoMode) ...[
                                  _ConnectivityBanner(
                                    isOffline: _controller.isOffline,
                                    isDemoMode: _controller.isDemoMode,
                                    isArabic: isArabic,
                                    onRetry: _controller.checkConnectivity,
                                    onExitDemo: _controller.toggleDemoMode,
                                  ),
                                  const SizedBox(
                                    height: AssistantDesign.space2,
                                  ),
                                ],
                                const SizedBox(height: AssistantDesign.space3),
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final mapPanel = MapPanel(
                                        location: activeLocation,
                                        targetPosition: targetPosition,
                                        strings: strings,
                                      );

                                      if (constraints.maxWidth >= 850) {
                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: _buildChatContainer(),
                                            ),
                                            const SizedBox(
                                              width: AssistantDesign.space3,
                                            ),
                                            Expanded(flex: 2, child: mapPanel),
                                          ],
                                        );
                                      }

                                      return Column(
                                        children: [
                                          Expanded(
                                            child: _buildChatContainer(),
                                          ),
                                          const SizedBox(
                                            height: AssistantDesign.space2,
                                          ),
                                          SizedBox(
                                            height: 360,
                                            child: mapPanel,
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChatContainer() {
    return Container(
      decoration: BoxDecoration(
        color: AssistantDesign.panelSurface,
        borderRadius: BorderRadius.circular(AssistantDesign.panelRadius),
        border: Border.all(color: AssistantDesign.panelBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: ChatPanel(
        controller: _controller,
        onUserActivity: _resetInactivityTimer,
      ),
    );
  }
}

class _InactivityCountdownDialog extends StatefulWidget {
  const _InactivityCountdownDialog({
    required this.isArabic,
    required this.initialSeconds,
    required this.onStay,
    required this.onExpire,
  });

  final bool isArabic;
  final int initialSeconds;
  final VoidCallback onStay;
  final VoidCallback onExpire;

  @override
  State<_InactivityCountdownDialog> createState() =>
      _InactivityCountdownDialogState();
}

class _InactivityCountdownDialogState
    extends State<_InactivityCountdownDialog> {
  late int _remaining;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialSeconds;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remaining <= 1) {
        timer.cancel();
        widget.onExpire();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isArabic ? 'هل ما زلت هنا؟' : 'Are you still there?';
    final body = widget.isArabic
        ? 'سيتم إنهاء الجلسة ومسح المحادثة تلقائياً خلال $_remaining ثوانٍ لحماية خصوصيتك.'
        : 'This session will end and clear automatically in $_remaining seconds to protect your privacy.';
    final stayLabel = widget.isArabic ? 'متابعة الجلسة' : 'Continue session';
    final endLabel = widget.isArabic ? 'إنهاء الآن' : 'End now';

    return AlertDialog(
      backgroundColor: AssistantDesign.panelSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: AssistantDesign.accentCyan.withValues(alpha: 0.45),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AssistantDesign.textPrimary,
          fontSize: 25,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        body,
        style: const TextStyle(
          color: AssistantDesign.textSecondary,
          fontSize: AssistantDesign.textBody,
          height: 1.5,
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onExpire,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AssistantDesign.chipMinHeight),
            foregroundColor: AssistantDesign.statusListening,
            textStyle: const TextStyle(fontSize: AssistantDesign.textChip),
          ),
          child: Text(endLabel),
        ),
        FilledButton(
          onPressed: widget.onStay,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, AssistantDesign.chipMinHeight),
            backgroundColor: AssistantDesign.accentTeal,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: AssistantDesign.textChip),
          ),
          child: Text(stayLabel),
        ),
      ],
    );
  }
}

class _AssistantHeader extends StatelessWidget {
  const _AssistantHeader({
    required this.controller,
    required this.strings,
    required this.isDemoMode,
    required this.onNewChat,
    this.onBackToMenu,
    this.onEndSession,
  });

  final AssistantController controller;
  final AssistantStrings strings;
  final bool isDemoMode;
  final VoidCallback onNewChat;
  final VoidCallback? onBackToMenu;
  final VoidCallback? onEndSession;

  @override
  Widget build(BuildContext context) {
    final canClear = controller.messages.length > 1 && !controller.isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AssistantDesign.space3,
        vertical: AssistantDesign.space2,
      ),
      decoration: BoxDecoration(
        color: AssistantDesign.panelSurface,
        borderRadius: BorderRadius.circular(AssistantDesign.panelRadius),
        border: Border.all(color: AssistantDesign.panelBorder),
      ),
      child: Row(
        children: [
          if (onBackToMenu != null) ...[
            OutlinedButton.icon(
              onPressed: onBackToMenu,
              icon: const Icon(Icons.arrow_back),
              label: Text(strings.backToMenu),
              style: _headerButtonStyle(),
            ),
            const SizedBox(width: AssistantDesign.space2),
          ],
          GestureDetector(
            onLongPress: controller.toggleDemoMode,
            child: const AssistantAvatar(size: 56, showGlow: true),
          ),
          const SizedBox(width: AssistantDesign.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.appTitle,
                  style: const TextStyle(
                    color: AssistantDesign.textPrimary,
                    fontSize: AssistantDesign.textTitle,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  strings.appSubtitle,
                  style: const TextStyle(
                    color: AssistantDesign.accentCyan,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isDemoMode) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AssistantDesign.statusThinking.withValues(
                        alpha: 0.14,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AssistantDesign.statusThinking.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                    child: const Text(
                      'DEMO MODE - PRESET ANSWERS',
                      style: TextStyle(
                        color: AssistantDesign.statusThinking,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          AssistantStatusPill(status: controller.status, strings: strings),
          const SizedBox(width: AssistantDesign.space2),
          OutlinedButton(
            onPressed: controller.isListening || controller.isSpeaking
                ? null
                : controller.toggleLanguage,
            style: _headerButtonStyle(),
            child: Text(strings.languageToggle),
          ),
          const SizedBox(width: AssistantDesign.space2),
          OutlinedButton.icon(
            onPressed: canClear ? onNewChat : null,
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(strings.newChat),
            style: _headerButtonStyle(),
          ),
          if (onEndSession != null) ...[
            const SizedBox(width: AssistantDesign.space2),
            FilledButton.icon(
              onPressed: onEndSession,
              icon: const Icon(Icons.logout),
              label: Text(strings.endSession),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AssistantDesign.chipMinHeight),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                backgroundColor: AssistantDesign.statusListening,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: AssistantDesign.textChip,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AssistantDesign.controlRadius,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ButtonStyle _headerButtonStyle() {
    return OutlinedButton.styleFrom(
      minimumSize: const Size(0, AssistantDesign.chipMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      foregroundColor: AssistantDesign.textPrimary,
      disabledForegroundColor: AssistantDesign.textSecondary.withValues(
        alpha: 0.55,
      ),
      backgroundColor: AssistantDesign.panelElevated,
      side: const BorderSide(color: AssistantDesign.panelBorder),
      textStyle: const TextStyle(
        fontSize: AssistantDesign.textChip,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AssistantDesign.controlRadius),
      ),
    );
  }
}

class _ConnectivityBanner extends StatelessWidget {
  const _ConnectivityBanner({
    required this.isOffline,
    required this.isDemoMode,
    required this.isArabic,
    required this.onRetry,
    required this.onExitDemo,
  });

  final bool isOffline;
  final bool isDemoMode;
  final bool isArabic;
  final VoidCallback onRetry;
  final VoidCallback onExitDemo;

  @override
  Widget build(BuildContext context) {
    final accent = isDemoMode
        ? AssistantDesign.accentCyan
        : const Color(0xFFF59E0B);

    final text = isDemoMode
        ? (isArabic
              ? 'وضع العرض التجريبي مفعّل — إجابات محفوظة مسبقاً، وليست إجابات AI مباشرة.'
              : 'Demo Mode active — preset answers, not live AI responses.')
        : (isArabic
              ? 'لا يمكن الوصول إلى الإنترنت حالياً — سنستخدم الإجابات المحلية المتاحة.'
              : 'Internet is unavailable — available local answers will be used.');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(
            isDemoMode ? Icons.science_outlined : Icons.wifi_off_rounded,
            color: accent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AssistantDesign.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: isDemoMode ? onExitDemo : onRetry,
            style: TextButton.styleFrom(
              foregroundColor: accent,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(
              isDemoMode
                  ? (isArabic ? 'إيقاف Demo' : 'Exit Demo')
                  : (isArabic ? 'إعادة الفحص' : 'Retry'),
            ),
          ),
        ],
      ),
    );
  }
}
