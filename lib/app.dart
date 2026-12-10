import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/router/qr_payload.dart';
import 'core/theme/app_theme.dart';

class LiditunApp extends ConsumerStatefulWidget {
  const LiditunApp({super.key});

  @override
  ConsumerState<LiditunApp> createState() => _LiditunAppState();
}

class _LiditunAppState extends ConsumerState<LiditunApp> {
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    // Deep link `liditune://...` (Android/iOS). Di web URL dikelola router.
    if (!kIsWeb) {
      _links = AppLinks().uriLinkStream.listen(_handleLink, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  void _handleLink(Uri uri) {
    if (uri.scheme != 'liditune') return;
    final router = ref.read(routerProvider);
    switch (QrPayload.parse(uri.toString())) {
      case QrLiteratur(:final id):
        router.go('/literatur?id=${Uri.encodeComponent(id)}');
      case QrAdmin():
        router.go('/admin/login');
      case QrHome():
      case QrText():
        router.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Liditune',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
