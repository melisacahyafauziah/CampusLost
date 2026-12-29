/// Konfigurasi tunggal URL backend CampusLost API (Vercel Serverless).
///
/// Saat deploy ke produksi, ganti [defaultBaseUrl] ke domain Vercel Anda,
/// misalnya: `https://campuslost-api.vercel.app/api`
///
/// Anda juga dapat menimpa URL saat build/run tanpa mengedit file ini:
/// ```bash
/// flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api
/// flutter build web --dart-define=API_BASE_URL=https://campuslost-api.vercel.app/api
/// ```
class ApiConfig {
  ApiConfig._();

  static const String defaultBaseUrl = 'https://campuslost-api.vercel.app/api';

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  static const Duration requestTimeout = Duration(seconds: 15);
  static const Duration uploadTimeout = Duration(seconds: 30);

  /// Normalisasi agar tidak ada trailing slash ganda saat menyusun URI.
  static String get normalizedBaseUrl {
    final trimmed = baseUrl.trim();
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }

  static Uri uri(String path) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBaseUrl$cleanPath');
  }
}
