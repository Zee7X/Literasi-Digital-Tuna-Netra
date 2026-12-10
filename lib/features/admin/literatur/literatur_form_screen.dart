import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/models/literatur.dart';
import '../../../data/providers.dart';
import '../../../data/repositories.dart';
import '../admin_widgets.dart';

const _maxCoverBytes = 5 * 1024 * 1024;
const _maxAudioBytes = 50 * 1024 * 1024;

String _contentTypeOf(String ext) => switch (ext) {
  'png' => 'image/png',
  'webp' => 'image/webp',
  'jpg' || 'jpeg' => 'image/jpeg',
  'mp3' => 'audio/mpeg',
  'wav' => 'audio/wav',
  'm4a' => 'audio/mp4',
  'aac' => 'audio/aac',
  'ogg' => 'audio/ogg',
  _ => 'application/octet-stream',
};

/// 04 / Tambah Literatur (dan Ubah Literatur bila [id] diisi).
class LiteraturFormScreen extends ConsumerStatefulWidget {
  const LiteraturFormScreen({super.key, this.id});
  final String? id;

  @override
  ConsumerState<LiteraturFormScreen> createState() => _LiteraturFormScreenState();
}

class _LiteraturFormScreenState extends ConsumerState<LiteraturFormScreen> {
  final _form = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _narator = TextEditingController();
  final _ringkasan = TextEditingController();
  final _transkrip = TextEditingController();
  var _kategori = KategoriLiteratur.dasar;
  UploadFile? _cover;
  UploadFile? _audio;
  Literatur? _existing;
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (!_isEdit) {
      _loaded = true;
      final me = ref.read(currentPengelolaProvider).value;
      if (me != null) _narator.text = me.nama;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final item = await ref.read(literaturRepositoryProvider).fetchById(widget.id!);
    if (!mounted) return;
    setState(() {
      _existing = item;
      _loaded = true;
      if (item != null) {
        _judul.text = item.judul;
        _narator.text = item.narator;
        _ringkasan.text = item.ringkasan;
        _transkrip.text = item.transkrip;
        _kategori = item.kategori;
      }
    });
  }

  @override
  void dispose() {
    _judul.dispose();
    _narator.dispose();
    _ringkasan.dispose();
    _transkrip.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (bytes.length > _maxCoverBytes) {
      if (mounted) showNeoSnack(context, 'Gambar lebih dari 5MB. Pilih gambar lain.', error: true);
      return;
    }
    var ext = file.name.split('.').last.toLowerCase();
    if (!['png', 'jpg', 'jpeg', 'webp'].contains(ext)) ext = 'jpg';
    setState(
      () => _cover = UploadFile(
        bytes: bytes,
        fileName: 'sampul.$ext',
        contentType: _contentTypeOf(ext),
      ),
    );
  }

