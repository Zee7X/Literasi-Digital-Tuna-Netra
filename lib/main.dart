import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/services/settings.dart';
import 'core/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final mobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  if (mobile) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    // Kontrol putar/jeda literatur di layar kunci & notifikasi.
    await JustAudioBackground.init(
      androidNotificationChannelId: 'id.liditune.audio',
      androidNotificationChannelName: 'Pemutar Literatur',
      androidNotificationOngoing: true,
      notificationColor: AppColors.orchid,
      fastForwardInterval: const Duration(seconds: 15),
      rewindInterval: const Duration(seconds: 15),
    );
  }

  if (!Env.isDemo) {
    await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabaseKey);
  }

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const LiditunApp(),
    ),
  );
}
