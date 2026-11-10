import 'package:flutter/foundation.dart';

/// Địa chỉ backend Spring Boot dùng cho đồng bộ dữ liệu và bảng giá.
///
/// Có thể ghi đè khi chạy:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080`
class ApiConfig {
  const ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static bool get hasOverride => _override.isNotEmpty;

  static String get baseUrl {
    if (hasOverride) return _override;
    // Máy ảo Android nhìn thấy máy tính qua 10.0.2.2, desktop dùng localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }
}