  Future<void> _pickAudio() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['mp3', 'wav', 'm4a', 'aac', 'ogg'],
      dialogTitle: 'Pilih berkas audio narasi',
    );
    if (files.isEmpty) return;
    final f = files.first;
    final bytes = await f.xFile.readAsBytes();
    if (bytes.length > _maxAudioBytes) {
      if (mounted) {
        showNeoSnack(
          context,
          'Audio lebih dari 50MB. Kompres ke MP3 terlebih dahulu.',
          error: true,
        );
      }
      return;
    }
    final ext = (f.extension ?? 'mp3').toLowerCase();
    setState(
      () => _audio = UploadFile(bytes: bytes, fileName: f.name, contentType: _contentTypeOf(ext)),
    );
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) {
      setState(() => _error = 'Periksa kembali kolom yang ditandai merah.');
      return;
    }
    final hasAudio = _audio != null || (_existing?.hasAudio ?? false);
    if (!hasAudio && _transkrip.text.trim().isEmpty) {
      setState(() => _error = 'Unggah audio atau isi transkrip agar literatur bisa didengarkan.');
      return;
    }
    final me = ref.read(currentPengelolaProvider).value;
    if (me == null) return;
    final draft = LiteraturDraft(
      judul: _judul.text.trim(),
      narator: _narator.text.trim(),
      kategori: _kategori,
      ringkasan: _ringkasan.text.trim(),
      transkrip: _transkrip.text.trim(),
      cover: _cover,
      audio: _audio,
    );
    setState(() => _saving = true);
    try {
      final repo = ref.read(literaturRepositoryProvider);
      if (_existing != null) {
        await repo.update(_existing!, draft);
      } else {
        await repo.create(draft, createdBy: me.id);
      }
      ref.invalidate(literaturListProvider);
      if (!mounted) return;
      showNeoSnack(context, _isEdit ? 'Perubahan disimpan.' : 'Literatur ditambahkan ke katalog.');
      context.canPop() ? context.pop() : context.go('/admin/literatur');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.lime)),
      );
    }
    if (_isEdit && _existing == null) {
      return AdminScaffold(
        tab: AdminTab.literatur,
        children: [
          const AdminTitleBar(plain: 'Ubah', script: 'Literatur', scriptColor: AppColors.orchid),
          gap20,
          Text(
            'Literatur tidak ditemukan atau sudah dihapus.',
            style: AppText.inter(16, color: AppColors.paper),
          ),
        ],
      );
    }
    return AdminScaffold(
      tab: AdminTab.literatur,
      bottom: PillButton(
        label: _isEdit ? 'Simpan Perubahan Literatur' : 'Simpan Literatur ke Katalog',
        onPressed: _save,
        loading: _saving,
      ),
      children: [
        AdminTitleBar(
          plain: _isEdit ? 'Ubah' : 'Tambah',
          script: 'Literatur',
          scriptColor: AppColors.orchid,
        ),
        gap16,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MediaTile(
                  tag: 'SAMPUL',
                  title: _cover != null
                      ? 'Gambar Dipilih'
                      : (_existing?.coverUrl != null ? 'Ganti Gambar' : 'Pilih Gambar'),
                  subtitle: _cover != null ? 'Siap diunggah' : 'JPG atau PNG maks 5MB',
                  color: AppColors.lime,
                  tagText: AppColors.lime,
                  onTap: _pickCover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _MediaTile(
                  tag: 'AUDIO',
                  title: _audio != null
                      ? 'Audio Dipilih'
                      : ((_existing?.hasAudio ?? false) ? 'Ganti Suara' : 'Unggah Suara'),
                  subtitle: _audio?.fileName ?? 'MP3 atau WAV siap putar',
                  color: AppColors.orchid,
                  tagText: AppColors.orchid,
                  onTap: _pickAudio,
                ),
              ),
            ],
          ),
        ),
        gap16,
        Form(
          key: _form,
          child: FormCard(
            children: [
              NeoField(
                label: 'Judul Literatur',
                required: true,
                controller: _judul,
                hint: 'Contoh: Panduan Keyboard Bicara',
              ),
              ExcludeSemantics(
                child: Text('Kategori *', style: AppText.inter(12.5, weight: AppText.extraBold)),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: 'Kategori',
                container: true,
                explicitChildNodes: true,
                child: Row(
                  children: [
                    for (final k in KategoriLiteratur.values) ...[
                      Expanded(
                        child: Semantics(
                          button: true,
                          inMutuallyExclusiveGroup: true,
                          checked: k == _kategori,
                          label: 'Kategori ${k.label}',
                          excludeSemantics: true,
                          child: FilledButton(
                            onPressed: () => setState(() => _kategori = k),
                            style: FilledButton.styleFrom(
                              backgroundColor: k == _kategori ? AppColors.ink : AppColors.zinc100,
                              foregroundColor: k == _kategori ? AppColors.lime : AppColors.ink,
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              shape: StadiumBorder(
                                side: k == _kategori
                                    ? BorderSide.none
                                    : const BorderSide(color: AppColors.zinc300),
                              ),
                              textStyle: AppText.inter(
                                13,
                                weight: k == _kategori ? AppText.extraBold : AppText.bold,
                              ),
                            ),
                            child: FittedBox(child: Text(k.label)),
                          ),
                        ),
                      ),
                      if (k != KategoriLiteratur.values.last) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
              gap16,
              NeoField(
                label: 'Nama Narator',
                required: true,
                controller: _narator,
                hint: 'Nama pengisi suara',
              ),
              NeoField(
                label: 'Ringkasan Materi',
                controller: _ringkasan,
                maxLines: 3,
                hint: 'Tuliskan deskripsi singkat isi bab agar mudah ditemukan pembaca...',
              ),
              NeoField(
                label: 'Transkrip / Teks Bacaan',
                controller: _transkrip,
                maxLines: 6,
                hint:
                    'Isi teks bab. Dibacakan suara perangkat jika audio belum diunggah, '
                    'dan menjadi alternatif teks untuk pembaca low vision.',
              ),
              Text(
                'Kolom bertanda * wajib diisi sebelum disimpan. Pisahkan paragraf transkrip dengan baris kosong.',
                style: AppText.inter(
                  12,
                  weight: AppText.semiBold,
                  color: AppColors.textMuted,
                  height: 17,
                ),
              ),
              if (_error != null) ...[
                gap12,
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: AppText.inter(13.5, weight: AppText.bold, color: AppColors.danger),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.tagText,
    required this.onTap,
  });

  final String tag;
  final String title;
  final String subtitle;
  final Color color;
  final Color tagText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 108),
      child: TapZone(
        label: '$title, ${tag.toLowerCase()}',
        hint: subtitle,
        color: color,
        radius: 20,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TagPill(tag, textColor: tagText),
              const SizedBox(height: 10),
              Text(title, style: AppText.inter(15, weight: AppText.extraBold)),
              const SizedBox(height: 6),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.inter(12, weight: AppText.semiBold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
