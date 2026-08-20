
class AppConfig {
  static const collectorId = 'c_mt0e2taf22tsir2jsj';
  static const apiBase = 'https://api.brightdata.com';
  static const demoUrl =
      'https://shopalto.xyz/product/aurora-wireless-headphones';

 
  static const apiToken = String.fromEnvironment(
    'BRIGHT_DATA_API_TOKEN',
    defaultValue: '',
  );

  static bool get hasToken => apiToken.trim().isNotEmpty;
}
