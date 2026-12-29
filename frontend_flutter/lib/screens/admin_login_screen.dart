import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/admin_user.dart';
import '../services/auth_service.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_feedback.dart';
import '../widgets/campus_header.dart';
import '../widgets/motion_primitives.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({
    super.key,
    required this.onToggleTheme,
    required this.onLoginSuccess,
    this.authService,
  });

  final VoidCallback onToggleTheme;
  final ValueChanged<AuthSession> onLoginSuccess;
  final AuthService? authService;

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AuthService _authService;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    try {
      final session = await _authService.login(
        username: _usernameController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      widget.onLoginSuccess(session);
    } catch (err) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppToast.show(context, err.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.campus;
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          CampusHeader(
            onToggleTheme: widget.onToggleTheme,
            showBackButton: true,
            pageTitle: 'Masuk Admin',
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: QuickEntrance(
                    child: Container(
                      padding: const EdgeInsets.all(28),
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
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Akses Petugas Admin',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: c.ink,
                                fontSize: 25,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Halaman ini khusus Admin untuk moderasi laporan, mengelola jadwal ketemuan, dan mencatat serah terima.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: c.muted,
                              ),
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _usernameController,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.username],
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Username wajib diisi.' : null,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Tampilkan password'
                                      : 'Sembunyikan password',
                                  onPressed: () =>
                                      setState(() => _obscurePassword = !_obscurePassword),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                  ),
                                ),
                              ),
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Password wajib diisi.' : null,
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
                                  : const Text('Masuk ke Panel Admin'),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Mahasiswa, dosen, dan pegawai tidak memerlukan login untuk melihat pengumuman atau mengirim laporan.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(color: c.subtle),
                            ),
                          ],
                        ),
                      ),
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
}
