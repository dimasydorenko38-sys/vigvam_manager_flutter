import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class StorageService {
  // 1. Приватний конструктор
  StorageService._internal();

  // 2. Єдиний екземпляр на весь додаток
  static final StorageService _instance = StorageService._internal();

  // 3. Фабричний конструктор, який завжди повертає той самий екземпляр
  factory StorageService() => _instance;

  static const _webOptions = WebOptions(
    dbName: 'VigVamAuth',
    publicKey: 'vigvam_secure_key',
  );

  // Тепер це не статика, а просто поле синглтона
  final _storage = const FlutterSecureStorage(webOptions: _webOptions);

  Future<void> saveTokens(String token, String refreshToken) async {
    await _storage.write(key: 'jwt_token', value: token);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<void> trySaveTokensFromMap(dynamic data) async {
    if (data != null && data is Map<String, dynamic>) {
      final String? token = data['token'];
      final String? refreshToken = data['refreshToken'];

      if (token != null && refreshToken != null) {
        await saveTokens(token, refreshToken);
        print("✅ Токени успішно збережено");
      } else {
        print("⚠️ Увага: У відповіді відсутні token або refreshToken");
      }
    }
  }

  // Робимо методи звичайними (не статичними), щоб звертатися через екземпляр
  Future<String?> getToken() async => await _storage.read(key: 'jwt_token');
  Future<String?> getRefreshToken() async => await _storage.read(key: 'refresh_token');

  Future<void> clearAuth() async {
    await _storage.deleteAll();
    print("🧹 Auth cleared");
  }
}