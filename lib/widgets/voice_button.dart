import 'package:flutter/material.dart';
import '../services/voice_service.dart';

class VoicePillButton extends StatelessWidget {
  final String label;
  final String textToSpeak;
  final double? rateOverride;
  final Color accent;
  final bool compact;

  const VoicePillButton({
    super.key,
    required this.label,
    required this.textToSpeak,
    this.rateOverride,
    this.accent = const Color(0xFF2EC4B6),
    this.compact = false,
  });

  Future<void> _handleTap(BuildContext context) async {
    final vs = VoiceService.instance;
    if (!vs.enabled.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voice Read-Aloud is turned off in Journal → Settings.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    if (vs.isSpeaking.value) {
      await vs.stop();
      return;
    }
    final ok = await vs.speak(textToSpeak, rateOverride: rateOverride);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offline device Text-to-Speech engine is unavailable on this device.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: VoiceService.instance.isSpeaking,
      builder: (context, speaking, _) {
        return InkWell(
          onTap: () => _handleTap(context),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 14,
              vertical: compact ? 6 : 9,
            ),
            decoration: BoxDecoration(
              color: speaking
                  ? accent.withValues(alpha: 0.28)
                  : accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: speaking ? 0.9 : 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  speaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                  color: accent,
                  size: compact ? 15 : 18,
                ),
                const SizedBox(width: 6),
                Text(
                  speaking ? 'Stop' : label,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
