import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/appointment.dart';
import '../models/report.dart';
import '../services/appointment_service.dart';
import '../theme/app_tokens.dart';
import '../utils/date_formatters.dart';
import '../widgets/app_feedback.dart';
import '../widgets/campus_header.dart';
import '../widgets/motion_primitives.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({
    super.key,
    required this.report,
    required this.onToggleTheme,
    this.appointmentService,
  });

  final Report report;
  final VoidCallback onToggleTheme;
  final AppointmentService? appointmentService;

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AppointmentService _service;

  final _aliasController = TextEditingController();
  final _contactController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  bool _submitting = false;
  AppointmentSubmissionResult? _result;

  @override
  void initState() {
    super.initState();
    _service = widget.appointmentService ?? AppointmentService();
  }

  @override
  void dispose() {
    _aliasController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      final res = await _service.submitAppointment(
        reportId: widget.report.id,
        requesterAlias: _aliasController.text,
        privateContact: _contactController.text,
        scheduledDate: DateFormatters.toApiDate(_selectedDate),
        scheduledTime: DateFormatters.toApiTime(_selectedTime.hour, _selectedTime.minute),
        notes: _notesController.text,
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
            pageTitle: 'Jadwal Ketemuan',
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 28, hPad, 48),
                    child: QuickEntrance(
                      child: _result != null
                          ? _AppointmentSuccessCard(result: _result!)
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
    final r = widget.report;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Atur Jadwal Ketemuan',
          style: theme.textTheme.headlineMedium?.copyWith(color: c.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'Pilih waktu yang tersedia untuk bertemu Admin di pos pengambilan barang.',
          style: theme.textTheme.bodyMedium?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r.reportCode,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: c.subtle,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                r.itemName,
                style: theme.textTheme.titleMedium?.copyWith(color: c.ink),
              ),
              const SizedBox(height: 4),
              Text(
                'Lokasi temuan: ${r.location}',
                style: theme.textTheme.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.stageBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.handshake_outlined, size: 19, color: c.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Verifikasi kepemilikan dilakukan secara tatap muka saat ketemuan dengan Admin, bukan melalui formulir pertanyaan di aplikasi.',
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
        const SizedBox(height: 20),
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
                  controller: _aliasController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama Panggilan / Inisial',
                    hintText: 'Mis. Mahasiswa A atau Dosen B',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Minimal 2 karakter.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contactController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Kontak Privat (Khusus Admin)',
                    hintText: 'WhatsApp atau email untuk konfirmasi jadwal',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 5) ? 'Kontak privat wajib diisi.' : null,
                ),
                const SizedBox(height: 16),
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
                      child: InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(AppTokens.radiusControl),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Jam',
                            suffixIcon: Icon(Icons.schedule_outlined, size: 18),
                          ),
                          child: Text(
                            '${DateFormatters.toApiTime(_selectedTime.hour, _selectedTime.minute)} WIB',
                            style: TextStyle(color: c.ink, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Singkat (Opsional)',
                    hintText: 'Mis. Bisa hadir setelah jam kuliah siang.',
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
                      : const Text('Ajukan Jadwal Ketemuan'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AppointmentSuccessCard extends StatelessWidget {
  const _AppointmentSuccessCard({required this.result});

  final AppointmentSubmissionResult result;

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
              Icons.event_available_rounded,
              size: 28,
              color: c.isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Jadwal Diajukan',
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.stageBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                Text(
                  result.itemName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(color: c.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  '${DateFormatters.formatShortDate(result.scheduledDate)}  ·  ${DateFormatters.formatTimeLabel(result.scheduledTime)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: c.muted,
                    fontWeight: FontWeight.w500,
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
              child: const Text('Selesai'),
            ),
          ),
        ],
      ),
    );
  }
}
