abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const shelfHost = String.fromEnvironment(
    'SHELF_HOST',
    defaultValue: '6b1a4a7c9db001fe3a893f65.mockapi.io',
  );
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
