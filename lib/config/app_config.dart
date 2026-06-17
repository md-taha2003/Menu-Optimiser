class AppConfig {
  const AppConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const currencySymbol = String.fromEnvironment(
    'CURRENCY_SYMBOL',
    defaultValue: '\u00A3',
  );
  static const parseMenuFunction = 'parse-menu';

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  static void validate() {
    if (!isConfigured) {
      throw const FormatException(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY. '
        'Run with --dart-define-from-file=config.local.json.',
      );
    }
  }
}
