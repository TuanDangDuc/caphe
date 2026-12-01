import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/auth/auth_screen.dart';
import 'package:caphe_app/features/transaction/data/transaction_repository.dart';
import 'package:caphe_app/services/local_storage_store.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:caphe_app/ui/screens/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'OTP verification failure strictly blocks navigation and displays error',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(
        store: AppStore.empty(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: AuthScreen(
            transactionRepository:
                TransactionRepository(store: MemoryLocalStore()),
            onSendPhoneOtp: (phone) async => {
              'success': true,
              'message': 'Đã gửi OTP',
            },
            onVerifyPhoneOtp: (phone, otp) async => {
              'success': false,
              'message': 'Mã OTP không đúng hoặc đã hết hạn.',
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify on AuthScreen
    expect(find.text('SỔ CÀ PHÊ'), findsOneWidget);
    expect(find.text('GỬI MÃ OTP'), findsOneWidget);

    // Enter phone
    await tester.enterText(find.byType(TextField).first, '0912345678');
    await tester.pumpAndSettle();

    // Tap Send OTP
    await tester.tap(find.text('GỬI MÃ OTP'));
    await tester.pumpAndSettle();

    // Now OTP input should be visible
    expect(find.text('XÁC NHẬN ĐĂNG NHẬP'), findsOneWidget);

    // Enter invalid OTP into the OTP TextField (the second one)
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pumpAndSettle();

    // Tap verify OTP
    await tester.tap(find.text('XÁC NHẬN ĐĂNG NHẬP'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));

    // Verify error message is displayed
    expect(find.text('Mã OTP không đúng hoặc đã hết hạn.'), findsOneWidget);

    // Verify AppShell is NOT navigated to, still on AuthScreen
    expect(find.byType(AppShell), findsNothing);
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('SỔ CÀ PHÊ'), findsOneWidget);
  });

  testWidgets('OTP verification success allows navigation to AppShell',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(
        store: AppStore.seeded(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: AuthScreen(
            transactionRepository:
                TransactionRepository(store: MemoryLocalStore()),
            onSendPhoneOtp: (phone) async => {
              'success': true,
              'message': 'Đã gửi OTP',
            },
            onVerifyPhoneOtp: (phone, otp) async => {
              'success': true,
              'message': 'Xác thực thành công',
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Enter phone
    await tester.enterText(find.byType(TextField).first, '0912345678');
    await tester.pumpAndSettle();

    // Tap Send OTP
    await tester.tap(find.text('GỬI MÃ OTP'));
    await tester.pumpAndSettle();

    // Enter OTP into the OTP TextField
    await tester.enterText(find.byType(TextField).last, '999999');
    await tester.pumpAndSettle();

    // Tap verify OTP
    await tester.tap(find.text('XÁC NHẬN ĐĂNG NHẬP'));
    await tester.pumpAndSettle();

    // Verify navigation to AppShell occurred
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(AuthScreen), findsNothing);
  });

  testWidgets('Password login method authenticates and navigates to AppShell',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? receivedId;
    String? receivedPass;

    await tester.pumpWidget(
      AppScope(
        store: AppStore.seeded(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: AuthScreen(
            transactionRepository:
                TransactionRepository(store: MemoryLocalStore()),
            onLoginPassword: (identifier, password) async {
              receivedId = identifier;
              receivedPass = password;
              return {
                'success': true,
                'message': 'Đăng nhập thành công!',
                'switchedAccount': false,
              };
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mật khẩu'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('password_identifier')),
      '0912345678',
    );
    await tester.enterText(
      find.byKey(const ValueKey('password_secret')),
      'secret123',
    );
    await tester.tap(find.text('ĐĂNG NHẬP'));
    await tester.pumpAndSettle();

    expect(receivedId, '0912345678');
    expect(receivedPass, 'secret123');
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(AuthScreen), findsNothing);
  });

  testWidgets('Register dialog submits account and navigates to AppShell',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? registeredName;
    String? registeredId;

    await tester.pumpWidget(
      AppScope(
        store: AppStore.empty(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: AuthScreen(
            transactionRepository:
                TransactionRepository(store: MemoryLocalStore()),
            onRegister: (hoTen, identifier, password, khuVuc) async {
              registeredName = hoTen;
              registeredId = identifier;
              return {
                'success': true,
                'message': 'Đăng ký thành công!',
                'switchedAccount': true,
              };
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Đăng ký ngay'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo tài khoản nông hộ'), findsOneWidget);

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'Nguyễn Văn A');
    await tester.enterText(dialogFields.at(1), '0988776655');
    await tester.enterText(dialogFields.at(2), 'Đắk Lắk');
    await tester.enterText(dialogFields.at(3), 'matkhau123');
    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();

    expect(registeredName, 'Nguyễn Văn A');
    expect(registeredId, '0988776655');
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('OTP field and code stay intact after switching tabs and back',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? verifiedOtp;

    await tester.pumpWidget(
      AppScope(
        store: AppStore.seeded(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: AuthScreen(
            transactionRepository:
                TransactionRepository(store: MemoryLocalStore()),
            onSendPhoneOtp: (phone) async => {
              'success': true,
              'message': 'Đã gửi OTP',
            },
            onVerifyPhoneOtp: (phone, otp) async {
              verifiedOtp = otp;
              return {
                'success': true,
                'message': 'Xác thực thành công',
              };
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '0912345678');
    await tester.tap(find.text('GỬI MÃ OTP'));
    await tester.pumpAndSettle();
    expect(find.text('XÁC NHẬN ĐĂNG NHẬP'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('otp_phone')),
      '123456',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mật khẩu'));
    await tester.pumpAndSettle();
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);

    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();
    expect(find.text('GỬI MÃ OTP'), findsOneWidget);

    await tester.tap(find.text('Điện thoại'));
    await tester.pumpAndSettle();
    expect(find.text('XÁC NHẬN ĐĂNG NHẬP'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('otp_phone'))).controller?.text,
      '123456',
    );

    await tester.tap(find.text('XÁC NHẬN ĐĂNG NHẬP'));
    await tester.pumpAndSettle();

    expect(verifiedOtp, '123456');
    expect(find.byType(AppShell), findsOneWidget);
  });
}
