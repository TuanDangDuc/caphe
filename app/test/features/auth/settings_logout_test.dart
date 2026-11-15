import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/auth/auth_screen.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:caphe_app/ui/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'dummy_active_token',
      'token_type': 'Bearer',
      'nong_ho_id': 'farmer-001',
    });
  });

  testWidgets('SettingsScreen displays Account section and Logout button',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(
        store: AppStore.seeded(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify "Tài khoản" section header and "Đăng xuất" tile are rendered
    expect(find.text('Tài khoản'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);
    expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
  });

  testWidgets('Tapping Logout shows dialog; cancelling preserves session',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(
        store: AppStore.seeded(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Logout button
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();

    // Dialog appears with confirmation prompt
    expect(find.text('Bà con có chắc muốn đăng xuất khỏi ứng dụng?'), findsOneWidget);
    expect(find.text('Hủy'), findsOneWidget);

    // Tap Cancel ("Hủy")
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    // Dialog dismissed, still in SettingsScreen
    expect(find.text('Bà con có chắc muốn đăng xuất khỏi ứng dụng?'), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);

    // Storage is not cleared
    const storage = FlutterSecureStorage();
    expect(await storage.read(key: 'access_token'), equals('dummy_active_token'));
  });

  testWidgets('Confirming Logout clears auth storage and navigates to AuthScreen',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      AppScope(
        store: AppStore.seeded(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Logout
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();

    // Find the confirm "Đăng xuất" FilledButton in the dialog
    final confirmBtn = find.widgetWithText(FilledButton, 'Đăng xuất');
    expect(confirmBtn, findsOneWidget);

    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    // Auth storage should now be cleared
    const storage = FlutterSecureStorage();
    expect(await storage.read(key: 'access_token'), isNull);
    expect(await storage.read(key: 'nong_ho_id'), isNull);

    // User is navigated to AuthScreen
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('SỔ CÀ PHÊ'), findsOneWidget);
  });
}
