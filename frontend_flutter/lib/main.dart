import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/admin_user.dart';
import 'models/report.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/appointment_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/lost_report_screen.dart';
import 'screens/report_detail_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusLostApp());
}

class CampusLostApp extends StatefulWidget {
  const CampusLostApp({
    super.key,
    this.authService,
  });

  final AuthService? authService;

  @override
  State<CampusLostApp> createState() => _CampusLostAppState();
}

class _CampusLostAppState extends State<CampusLostApp> {
  static const _themeKey = 'campuslost_theme_mode';

  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final GlobalKey<DashboardScreenState> _dashboardKey =
      GlobalKey<DashboardScreenState>();

  late final AuthService _authService;
  ThemeMode _themeMode = ThemeMode.light;
  AuthSession? _adminSession;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      if (mounted && savedTheme == 'dark') {
        setState(() => _themeMode = ThemeMode.dark);
      }
      final restored = await _authService.restoreSession();
      if (mounted && restored != null) {
        setState(() => _adminSession = restored);
      }
    } catch (_) {
      // Abaikan jika penyimpanan lokal belum tersedia (mis. lingkungan test).
    }
  }

  Future<void> _toggleTheme() async {
    final next = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _themeMode = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, next == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {}
  }

  Future<void> _logoutAdmin() async {
    await _authService.logout();
    if (mounted) setState(() => _adminSession = null);
  }

  void _openLostForm() {
    _navKey.currentState?.push(
      MaterialPageRoute<bool>(
        builder: (_) => LostReportScreen(onToggleTheme: _toggleTheme),
      ),
    );
  }

  void _openDetail(Report report) {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (detailCtx) => ReportDetailScreen(
          report: report,
          onToggleTheme: _toggleTheme,
          onScheduleAppointment: () {
            _navKey.currentState?.push(
              MaterialPageRoute<bool>(
                builder: (_) => AppointmentScreen(
                  report: report,
                  onToggleTheme: _toggleTheme,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openAdmin() {
    final existing = _adminSession;
    if (existing != null) {
      _navKey.currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => AdminDashboardScreen(
            session: existing,
            onToggleTheme: _toggleTheme,
            onLogout: _logoutAdmin,
            onDataChanged: () => _dashboardKey.currentState?.refresh(),
          ),
        ),
      );
      return;
    }

    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (loginCtx) => AdminLoginScreen(
          onToggleTheme: _toggleTheme,
          authService: _authService,
          onLoginSuccess: (session) {
            setState(() => _adminSession = session);
            _navKey.currentState?.pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => AdminDashboardScreen(
                  session: session,
                  onToggleTheme: _toggleTheme,
                  onLogout: _logoutAdmin,
                  onDataChanged: () => _dashboardKey.currentState?.refresh(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusLost',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navKey,
      themeMode: _themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: DashboardScreen(
        key: _dashboardKey,
        onToggleTheme: _toggleTheme,
        onOpenLostForm: _openLostForm,
        onOpenDetail: _openDetail,
        onOpenAdmin: _openAdmin,
        isAdminLoggedIn: _adminSession != null,
      ),
    );
  }
}
