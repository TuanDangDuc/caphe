import 'package:flutter/foundation.dart';

/// Địa chỉ backend Spring Boot dùng cho đồng bộ dữ liệu và bảng giá.
///
/// - Mặc định ở môi trường production (release build hoặc `--dart-define=APP_ENV=prod`)
///   sẽ dùng `https://acf.anhchuno.id.vn`.
/// - Ở môi trường phát triển cục bộ (`debug`/`profile`, web `localhost`, hoặc
///   `--dart-define=APP_ENV=local`) giữ nguyên `http://localhost:8080`
///   (hoặc `http://10.0.2.2:8080` trên máy ảo Android).
/// - Có thể ghi đè bất kỳ lúc nào bằng:
///   `flutter run --dart-define=API_BASE_URL=https://acf.anhchuno.id.vn`
class ApiConfig {
  const ApiConfig._();

  static const String productionBaseUrl = 'https://acf.anhchuno.id.vn';
  static const String _override = String.fromEnvironment('API_BASE_URL');
  static const String _env = String.fromEnvironment('APP_ENV');

  static bool get hasOverride => _override.trim().isNotEmpty;

  static String get baseUrl => resolveBaseUrl(
        overrideUrl: _override,
        appEnv: _env,
        isReleaseMode: kReleaseMode,
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
        webHost: kIsWeb ? Uri.base.host : null,
      );

  @visibleForTesting
  static String resolveBaseUrl({
    String overrideUrl = '',
    String appEnv = '',
    bool isReleaseMode = false,
    bool isWeb = false,
    TargetPlatform platform = TargetPlatform.android,
    String? webHost,
  }) {
    var trimmedOverride = overrideUrl.trim();
    if (trimmedOverride.isNotEmpty) {
      while (trimmedOverride.endsWith('/')) {
        trimmedOverride =
            trimmedOverride.substring(0, trimmedOverride.length - 1);
      }
      if (trimmedOverride.isNotEmpty) return trimmedOverride;
    }

    final normalizedEnv = appEnv.trim().toLowerCase();
    if (normalizedEnv == 'prod' || normalizedEnv == 'production') {
      return productionBaseUrl;
    }
    if (normalizedEnv == 'dev' ||
        normalizedEnv == 'development' ||
        normalizedEnv == 'local') {
      return _localBaseUrl(isWeb: isWeb, platform: platform);
    }

    if (isReleaseMode) {
      final host = (webHost ?? '').trim().toLowerCase();
      if (isWeb &&
          (host == 'localhost' ||
              host == '127.0.0.1' ||
              host == '::1' ||
              host == '[::1]')) {
        return _localBaseUrl(isWeb: isWeb, platform: platform);
      }
      return productionBaseUrl;
    }

    return _localBaseUrl(isWeb: isWeb, platform: platform);
  }

  static String _localBaseUrl({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    // Máy ảo Android nhìn thấy máy tính qua 10.0.2.2, desktop/web dùng localhost.
    if (!isWeb && platform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }
}
