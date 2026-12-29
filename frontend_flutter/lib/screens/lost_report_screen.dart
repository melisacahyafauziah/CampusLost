import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/report.dart';
import '../services/api_client.dart';
import '../services/report_service.dart';
import '../theme/app_tokens.dart';
import '../utils/date_formatters.dart';
import '../widgets/app_feedback.dart';
import '../widgets/campus_header.dart';
import '../widgets/motion_primitives.dart';

class LostReportScreen extends StatefulWidget {
  const LostReportScreen({
    super.key,
    required this.onToggleTheme,
    this.reportService,
  });

  final VoidCallback onToggleTheme;
  final ReportService? reportService;

  @override
  State<LostReportScreen> createState() => _LostReportScreenState();
}

class _LostReportScreenState extends State<LostReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final ReportService _reportService;

  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  UploadFilePayload? _selectedImage;
  bool _submitting = false;
  LostReportSubmissionResult? _result;

  @override
  void initState() {
    super.initState();
    _reportService = widget.reportService ?? ReportService();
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
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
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
        _selectedImage = UploadFilePayload(bytes: bytes, filename: file.name);
      });
    } catch (_) {
      if (!mounted) return;
      AppToast.show(context, 'Tidak dapat membuka galeri foto.', isError: true);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      final res = await _reportService.submitLostReport(
        itemName: _nameController.text,
        description: _descController.text,
        location: _locationController.text,
        eventDate: DateFormatters.toApiDate(_selectedDate),
        privateContact: _contactController.text,
        image: _selectedImage,
      );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _result = res;
        _submitting = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppToast.show(context, err.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPad = screenWidth >= AppTokens.breakpointTablet ? 28.0 : 18.0;

    return Scaffold(
      body: Column(
        children: [
          CampusHeader(
            onToggleTheme: widget.onToggleTheme,
            showBackButton: true,
            pageTitle: 'Lapor Barang Hilang',
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 28, hPad, 48),
                    child: QuickEntrance(
                      child: _result != null
                          ? _SuccessCard(result: _result!)
                          : _buildForm(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Laporan Kehilangan Anonim',
          style: theme.textTheme.headlineMedium?.copyWith(color: c.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'Kirim laporan tanpa login. Setelah ditinjau Admin, pengumuman barang akan tampil di dashboard publik.',
          style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.stageBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, size: 19, color: c.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Kontak Aman: Nama asli, NIM, dan nomor HP tidak pernah ditampilkan ke publik atau dikirim melalui endpoint publik.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: c.ink,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            border: Border.all(color: c.border),
            boxShadow: c.cardShadow,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama Barang',
                    hintText: 'Mis. Kalkulator Ilmiah Casio',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Masukkan nama barang.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Ciri Barang',
                    hintText: 'Warna, ukuran, atau ciri umum. Hindari menulis nomor KTP/NIM.',
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Tuliskan deskripsi minimal 5 karakter.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi Terakhir Terlihat',
                    hintText: 'Mis. Ruang B-304 atau Kantin Utama',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Lokasi terakhir wajib diisi.' : null,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(AppTokens.radiusControl),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Perkiraan Tanggal Kehilangan',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(
                      DateFormatters.formatShortDate(
                        DateFormatters.toApiDate(_selectedDate),
                      ),
                      style: TextStyle(color: c.ink, fontSize: 14.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contactController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Kontak Privat (Khusus Admin)',
                    hintText: 'Nomor WhatsApp atau email kampus Anda',
                    helperText: 'Hanya dapat dilihat petugas Admin setelah login.',
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Masukkan kontak privat yang dapat dihubungi Admin.'
                      : null,
                ),
                const SizedBox(height: 18),
                Text(
                  'Foto Barang (Opsional)',
                  style: theme.textTheme.labelLarge?.copyWith(color: c.ink),
                ),
                const SizedBox(height: 8),
                if (_selectedImage != null) ...[
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppTokens.radiusControl),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Image.memory(
                            _selectedImage!.bytes,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton.filled(
                          tooltip: 'Hapus Foto',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(alpha: 0.72),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => setState(() => _selectedImage = null),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: _submitting ? null : _pickImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 19),
                  label: Text(
                    _selectedImage != null
                        ? 'Ganti Foto (${_selectedImage!.filename})'
                        : 'Pilih Foto JPG, PNG, atau WebP',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: c.isDark ? AppTokens.lightInk : Colors.white,
                          ),
                        )
                      : const Text('Kirim Laporan Aman'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({required this.result});

  final LostReportSubmissionResult result;

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: c.border),
        boxShadow: c.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: c.isDark ? const Color(0xFF063A2B) : const Color(0xFFD1FAE5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              size: 28,
              color: c.isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Laporan Terkirim',
            style: theme.textTheme.headlineMedium?.copyWith(color: c.ink),
          ),
          const SizedBox(height: 8),
          Text(
            result.message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: c.stageBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                Text(
                  'Kode Referensi Laporan',
                  style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  result.reportCode,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: c.ink,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Kembali ke Dashboard'),
            ),
          ),
        ],
      ),
    );
  }
}
