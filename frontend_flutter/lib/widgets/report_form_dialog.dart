import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import '../models/report.dart';
import '../services/api_client.dart';
import '../theme/app_tokens.dart';
import '../utils/date_formatters.dart';
import 'app_feedback.dart';

class ReportFormResult {
  const ReportFormResult({
    required this.type,
    required this.itemName,
    required this.description,
    required this.location,
    required this.eventDate,
    required this.status,
    required this.isPublished,
    this.privateContact,
    this.image,
  });

  final ReportType type;
  final String itemName;
  final String description;
  final String location;
  final String eventDate;
  final ReportStatus status;
  final bool isPublished;
  final String? privateContact;
  final UploadFilePayload? image;
}

Future<ReportFormResult?> showReportFormDialog(
  BuildContext context, {
  Report? existing,
}) {
  return showDialog<ReportFormResult>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ReportFormDialog(existing: existing),
  );
}

class _ReportFormDialog extends StatefulWidget {
  const _ReportFormDialog({this.existing});

  final Report? existing;

  @override
  State<_ReportFormDialog> createState() => _ReportFormDialogState();
}

class _ReportFormDialogState extends State<_ReportFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late ReportType _type;
  late ReportStatus _status;
  late bool _isPublished;
  late DateTime _selectedDate;
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _locationController;
  late final TextEditingController _contactController;
  UploadFilePayload? _pickedImage;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? ReportType.found;
    _status = e?.status ?? ReportStatus.ditemukan;
    _isPublished = e?.isPublished ?? true;
    _selectedDate = (e != null ? DateTime.tryParse(e.eventDate) : null) ?? DateTime.now();
    _nameController = TextEditingController(text: e?.itemName ?? '');
    _descController = TextEditingController(text: e?.description ?? '');
    _locationController = TextEditingController(text: e?.location ?? '');
    _contactController = TextEditingController(text: e?.privateContact ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (!mounted) return;
        AppToast.show(context, 'Ukuran foto maksimal 5 MB.', isError: true);
        return;
      }
      setState(() {
        _pickedImage = UploadFilePayload(bytes: bytes, filename: file.name);
      });
    } catch (_) {
      if (!mounted) return;
      AppToast.show(context, 'Gagal memilih berkas foto.', isError: true);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ReportFormResult(
        type: _type,
        itemName: _nameController.text.trim(),
        description: _descController.text.trim(),
        location: _locationController.text.trim(),
        eventDate: DateFormatters.toApiDate(_selectedDate),
        status: _status,
        isPublished: _isPublished,
        privateContact: _contactController.text.trim(),
        image: _pickedImage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);
    final isEdit = widget.existing != null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 740),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isEdit ? 'Ubah Data Barang' : 'Tambah Barang Baru',
                      style: theme.textTheme.titleLarge?.copyWith(color: c.ink),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<ReportType>(
                        initialValue: _type,
                        decoration: const InputDecoration(labelText: 'Jenis Laporan'),
                        items: ReportType.values
                            .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _type = v);
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Barang',
                          hintText: 'Mis. Tumbler Stainless Hitam',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().length < 2) ? 'Minimal 2 karakter.' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi Singkat Publik',
                          hintText: 'Tulis ciri umum tanpa nomor identitas sensitif.',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().length < 5) ? 'Minimal 5 karakter.' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi',
                          hintText: 'Mis. Perpustakaan Pusat Lt. 2',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().length < 2) ? 'Lokasi wajib diisi.' : null,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(AppTokens.radiusControl),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Tanggal',
                                  suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                                ),
                                child: Text(
                                  DateFormatters.formatShortDate(
                                    DateFormatters.toApiDate(_selectedDate),
                                  ),
                                  style: TextStyle(color: c.ink, fontSize: 14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<ReportStatus>(
                              initialValue: _status,
                              decoration: const InputDecoration(labelText: 'Status'),
                              items: ReportStatus.values
                                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _status = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _contactController,
                        decoration: const InputDecoration(
                          labelText: 'Kontak / Catatan Internal Admin',
                          hintText: 'Hanya terlihat di Panel Admin',
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_outlined, size: 18),
                        label: Text(
                          _pickedImage != null
                              ? 'Foto dipilih: ${_pickedImage!.filename}'
                              : (widget.existing?.imageUrl != null
                                  ? 'Ganti Foto Barang (Opsional)'
                                  : 'Unggah Foto Barang (Opsional)'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Tampilkan di Dashboard Publik',
                          style: TextStyle(color: c.ink, fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          'Nonaktifkan bila masih menunggu verifikasi Admin.',
                          style: TextStyle(color: c.subtle, fontSize: 12.5),
                        ),
                        value: _isPublished,
                        onChanged: (v) => setState(() => _isPublished = v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: c.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _submit,
                    child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Barang'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
