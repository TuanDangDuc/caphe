import 'dart:convert';

import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/auth/auth_screen.dart';
import 'package:caphe_app/features/auth/auth_service.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:caphe_app/ui/screens/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final secureStorageMap = <String, String>{};

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'read') {
          return secureStorageMap[methodCall.arguments['key']];
        } else if (methodCall.method == 'write') {
          secureStorageMap[methodCall.arguments['key']] =
              methodCall.arguments['value']?.toString() ?? '';
          return null;
        } else if (methodCall.method == 'delete') {
          secureStorageMap.remove(methodCall.arguments['key']);
          return null;
        } else if (methodCall.method == 'deleteAll') {
          secureStorageMap.clear();
          return null;
        }
        return null;
      },
    );
  });

  setUp(() {
    secureStorageMap.clear();
  });

  Widget buildAuthApp() {
    return AppScope(
      store: AppStore.seeded(),
      child: MaterialApp(
        theme: buildAppTheme(),
        home: const AuthScreen(),
      ),
    );
  }

  group('R1.1 OTP Authentication Failure Enforcement - Tier 1: Feature Coverage', () {
    testWidgets('Phone OTP verification failure strictly blocks navigation and displays error message', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi mã OTP.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/otp/verify') {
          // Server rejects OTP
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'success': false,
              'message': 'Mã OTP không đúng hoặc đã hết hiệu lực.',
            })),
            400,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        // 1. Enter phone number
        await tester.enterText(find.byType(TextField).first, '0912345678');
        await tester.pumpAndSettle();

        // 2. Tap Send OTP
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        // Verify OTP input appeared
        expect(find.text('Mã xác nhận OTP'), findsOneWidget);

        // 3. Enter wrong OTP
        final otpField = find.widgetWithText(TextField, 'Mã xác nhận OTP');
        await tester.enterText(otpField, '123456');
        await tester.pumpAndSettle();

        // 4. Tap Confirm Login
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // 5. Verification of R1.1:
        // - AppShell is NOT rendered (navigation was strictly blocked!)
        expect(find.byType(AppShell), findsNothing);
        // - User is still on AuthScreen
        expect(find.byType(AuthScreen), findsOneWidget);
        // - Error message from result['message'] is displayed in SnackBar
        expect(find.text('Mã OTP không đúng hoặc đã hết hiệu lực.'), findsOneWidget);
      }, () => mockClient);
    });

    testWidgets('Email OTP verification failure strictly blocks navigation and displays error message', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/email-otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi mã OTP email.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/email-otp/verify') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'success': false,
              'message': 'Mã OTP email không hợp lệ.',
            })),
            400,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        // 1. Switch to Email login
        await tester.tap(find.text('Email'));
        await tester.pumpAndSettle();

        // 2. Enter email
        await tester.enterText(find.byType(TextField).first, 'farmer@caphe.vn');
        await tester.pumpAndSettle();

        // 3. Request OTP
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        expect(find.text('Mã xác nhận OTP'), findsOneWidget);

        // 4. Enter invalid OTP
        await tester.enterText(find.widgetWithText(TextField, 'Mã xác nhận OTP'), '999999');
        await tester.pumpAndSettle();

        // 5. Submit verification
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // Strictly blocks navigation
        expect(find.byType(AppShell), findsNothing);
        expect(find.byType(AuthScreen), findsOneWidget);
        expect(find.text('Mã OTP email không hợp lệ.'), findsOneWidget);
      }, () => mockClient);
    });

    testWidgets('Phone OTP success navigates to AppShell', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi OTP.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/otp/verify') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'accessToken': 'valid-jwt-token-777',
              'tokenType': 'Bearer',
              'nongHoId': 'nong-ho-daklak-101',
            })),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '0988776655');
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        await tester.enterText(find.widgetWithText(TextField, 'Mã xác nhận OTP'), '654321');
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // Navigation occurs to AppShell on success
        expect(find.byType(AppShell), findsOneWidget);
        expect(secureStorageMap['access_token'], 'valid-jwt-token-777');
        expect(secureStorageMap['nong_ho_id'], 'nong-ho-daklak-101');
      }, () => mockClient);
    });
  });

  group('R1.1 OTP Authentication Failure Enforcement - Tier 2: Boundary & Corner Cases', () {
    testWidgets('Empty OTP input strictly blocks submission without calling verify endpoint', (tester) async {
      var verifyEndpointCalled = false;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi OTP.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/otp/verify') {
          verifyEndpointCalled = true;
          return http.Response('{"success":false}', 400);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '0912345678');
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        // Leave OTP input empty and tap confirm
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        expect(verifyEndpointCalled, isFalse);
        expect(find.byType(AppShell), findsNothing);
        expect(find.text('Vui lòng nhập mã OTP.'), findsOneWidget);
      }, () => mockClient);
    });

    testWidgets('Server 500 error during OTP verification strictly blocks navigation', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi OTP.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/otp/verify') {
          return http.Response('Internal Server Error', 500);
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '0912345678');
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        await tester.enterText(find.widgetWithText(TextField, 'Mã xác nhận OTP'), '112233');
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // Blocked navigation
        expect(find.byType(AppShell), findsNothing);
        expect(find.byType(AuthScreen), findsOneWidget);
      }, () => mockClient);
    });

    testWidgets('Server response missing tokens strictly blocks navigation and reports error', (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi OTP.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/otp/verify') {
          // Status 200 but payload has empty accessToken
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'accessToken': '',
              'nongHoId': '',
            })),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '0912345678');
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        await tester.enterText(find.widgetWithText(TextField, 'Mã xác nhận OTP'), '112233');
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // Blocked navigation because token is missing
        expect(find.byType(AppShell), findsNothing);
        expect(find.text('Máy chủ không trả về đầy đủ thông tin xác thực.'), findsOneWidget);
      }, () => mockClient);
    });

    test('AuthService.verifyPhoneOtp direct test: returns success: false on HTTP 400', () async {
      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({'message': 'Mã OTP đã hết hạn'})),
          400,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        final result = await AuthService.verifyPhoneOtp(phone: '0912345678', otp: '123456');
        expect(result['success'], isFalse);
        expect(result['message'], 'Mã OTP đã hết hạn');
      }, () => mockClient);
    });
  });

  group('R1.1 OTP Authentication Failure Enforcement - Tier 3: Cross-Feature Combinations', () {
    testWidgets('Toggling login method between Phone and Email clears OTP state', (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi OTP.'})),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        // 1. In Phone mode, send OTP
        await tester.enterText(find.byType(TextField).first, '0912345678');
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        expect(find.text('Mã xác nhận OTP'), findsOneWidget);

        // 2. Toggle to Email mode
        await tester.tap(find.text('Email'));
        await tester.pumpAndSettle();

        // OTP input should disappear and reset
        expect(find.text('Mã xác nhận OTP'), findsNothing);
        expect(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'), findsOneWidget);
      }, () => mockClient);
    });
  });

  group('R1.1 OTP Authentication Failure Enforcement - Tier 4: Real-World Application Scenarios', () {
    testWidgets('Farmer authentication recovery: wrong OTP -> error -> correct OTP -> success', (tester) async {
      var attemptCount = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi mã xác nhận'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/auth/otp/verify') {
          attemptCount++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final otp = body['otp']?.toString();
          if (otp != '888888') {
            return http.Response.bytes(
              utf8.encode(jsonEncode({'message': 'Mã OTP sai, vui lòng thử lại'})),
              400,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'accessToken': 'farmer-valid-token-2026',
              'tokenType': 'Bearer',
              'nongHoId': 'nong-ho-daklak-101',
            })),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(buildAuthApp());
        await tester.pumpAndSettle();

        // Farmer inputs phone number
        await tester.enterText(find.byType(TextField).first, '0901234567');
        await tester.tap(find.widgetWithText(ElevatedButton, 'GỬI MÃ OTP'));
        await tester.pumpAndSettle();

        // Attempt 1: Farmer mistypes OTP as '111111'
        await tester.enterText(find.widgetWithText(TextField, 'Mã xác nhận OTP'), '111111');
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // Strictly blocked
        expect(find.byType(AppShell), findsNothing);
        expect(find.text('Mã OTP sai, vui lòng thử lại'), findsOneWidget);

        // Let snackbar dismiss
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        // Attempt 2: Farmer re-enters correct OTP '888888'
        await tester.enterText(find.widgetWithText(TextField, 'Mã xác nhận OTP'), '888888');
        await tester.tap(find.widgetWithText(ElevatedButton, 'XÁC NHẬN ĐĂNG NHẬP'));
        await tester.pumpAndSettle();

        // Navigation succeeds to AppShell
        expect(find.byType(AppShell), findsOneWidget);
        expect(attemptCount, 2);
      }, () => mockClient);
    });

    testWidgets('Email field disables autocorrect/emailAddress keyboard and preserves Vietnamese accented input', (tester) async {
      await tester.pumpWidget(buildAuthApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Email'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.keyboardType, TextInputType.text);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.smartDashesType, SmartDashesType.disabled);
      expect(field.smartQuotesType, SmartQuotesType.disabled);
      expect(field.textCapitalization, TextCapitalization.none);

      await tester.enterText(find.byType(TextField).first, 'nguyễn.văn@caphe.vn');
      await tester.pumpAndSettle();
      expect(find.text('nguyễn.văn@caphe.vn'), findsOneWidget);
    });
  });
}
