import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../features/auth/auth_service.dart';
import 'api_config.dart';

/// API sao lưu / phục hồi toàn bộ sổ tay của nông hộ.
abstract class FarmSnapshotApi {
  /// Trả về snapshot trên máy chủ, hoặc null nếu máy chủ chưa có dữ liệu.
  Future<Map<String, dynamic>?> download(String farmId);

  Future<void> upload(String farmId, Map<String, dynamic> snapshot);
}

/// Bản mock: hành xử như một máy chủ lưu trữ trong bộ nhớ.
/// Dùng khi chưa cấu hình backend để luồng sao lưu vẫn chạy được.
class MockFarmSnapshotApi implements FarmSnapshotApi {
  MockFarmSnapshotApi({Map<String, Map<String, dynamic>>? seed}) {
    if (seed != null) _server.addAll(seed);
  }

  static final Map<String, Map<String, dynamic>> _server =
      <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> download(String farmId) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final snapshot = _server[farmId];
    if (snapshot == null) return null;
    return Map<String, dynamic>.from(snapshot);
  }

  @override
  Future<void> upload(String farmId, Map<String, dynamic> snapshot) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _server[farmId] = Map<String, dynamic>.from(snapshot);
  }
}

/// Gọi backend Spring Boot thật:
/// `GET  {baseUrl}/api/nong-ho/{farmId}/snapshot`
/// `POST {baseUrl}/api/nong-ho/{farmId}/snapshot`
class SpringFarmSnapshotApi implements FarmSnapshotApi {
  const SpringFarmSnapshotApi({this.baseUrl});

  final String? baseUrl;

  String get _base => baseUrl ?? ApiConfig.baseUrl;

  @override
  Future<Map<String, dynamic>?> download(String farmId) async {
    final response = await http.get(
      Uri.parse('$_base/api/nong-ho/$farmId/snapshot'),
      headers: await AuthService.getAuthHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 404 || response.statusCode == 204) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('Máy chủ trả về ${response.statusCode}.');
    }
    if (response.bodyBytes.isEmpty) return null;
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return null;
  }

  @override
  Future<void> upload(String farmId, Map<String, dynamic> snapshot) async {
    final response = await http
        .post(
          Uri.parse('$_base/api/nong-ho/$farmId/snapshot'),
          headers: await AuthService.getAuthHeaders(),
          body: jsonEncode(snapshot),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException('Máy chủ trả về ${response.statusCode}.');
    }
  }
}

/// Chọn backend đồng bộ: dùng Spring Boot khi có API_BASE_URL,
/// ngược lại dùng mock để app vẫn chạy độc lập.
FarmSnapshotApi defaultFarmSnapshotApi() {
  if (ApiConfig.hasOverride) {
    return SpringFarmSnapshotApi(baseUrl: ApiConfig.baseUrl);
  }
  return MockFarmSnapshotApi();
}

/// Không dùng trực tiếp, chỉ để tránh cảnh báo biến không dùng khi build web.
bool get isSyncBackendConfigured => ApiConfig.hasOverride;

@visibleForTesting
void resetMockServer() => MockFarmSnapshotApi._server.clear();
