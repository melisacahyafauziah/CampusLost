import 'package:campuslost/models/admin_stats.dart';
import 'package:campuslost/models/admin_user.dart';
import 'package:campuslost/models/appointment.dart';
import 'package:campuslost/models/handover_record.dart';
import 'package:campuslost/models/report.dart';
import 'package:campuslost/screens/admin_dashboard_screen.dart';
import 'package:campuslost/screens/dashboard_screen.dart';
import 'package:campuslost/screens/report_detail_screen.dart';
import 'package:campuslost/services/admin_service.dart';
import 'package:campuslost/services/report_service.dart';
import 'package:campuslost/theme/app_theme.dart';
import 'package:campuslost/utils/date_formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeReportService extends ReportService {
  _FakeReportService(this.items);

  final List<Report> items;

  @override
  Future<List<Report>> fetchPublicReports() async => items;
}

class _FakeAdminService extends AdminService {
  @override
  Future<AdminStats> fetchStats(String token) async => const AdminStats(
        totalReports: 2,
        pendingModeration: 1,
        foundActive: 1,
        lostActive: 1,
        inProcess: 0,
        returnedCount: 0,
        pendingAppointments: 1,
        handoverCount: 1,
      );

  @override
  Future<List<Report>> fetchAllReports(String token) async => const [
        Report(
          id: 1,
          reportCode: 'CL-TM-2026-AAA111',
          type: ReportType.found,
          itemName: 'Tumbler Hitam',
          description: 'Ditemukan di lantai 2 perpustakaan.',
          location: 'Perpustakaan Pusat',
          eventDate: '2026-12-27',
          status: ReportStatus.ditemukan,
          privateContact: 'Ext. 204',
          isPublished: true,
        ),
        Report(
          id: 2,
          reportCode: 'CL-HL-2026-BBB222',
          type: ReportType.lost,
          itemName: 'Dompet Kartu',
          description: 'Warna cokelat tua di selasar.',
          location: 'Gedung Ekonomi',
          eventDate: '2026-12-28',
          status: ReportStatus.hilang,
          privateContact: 'kontak@kampus.example',
          isPublished: false,
        ),
      ];

  @override
  Future<List<Appointment>> fetchAppointments(String token) async => const [
        Appointment(
          id: 1,
          reportId: 1,
          reportCode: 'CL-TM-2026-AAA111',
          itemName: 'Tumbler Hitam',
          reportStatus: 'ditemukan',
          requesterAlias: 'Mahasiswa R',
          privateContact: 'r@kampus.example',
          scheduledDate: '2026-12-30',
          scheduledTime: '10:00',
          status: AppointmentStatus.menunggu,
        ),
      ];

  @override
  Future<List<HandoverRecord>> fetchHandovers(String token) async => const [
        HandoverRecord(
          id: 1,
          reportId: 1,
          reportCode: 'CL-TM-2026-AAA111',
          itemName: 'Tumbler Hitam',
          finderName: 'Petugas Perpus',
          receiverName: 'Mahasiswa Z',
          adminId: 1,
          adminName: 'Petugas Kemahasiswaan',
          handoverDate: '2026-12-29T10:30:00Z',
        ),
      ];
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Report model memetakan JSON publik tanpa private_contact', () {
    final report = Report.fromJson({
      'id': 1,
      'report_code': 'CL-TM-2026-ABC123',
      'type': 'found',
      'item_name': 'Kunci Motor',
      'description': 'Gantungan kulit cokelat.',
      'location': 'Parkir Teknik',
      'event_date': '2026-12-27',
      'status': 'ditemukan',
    });

    expect(report.privateContact, isNull);
    expect(report.canScheduleAppointment, isTrue);
    expect(report.status.label, 'Ditemukan');
  });

  test('DateFormatters memformat tanggal & jam Bahasa Indonesia', () {
    expect(DateFormatters.formatShortDate('2026-12-29'), '29 Des 2026');
    expect(DateFormatters.formatTimeLabel('14:30:00'), '14:30 WIB');
    expect(DateFormatters.toApiDate(DateTime(2026, 5, 4)), '2026-05-04');
  });

  testWidgets('Dashboard tampil tanpa login dan responsif di desktop & mobile', (tester) async {
    final reports = const [
      Report(
        id: 1,
        reportCode: 'CL-TM-2026-A1',
        type: ReportType.found,
        itemName: 'Tumbler Stainless Hitam',
        description: 'Tutup bambu ditemukan di meja baca lantai 2.',
        location: 'Perpustakaan Pusat',
        eventDate: '2026-12-27',
        status: ReportStatus.ditemukan,
      ),
      Report(
        id: 2,
        reportCode: 'CL-HL-2026-B2',
        type: ReportType.lost,
        itemName: 'Kalkulator Casio FX-991',
        description: 'Casing abu-abu tua tertinggal di ruang kuliah.',
        location: 'Ruang B-304',
        eventDate: '2026-12-25',
        status: ReportStatus.hilang,
      ),
    ];

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DashboardScreen(
          onToggleTheme: () {},
          onOpenLostForm: () {},
          onOpenDetail: (_) {},
          onOpenAdmin: () {},
          isAdminLoggedIn: false,
          reportService: _FakeReportService(reports),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tumbler Stainless Hitam'), findsOneWidget);
    expect(find.text('Kalkulator Casio FX-991'), findsOneWidget);
    expect(find.text('Lapor Barang Hilang'), findsOneWidget);
    expect(find.text('Masuk Admin'), findsOneWidget);

    // Uji layar mobile 390px tanpa overflow
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Detail barang ditemukan menampilkan tombol Atur Jadwal Ketemuan', (tester) async {
    const foundReport = Report(
      id: 1,
      reportCode: 'CL-TM-2026-A1',
      type: ReportType.found,
      itemName: 'Kunci Motor Lipat',
      description: 'Gantungan kulit cokelat tua.',
      location: 'Area Parkir Teknik',
      eventDate: '2026-12-26',
      status: ReportStatus.ditemukan,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: ReportDetailScreen(
          report: foundReport,
          onToggleTheme: () {},
          onScheduleAppointment: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Atur Jadwal Ketemuan'), findsOneWidget);
    expect(find.textContaining('tatap muka'), findsOneWidget);
  });

  testWidgets('Panel Admin menampilkan 3 tab termasuk Riwayat Serah Terima', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AdminDashboardScreen(
          session: const AuthSession(
            token: 'fake-jwt',
            admin: AdminUser(id: 1, username: 'admin', fullName: 'Petugas Kemahasiswaan'),
          ),
          onToggleTheme: () {},
          onLogout: () async {},
          onDataChanged: () {},
          adminService: _FakeAdminService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menunggu Moderasi'), findsWidgets);
    expect(find.text('Setujui & Tampilkan'), findsOneWidget);

    await tester.tap(find.textContaining('Riwayat Serah Terima'));
    await tester.pumpAndSettle();

    expect(find.text('Petugas Perpus'), findsOneWidget);
    expect(find.text('Mahasiswa Z'), findsOneWidget);
    expect(find.text('Catat Serah Terima'), findsOneWidget);
  });
}
