import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/models/literatur.dart';

/// Menampilkan QR literatur untuk ditempel di sampul buku fisik.
Future<void> showLiteraturQr(BuildContext context, Literatur item) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      title: Text('QR ${item.babLabel}'),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.judul, style: AppText.inter(16, weight: AppText.extraBold)),
            gap12,
            Semantics(
              image: true,
              label: 'Kode QR untuk ${item.judul}',
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: QrImageView(
                  data: item.qrPayload,
                  version: QrVersions.auto,
                  errorCorrectionLevel: QrErrorCorrectLevel.H,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.ink),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
            gap12,
            Text(
              'Cetak minimal 3 × 3 cm dan tempel di pojok kanan bawah sampul. '
              'Tambahkan stiker timbul atau titik braille di dekatnya agar mudah ditemukan dengan rabaan.',
              style: AppText.inter(
                13,
                weight: AppText.medium,
                color: AppColors.textMuted2,
                height: 18,
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.ink,
            minimumSize: const Size(88, 48),
          ),
          child: const Text('Tutup'),
        ),
        FilledButton(
          onPressed: () => _share(context, item),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: AppColors.lime,
            minimumSize: const Size(88, 48),
          ),
          child: const Text('Bagikan PNG'),
        ),
      ],
    ),
  );
}

Future<void> _share(BuildContext context, Literatur item) async {
  final painter = QrPainter(
    data: item.qrPayload,
    version: QrVersions.auto,
    errorCorrectionLevel: QrErrorCorrectLevel.H,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.ink),
    dataModuleStyle: const QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.square,
      color: AppColors.ink,
    ),
  );
  // Gambar QR di atas latar putih dengan tepi (quiet zone) agar mudah dipindai.
  const size = 1024.0;
  const margin = 96.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(const Rect.fromLTWH(0, 0, size, size), Paint()..color = AppColors.paper)
    ..translate(margin, margin);
  painter.paint(canvas, const Size(size - margin * 2, size - margin * 2));
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  if (bytes == null) return;
  final file = XFile.fromData(
    bytes.buffer.asUint8List(),
    mimeType: 'image/png',
    name: 'liditune-${item.babLabel.replaceAll(' ', '').toLowerCase()}.png',
  );
  await SharePlus.instance.share(
    ShareParams(files: [file], fileNameOverrides: [file.name], text: 'QR Liditune: ${item.judul}'),
  );
}
