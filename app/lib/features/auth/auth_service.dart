import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../services/api/api_config.dart';

class AuthService {
  // Địa chỉ backend: emulator Android tự dùng 10.0.2.2 thay cho localhost.
  static String get baseUrl => ApiConfig.baseUrl;

  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _tokenKey = 'access_token';
  static const String _tokenTypeKey = 'token_type';
  static const String _nongHoIdKey = 'nong_ho_id';
  static const String _hoTenKey = 'nong_ho_ho_ten';
  static const String _accountLabelKey = 'nong_ho_account_label';
  static const String _khuVucKey = 'nong_ho_khu_vuc';
  static const List<String> _snapshotStorageKeys = <String>[
    'caphe.farm.snapshot.v1',
    'caphe.farm.snapshot.v2',
  ];

  // =========================
  // GỬI OTP SỐ ĐIỆN THOẠI
  // =========================

  static Future<Map<String, dynamic>> sendPhoneOtp({
    required String phone,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/otp/send'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'soDienThoai': phone.trim(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': true,
          'message': data['message'] ?? 'Đã gửi mã OTP.',
          'expiresInSeconds':
              data['expiresInSeconds'] ?? 300,
        };
      }

      return {
        'success': false,
        'statusCode': response.statusCode,
        'message': data['message'] ??
            'Không thể gửi mã OTP.',
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Kết nối quá thời gian chờ.',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Không thể kết nối máy chủ. Hãy kiểm tra backend.',
      };
    }
  }

  // =========================
  // XÁC NHẬN OTP SỐ ĐIỆN THOẠI
  // =========================

  static Future<Map<String, dynamic>> verifyPhoneOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/otp/verify'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'soDienThoai': phone.trim(),
              'otp': otp.trim(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return await _saveAuthResponse(
          data,
          accountLabel: phone.trim(),
        );
      }

      return {
        'success': false,
        'message': data['message'] ??
            'Mã OTP không hợp lệ hoặc đã hết hạn.',
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Kết nối quá thời gian chờ.',
      };
    } catch (e) {
      return {
        'success': false,
        'message':
            'Không thể kết nối máy chủ. Hãy kiểm tra backend.',
      };
    }
  }

  // =========================
  // GỬI OTP EMAIL
  // =========================

  static Future<Map<String, dynamic>> sendEmailOtp({
    required String email,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/email-otp/send'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim().toLowerCase(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return {
          'success': true,
          'message':
              data['message'] ?? 'Đã gửi mã OTP đến email.',
          'expiresInSeconds':
              data['expiresInSeconds'] ?? 300,
        };
      }

      return {
        'success': false,
        'statusCode': response.statusCode,
        'message': data['message'] ??
            'Không thể gửi mã OTP đến email.',
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Kết nối quá thời gian chờ.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Không thể kết nối máy chủ.',
      };
    }
  }

  // =========================
  // XÁC NHẬN OTP EMAIL
  // =========================

  static Future<Map<String, dynamic>> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/auth/email-otp/verify'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': email.trim().toLowerCase(),
              'otp': otp.trim(),
            }),
          )
          .timeout(const Duration(seconds: 20));

      final data = _decodeResponse(response);

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        return await _saveAuthResponse(
          data,
          accountLabel: email.trim().toLowerCase(),
        );
      }

      return {
        'success': false,
        'message': data['message'] ??
            'OTP không hợp lệ hoặc đã hết hạn.',
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Kết nối quá thời gian chờ.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Không thể kết nối máy chủ.',
      };
    }
  }

  // =========================
  // ĐĂNG NHẬP / ĐĂNG KÝ MẬT KHẨU
  // =========================

  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) =>
      _postAuth(
        '/api/auth/login',
        {'identifier': identifier.trim(), 'password': password},
        accountLabel: identifier.trim(),
        fallbackError: 'Tài khoản hoặc mật khẩu không đúng.',
      );

  static Future<Map<String, dynamic>> register({
    required String hoTen,
    required String identifier,
    required String password,
    String? khuVuc,
  }) =>
      _postAuth(
        '/api/auth/register',
        {
          'hoTen': hoTen.trim(),
          'identifier': identifier.trim(),
          'password': password,
          if (khuVuc != null && khuVuc.trim().isNotEmpty)
            'khuVuc': khuVuc.trim(),
        },
        accountLabel: identifier.trim(),
        fallbackError: 'Không thể đăng ký tài khoản.',
      );

  static Future<Map<String, dynamic>> resetPassword({
    required String identifier,
    required String otp,
    required String newPassword,
  }) =>
      _postAuth(
        '/api/auth/reset-password',
        {
          'identifier': identifier.trim(),
          'otp': otp.trim(),
          'newPassword': newPassword,
        },
        accountLabel: identifier.trim(),
        fallbackError: 'Không thể đặt lại mật khẩu.',
      );

  static Future<Map<String, dynamic>> _postAuth(
    String path,
    Map<String, dynamic> body, {
    required String accountLabel,
    required String fallbackError,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      final data = _decodeResponse(response);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return await _saveAuthResponse(data, accountLabel: accountLabel);
      }
      return {
        'success': false,
        'message': data['message']?.toString().isNotEmpty == true
            ? data['message'].toString()
            : fallbackError,
      };
    } on TimeoutException {
      return {
        'success': false,
        'message': 'Kết nối quá thời gian chờ.',
      };
    } catch (_) {
      return {
        'success': false,
        'message': 'Không thể kết nối máy chủ. Hãy kiểm tra backend.',
      };
    }
  }

  // =========================
  // LƯU JWT SAU ĐĂNG NHẬP
  // =========================

  static Future<Map<String, dynamic>> _saveAuthResponse(
    Map<String, dynamic> data, {
    String? accountLabel,
  }) async {
    final token = data['accessToken']?.toString();
    final nongHoId = data['nongHoId']?.toString();

    if (token == null ||
        token.isEmpty ||
        nongHoId == null ||
        nongHoId.isEmpty) {
      return {
        'success': false,
        'message':
            'Máy chủ không trả về đầy đủ thông tin xác thực.',
      };
    }

    final previousNongHoId = await _storage.read(key: _nongHoIdKey);
    final switchedAccount = previousNongHoId != null &&
        previousNongHoId.isNotEmpty &&
        previousNongHoId != nongHoId;
    if (switchedAccount) {
      for (final key in _snapshotStorageKeys) {
        await _storage.delete(key: key);
      }
    }

    final tokenType =
        data['tokenType']?.toString() ?? 'Bearer';

    await _storage.write(
      key: _tokenKey,
      value: token,
    );

    await _storage.write(
      key: _tokenTypeKey,
      value: tokenType,
    );

    await _storage.write(
      key: _nongHoIdKey,
      value: nongHoId,
    );

    final hoTen = data['hoTen']?.toString().trim() ?? '';
    if (hoTen.isNotEmpty && hoTen != 'Hà Hoa') {
      await _storage.write(key: _hoTenKey, value: hoTen);
    } else {
      await _storage.delete(key: _hoTenKey);
    }

    final resolvedLabel = (accountLabel?.trim().isNotEmpty == true)
        ? accountLabel!.trim()
        : (data['soDienThoai']?.toString().trim() ??
            data['email']?.toString().trim() ??
            '');
    if (resolvedLabel.isNotEmpty) {
      await _storage.write(
        key: _accountLabelKey,
        value: resolvedLabel,
      );
    } else {
      await _storage.delete(key: _accountLabelKey);
    }

    final khuVuc = data['khuVuc']?.toString().trim() ?? '';
    if (khuVuc.isNotEmpty && khuVuc != 'Vườn Minh Hòa') {
      await _storage.write(key: _khuVucKey, value: khuVuc);
    } else {
      await _storage.delete(key: _khuVucKey);
    }

    return {
      'success': true,
      'message': 'Đăng nhập thành công!',
      'token': token,
      'tokenType': tokenType,
      'nongHoId': nongHoId,
      'switchedAccount': switchedAccount,
      if (resolvedLabel.isNotEmpty) 'accountLabel': resolvedLabel,
      if (hoTen.isNotEmpty) 'hoTen': hoTen,
      if (khuVuc.isNotEmpty) 'khuVuc': khuVuc,
    };
  }

  // =========================
  // KIỂM TRA HẾT HẠN JWT
  // =========================

  static bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return false;
      }
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) {
        return false;
      }
      final exp = decoded['exp'];
      if (exp == null) {
        return false;
      }
      final expSeconds = (exp is num)
          ? exp.toInt()
          : (exp is String ? int.tryParse(exp) : null);
      if (expSeconds == null) {
        return false;
      }
      final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return nowSeconds >= expSeconds;
    } catch (_) {
      return false;
    }
  }

  // =========================
  // LẤY ACCESS TOKEN
  // =========================

  static Future<String?> getAccessToken() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return null;
    if (isTokenExpired(token)) {
      await logout();
      return null;
    }
    return token;
  }

  static Future<bool> isAuthenticated() async =>
      (await getAccessToken()) != null;

  // =========================
  // HEADER XÁC THỰC API
  // =========================

  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getAccessToken();

    final tokenType =
        await _storage.read(key: _tokenTypeKey) ?? 'Bearer';

    if (token == null || token.isEmpty) {
      return {};
    }

    return {
      'Authorization': '$tokenType $token',
      'Content-Type': 'application/json',
    };
  }

  // =========================
  // LẤY ID & THÔNG TIN HIỂN THỊ NÔNG HỘ
  // =========================

  static Future<String?> getNongHoId() {
    return _storage.read(key: _nongHoIdKey);
  }

  static Future<String> getDisplayFarmerName() async {
    try {
      final hoTen = (await _storage.read(key: _hoTenKey))?.trim();
      if (hoTen != null && hoTen.isNotEmpty && hoTen != 'Hà Hoa') {
        return hoTen;
      }
      final account = (await _storage.read(key: _accountLabelKey))?.trim();
      if (account != null && account.isNotEmpty) {
        return account;
      }
    } catch (_) {}
    return 'Chủ nông hộ';
  }

  static Future<String> getDisplayGardenName() async {
    try {
      final khuVuc = (await _storage.read(key: _khuVucKey))?.trim();
      if (khuVuc != null &&
          khuVuc.isNotEmpty &&
          khuVuc != 'Vườn Minh Hòa') {
        return khuVuc;
      }
    } catch (_) {}
    return 'Khu vườn của tôi';
  }

  // =========================
  // ĐĂNG XUẤT
  // =========================

  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _tokenTypeKey);
    await _storage.delete(key: _nongHoIdKey);
    await _storage.delete(key: _hoTenKey);
    await _storage.delete(key: _accountLabelKey);
    await _storage.delete(key: _khuVucKey);
    for (final key in _snapshotStorageKeys) {
      await _storage.delete(key: key);
    }
  }

  // =========================
  // ĐỌC JSON TỪ BACKEND
  // =========================

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (_) {
      return {};
    }
  }
}
