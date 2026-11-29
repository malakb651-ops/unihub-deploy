import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../models/handover_payload.dart';
import '../assistant_design.dart';

class HandoverQrDialog extends StatefulWidget {
  const HandoverQrDialog({
    super.key,
    required this.initialPayload,
    required this.isArabic,
    required this.onRegenerate,
  });

  final HandoverPayload initialPayload;
  final bool isArabic;
  final HandoverPayload Function() onRegenerate;

  @override
  State<HandoverQrDialog> createState() => _HandoverQrDialogState();
}

class _HandoverQrDialogState extends State<HandoverQrDialog> {
  late HandoverPayload _payload;
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _payload = widget.initialPayload;
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _updateRemaining();
    });
  }

  void _updateRemaining() {
    final diff = _payload.expiresAt.difference(DateTime.now());
    setState(() {
      _remaining = diff.isNegative ? Duration.zero : diff;
    });
    if (_remaining == Duration.zero) {
      _timer?.cancel();
    }
  }

  void _regenerate() {
    setState(() {
      _payload = widget.onRegenerate();
    });
    _startCountdown();
  }

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final expired = _remaining == Duration.zero;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Dialog(
        backgroundColor: AssistantDesign.panelSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: AssistantDesign.accentCyan.withValues(alpha: 0.45),
            width: 1.4,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AssistantDesign.accentCyan.withValues(
                          alpha: 0.14,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.phonelink_rounded,
                        color: AssistantDesign.accentCyan,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAr
                                ? 'كمّل على موبايلك'
                                : 'Continue on your Phone',
                            style: const TextStyle(
                              color: AssistantDesign.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isAr
                                ? 'امسح رمز QR بكاميرا الموبايل لمتابعة النتيجة'
                                : 'Scan the QR code with your phone to continue',
                            style: const TextStyle(
                              color: AssistantDesign.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AssistantDesign.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AssistantDesign.accentCyan.withValues(
                            alpha: 0.2,
                          ),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: expired
                        ? SizedBox(
                            width: 210,
                            height: 210,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.timer_off_outlined,
                                  size: 46,
                                  color: Color(0xFF475569),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isAr
                                      ? 'انتهت صلاحية الرمز'
                                      : 'QR code expired',
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: _regenerate,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: Text(
                                    isAr ? 'إنشاء رمز جديد' : 'New QR',
                                  ),
                                ),
                              ],
                            ),
                          )
                        : QrImageView(
                            data: _payload.qrData,
                            version: QrVersions.auto,
                            size: 210,
                            backgroundColor: Colors.white,
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _InfoPill(icon: Icons.key_rounded, text: _payload.token),
                    const SizedBox(width: 10),
                    _InfoPill(
                      icon: Icons.timer_outlined,
                      text: isAr
                          ? 'صالح لمدة ${_formatDuration(_remaining)}'
                          : 'Valid for ${_formatDuration(_remaining)}',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AssistantDesign.panelElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AssistantDesign.panelBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _payload.title,
                        style: const TextStyle(
                          color: AssistantDesign.accentCyan,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _payload.summary,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AssistantDesign.textPrimary,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: AssistantDesign.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isAr
                            ? 'رمز مؤقت لحماية خصوصيتك — لا يحتوي على أي بيانات شخصية.'
                            : 'Temporary privacy-safe code — contains no personal data.',
                        style: const TextStyle(
                          color: AssistantDesign.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AssistantDesign.accentCyan,
                      foregroundColor: const Color(0xFF061121),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(isAr ? 'تم' : 'Done'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AssistantDesign.panelElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AssistantDesign.accentCyan.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AssistantDesign.accentCyan),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AssistantDesign.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
