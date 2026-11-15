import 'dart:convert';

import 'package:caphe_app/features/auth/auth_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

String _createJwt({required int expSeconds, Map<String, dynamic>? extra}) {
  final header = base64Url
      .encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})))
      .replaceAll('=', '');
  final payload = <String, dynamic>{
    'sub': '0912345678',
    'exp': expSeconds,
    ...?extra,
  };
  final body = base64Url
      .encode(utf8.encode(jsonEncode(payload)))
      .replaceAll('=', '');
  return '$header.$body.signature123';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('AuthService.isTokenExpired', () {
    test('returns false for unexpired token with future exp', () {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final token = _createJwt(expSeconds: nowSec + 3600);
      expect(AuthService.isTokenExpired(token), isFalse);
    });

    test('returns true for expired token with past exp', () {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final token = _createJwt(expSeconds: nowSec - 60);
      expect(AuthService.isTokenExpired(token), isTrue);
    });

    test('gracefully returns false for non-JWT strings (backward compatibility)', () {
      expect(AuthService.isTokenExpired('plain-mock-token-abc'), isFalse);
      expect(AuthService.isTokenExpired('only.two.parts'), isFalse);
      expect(AuthService.isTokenExpired('one.two.three.four'), isFalse);
      expect(AuthService.isTokenExpired(''), isFalse);
    });

    test('returns false if payload has no exp claim or is malformed', () {
      final header = base64Url.encode(utf8.encode('{}')).replaceAll('=', '');
      final body = base64Url
          .encode(utf8.encode(jsonEncode({'user': 'test'})))
          .replaceAll('=', '');
      final tokenWithoutExp = '$header.$body.sig';
      expect(AuthService.isTokenExpired(tokenWithoutExp), isFalse);

      const malformedToken = 'abc.invalid_base64_bad.xyz';
      expect(AuthService.isTokenExpired(malformedToken), isFalse);
    });
  });

  group('AuthService token expiration enforcement & session cleanup', () {
    const storage = FlutterSecureStorage();

    test('valid unexpired token is returned and isAuthenticated is true', () async {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final validToken = _createJwt(expSeconds: nowSec + 1800);

      await storage.write(key: 'access_token', value: validToken);
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-123');

      final retrieved = await AuthService.getAccessToken();
      expect(retrieved, equals(validToken));
      expect(await AuthService.isAuthenticated(), isTrue);

      final headers = await AuthService.getAuthHeaders();
      expect(headers['Authorization'], equals('Bearer $validToken'));
    });

    test('expired token clears storage and returns null (triggering re-auth)', () async {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final expiredToken = _createJwt(expSeconds: nowSec - 300);

      await storage.write(key: 'access_token', value: expiredToken);
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-123');

      // Calling getAccessToken should detect expiration, call logout(), and return null
      final retrieved = await AuthService.getAccessToken();
      expect(retrieved, isNull);
      expect(await AuthService.isAuthenticated(), isFalse);

      // Verify all stored auth keys were wiped
      expect(await storage.read(key: 'access_token'), isNull);
      expect(await storage.read(key: 'token_type'), isNull);
      expect(await storage.read(key: 'nong_ho_id'), isNull);

      final headers = await AuthService.getAuthHeaders();
      expect(headers, isEmpty);
    });
  });
}
