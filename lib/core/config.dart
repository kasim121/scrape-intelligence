/// Hackathon collector. This ID is the proof for judges — do not recreate it.
class AppConfig {
  static const collectorId = 'c_mt0e2taf22tsir2jsj';
  static const apiBase = 'https://api.brightdata.com';
  static const demoUrl =
      'https://shopalto.xyz/product/aurora-wireless-headphones';

  /// Pass at run time:
  /// `flutter run --dart-define=BRIGHT_DATA_API_TOKEN=your_token`
  static const apiToken = String.fromEnvironment(
    'BRIGHT_DATA_API_TOKEN',
    defaultValue: '',
  );

  static bool get hasToken => apiToken.trim().isNotEmpty;
}
