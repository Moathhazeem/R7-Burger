import 'package:latlong2/latlong.dart';

class R7Config {
  R7Config._();

  /// Override with --dart-define=API_BASE_URL=... when needed.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://r7-burger.onrender.com/api',
  );
  static const int apiTimeoutSeconds =
      int.fromEnvironment('API_TIMEOUT_SECONDS', defaultValue: 60);

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Base origin derived by stripping trailing `/api` from [apiBaseUrl].
  static String get serverOrigin {
    final trimmed = apiBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.endsWith('/api')) {
      return trimmed.substring(0, trimmed.length - 4);
    }
    return trimmed;
  }

  /// Resolves relative image paths returned by `server.ts` (e.g. `/src/assets/...` or `/assets/...`)
  /// into absolute URLs pointing at the running backend/dev server.
  static String resolveImageUrl(String rawUrl) {
    if (rawUrl.isEmpty) return '';
    if (rawUrl.startsWith('http://') || rawUrl.startsWith('https://')) {
      return rawUrl;
    }
    final normalized = rawUrl.startsWith('/') ? rawUrl : '/$rawUrl';
    return '$serverOrigin$normalized';
  }

  static const String brandLogoPath = '/assets/aistudio/download_89e9b4da.jpg';
  static String get brandLogoUrl => resolveImageUrl(brandLogoPath);

  static const double baseDeliveryFee = 12.0;
  static const double freeDeliveryThreshold = 120.0;

  // R7 Burger & Maxecani main branch coordinates in Nablus, Palestine
  static const LatLng nablusBranchCoords = LatLng(32.2211, 35.2544);
  static const LatLng nablusDefaultCustomerCoords = LatLng(32.2228, 35.2396);
  static const String branchLabelAr = 'فرع R7 الرئيسي · نابلس';
  static const String defaultCityAr = 'نابلس';
}
