import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/a11y/announcer.dart';
import '../../core/services/settings.dart';
import '../../core/services/voice_command.dart';
import 'literatur/literatur_player.dart';

/// Mendengarkan satu perintah suara lalu menjalankannya.
///
/// [onPlayerCommand] dipakai layar Literatur Audio untuk perintah pemutar
/// (putar, berikutnya, sebelumnya, maju, mundur).
Future<void> listenVoiceCommand(
  BuildContext context,
  WidgetRef ref, {
  Future<void> Function(VoiceCommand command)? onPlayerCommand,
}) async {
  final announcer = ref.read(announcerProvider);
  final stt = ref.read(voiceCommandProvider);
  await ref.read(literaturPlayerProvider.notifier).stop();
  await announcer.haptic(HapticCue.tap);
  await announcer.say('Silakan ucapkan perintah.');
  // Beri jeda agar suara panduan tidak ikut terekam.
  await Future<void>.delayed(const Duration(milliseconds: 250));
  final words = await stt.listenOnce();
  if (!context.mounted) return;
  if (words == null) {
    await announcer.haptic(HapticCue.error);
    await announcer.say(
      'Perintah suara tidak terdengar atau belum didukung perangkat ini. '
      'Pastikan izin mikrofon diberikan, lalu coba lagi.',
    );
    return;
  }
  final command = parseVoiceCommand(words);
  if (command == null) {
    await announcer.haptic(HapticCue.error);
    await announcer.say('Perintah "$words" tidak dikenali. $voiceCommandHelp');
    return;
  }
  await announcer.haptic(HapticCue.success);
  if (!context.mounted) return;
  await runVoiceCommand(context, ref, command, onPlayerCommand: onPlayerCommand);
}

Future<void> runVoiceCommand(
  BuildContext context,
  WidgetRef ref,
  VoiceCommand command, {
  Future<void> Function(VoiceCommand command)? onPlayerCommand,
}) async {
  final announcer = ref.read(announcerProvider);
  final settings = ref.read(settingsProvider.notifier);
  switch (command) {
    case VoiceCommand.bacaTulisan:
      context.go('/ocr');
    case VoiceCommand.literatur:
      context.go('/literatur');
    case VoiceCommand.pindaiQr:
      context.go('/qr');
    case VoiceCommand.status:
      context.go('/status');
    case VoiceCommand.beranda:
      context.go('/');
    case VoiceCommand.bantuan:
      await announcer.say(voiceCommandHelp);
    case VoiceCommand.lebihCepat:
      await announcer.say('Kecepatan bicara ${speedLabel(settings.stepSpeechRate(1))}');
    case VoiceCommand.lebihLambat:
      await announcer.say('Kecepatan bicara ${speedLabel(settings.stepSpeechRate(-1))}');
    case VoiceCommand.putar:
    case VoiceCommand.berikutnya:
    case VoiceCommand.sebelumnya:
    case VoiceCommand.maju:
    case VoiceCommand.mundur:
      if (onPlayerCommand != null) {
        await onPlayerCommand(command);
      } else {
        // Dari luar pemutar: buka Literatur Audio dan langsung putar.
        context.go('/literatur?putar=1');
      }
  }
}
