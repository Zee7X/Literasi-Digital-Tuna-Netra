import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/a11y/announcer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/neo_widgets.dart';

enum BackStyle {
  /// Gelap dengan garis lime (layar gelap).
  darkOutline,

  /// Carbon dengan teks lime (layar terang).
  carbon,

  /// Abu terang dengan garis carbon (layar terang).
  light,
}

/// Tombol "<- Kembali ke Beranda" 80dp di dasar setiap layar Reader.
class BackHomeButton extends ConsumerWidget {
  const BackHomeButton({super.key, this.style = BackStyle.darkOutline, this.onBeforeLeave});

  final BackStyle style;
  final Future<void> Function()? onBeforeLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (bg, fg, border) = switch (style) {
      BackStyle.darkOutline => (
        AppColors.surfaceDark,
        AppColors.paper,
        const BorderSide(color: AppColors.lime, width: 2),
      ),
      BackStyle.carbon => (AppColors.ink, AppColors.lime, BorderSide.none),
      BackStyle.light => (
        AppColors.zinc100,
        AppColors.ink,
        const BorderSide(color: AppColors.ink, width: 2),
      ),
    };
    return SizedBox(
      height: 82,
      child: TapZone(
        label: 'Kembali ke Beranda',
        color: bg,
        radius: 41,
        border: border,
        onTap: () async {
          await onBeforeLeave?.call();
          await ref.read(announcerProvider).stop();
          if (context.mounted) context.go('/');
        },
        child: Center(
          child: Text(
            '<- Kembali ke Beranda',
            textAlign: TextAlign.center,
            style: AppText.inter(17, weight: AppText.extraBold, color: fg),
          ),
        ),
      ),
    );
  }
}

/// Kartu status dari layar "05 / Status & Bantuan Suara".
class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.tag,
    required this.title,
    required this.body,
    this.color = AppColors.lime,
    this.tagColor = AppColors.ink,
    this.tagTextColor = AppColors.lime,
    this.bodyColor = AppColors.ink,
    this.progress,
    this.progressLabel,
    this.actionLabel,
    this.onAction,
    this.actionTextColor = AppColors.paper,
  });

  final String tag;
  final String title;
  final String body;
  final Color color;
  final Color tagColor;
  final Color tagTextColor;
  final Color bodyColor;
  final double? progress;
  final String? progressLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color actionTextColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            TagPill(tag, color: tagColor, textColor: tagTextColor),
            const SizedBox(height: 10),
            Semantics(
              header: true,
              child: Text(title, style: AppText.inter(18, weight: AppText.extraBold)),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: AppText.inter(13.5, weight: AppText.semiBold, color: bodyColor, height: 19),
            ),
            if (progress != null) ...[
              const SizedBox(height: 14),
              Semantics(
                label: 'Progres',
                value: '${(progress! * 100).round()} persen',
                excludeSemantics: true,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.zinc100,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.ink, width: 1.5),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress!.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ),
              if (progressLabel != null) ...[
                const SizedBox(height: 6),
                Text(progressLabel!, style: AppText.inter(12, weight: AppText.bold)),
              ],
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 14),
              PillButton(
                label: actionLabel!,
                onPressed: onAction,
                color: AppColors.ink,
                textColor: actionTextColor,
                height: 56,
                fontSize: 14,
              ),
            ],
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

/// Mengumumkan nama layar sekali setelah layar tampil.
mixin AnnounceOnOpen<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get openingAnnouncement;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(announcerProvider).say(openingAnnouncement);
    });
  }
}
