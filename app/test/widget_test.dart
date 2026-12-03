import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/main.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:caphe_app/ui/screens/app_shell.dart';
import 'package:caphe_app/ui/widgets/ui_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // Bỏ qua màn đăng nhập OTP: dựng thẳng shell với dữ liệu đã lưu trong máy.
  await tester.pumpWidget(
    AppScope(
      store: AppStore.seeded(),
      child: MaterialApp(
        theme: buildAppTheme(),
        debugShowCheckedModeBanner: false,
        home: const AppShell(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home stage card and the garden expense ledger work together',
      (tester) async {
    await openApp(tester);

    expect(find.text('Hà Hoa'), findsOneWidget);
    expect(find.text('Tóm tắt Vụ 2025–2026'), findsOneWidget);
    expect(find.text('284.114.000 đ'), findsOneWidget);
    expect(find.text('205.910.000 đ'), findsOneWidget);
    expect(find.text('+78.204.000 đ'), findsOneWidget);
    // Giai đoạn canh tác đã chuyển từ tab Vườn về Trang chủ.
    await tester.scrollUntilVisible(
      find.text('Giai đoạn hiện tại · 8/9'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Giai đoạn hiện tại · 8/9'), findsOneWidget);

    await tapVisible(tester, find.text('Vườn'));
    expect(find.text('Chi phí vườn'), findsOneWidget);
    expect(find.text('Tổng chi mùa 2025–2026'), findsOneWidget);
    expect(find.text('205.910.000 đ'), findsOneWidget);

    await tapVisible(tester, find.text('Xem sổ chi'));
    expect(find.text('Sổ chi phí'), findsOneWidget);
    expect(find.text('205.910.000 đ'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Thêm khoản chi'));
    expect(find.text('Thêm khoản chi'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '100');
    await tester.enterText(find.byType(TextField).at(1), '50000');
    await tester.pumpAndSettle();
    expect(find.text('5.000.000 đ'), findsOneWidget);

    await tapVisible(tester, find.text('Lưu khoản chi'));
    expect(find.text('210.910.000 đ'), findsOneWidget);
    expect(find.text('100 kg · 50.000 đ/kg'), findsOneWidget);
    // Let the confirmation snackbar go away before touching bottom actions.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Phân bón').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tất cả'));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.textContaining('100 kg · 50.000 đ/kg'));
    expect(find.text('Sửa khoản chi'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Xóa khoản chi này'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Xóa khoản chi này'), findsOneWidget);

    await tapVisible(tester, find.text('Xóa khoản chi này'));
    expect(find.text('Xóa khoản phân bón này?'), findsOneWidget);
    expect(find.text('Tổng cả vụ sau xóa'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(PrimaryAction, 'Xóa vĩnh viễn khoản chi'),
    );
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.text('205.910.000 đ'), findsOneWidget);
    expect(find.text('100 kg · 50.000 đ/kg'), findsNothing);
  });

  testWidgets('records a harvest and completes the confirmation step',
      (tester) async {
    await openApp(tester);

    await tapVisible(tester, find.byIcon(Icons.agriculture_outlined));
    expect(find.text('Thu hoạch & phơi sấy'), findsOneWidget);
    expect(find.text('12.480 kg'), findsOneWidget);

    await tapVisible(
      tester,
      find.widgetWithText(PrimaryAction, 'Ghi nhận thu hoạch'),
    );
    await tester.enterText(find.byType(TextField).at(0), '1000');
    await tester.enterText(find.byType(TextField).at(1), '23000');
    await tester.pumpAndSettle();
    expect(find.text('23.000.000 đ'), findsOneWidget);
    expect(find.text('211 kg'), findsOneWidget);

    await tapVisible(
      tester,
      find.widgetWithText(PrimaryAction, 'Hoàn thành thu hoạch'),
    );
    expect(find.text('Đã ghi nhận đợt thu hoạch'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tapVisible(
        tester, find.widgetWithText(PrimaryAction, 'Về trang chủ'));
    expect(find.text('Thu hoạch & phơi sấy'), findsOneWidget);
    expect(find.text('13.480 kg'), findsOneWidget);
  });

  testWidgets('advances the farming stage from the home screen',
      (tester) async {
    await openApp(tester);

    await tester.scrollUntilVisible(
      find.text('Giai đoạn hiện tại · 8/9'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Giai đoạn hiện tại · 8/9'), findsOneWidget);
    await tapVisible(tester, find.text('Chuyển sang Tỉa cành'));
    expect(find.text('Chuyển sang Tỉa cành?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Chuyển giai đoạn'));
    await tester.pumpAndSettle();

    expect(find.text('Giai đoạn hiện tại · 9/9'), findsOneWidget);
    expect(find.text('Đã hoàn tất chu kỳ'), findsOneWidget);
  });

  testWidgets('compares seasons and switches the reviewed season',
      (tester) async {
    await openApp(tester);

    await tapVisible(tester, find.text('So sánh mùa'));

    expect(find.text('Chỉ số'), findsOneWidget);
    expect(find.text('12.480'), findsOneWidget);
    expect(find.text('2.640'), findsOneWidget);
    expect(find.text('4,73 : 1'), findsOneWidget);

    // Pick an older season as the baseline, independent of the current season.
    await tester.tap(find.text('Mùa gốc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vụ 2023–2024'));
    await tester.pumpAndSettle();

    expect(find.text('11.200'), findsOneWidget);
    expect(find.text('2.350'), findsOneWidget);
    expect(find.text('13.000'), findsNothing);

    await tester.tap(find.text('Đổi chiều'));
    await tester.pumpAndSettle();
    expect(find.text('12.480'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Cách tính quy đổi'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Cách tính quy đổi'), findsOneWidget);
  });

  testWidgets('opens the season settlement table for past years',
      (tester) async {
    await openApp(tester);

    await tapVisible(tester, find.text('Bảng quyết toán mùa'));
    expect(find.text('Bảng quyết toán mùa'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Quyết toán các năm'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Quyết toán các năm'), findsOneWidget);

    await tester.tap(find.text('Vụ 2023–2024'));
    await tester.pumpAndSettle();
    expect(find.text('Chi theo giai đoạn'), findsWidgets);
  });

  testWidgets('closes the running season and opens the next one',
      (tester) async {
    await openApp(tester);

    await tapVisible(tester, find.text('Cài đặt'));
    await tapVisible(tester, find.text('Khép vụ và mở vụ mới'));
    expect(find.text('Khép một vụ, mở vụ mới'), findsOneWidget);
    expect(find.text('205.910.000 đ'), findsOneWidget);

    await tapVisible(
      tester,
      find.widgetWithText(PrimaryAction, 'Đóng vụ và mở vụ mới'),
    );
    expect(find.text('Khép vụ và mở vụ mới?'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, 'Đóng vụ và mở vụ mới').last,
    );
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Trang chủ'));
    expect(find.text('Tóm tắt Vụ 2026–2027'), findsOneWidget);
    // The old season stays available for lookups.
    await tapVisible(tester, find.text('Vụ 2026–2027'));
    expect(find.text('Vụ 2025–2026'), findsWidgets);
  });

  testWidgets('expense form adapts units by category and supports lump-sum entry',
      (tester) async {
    await openApp(tester);

    await tapVisible(tester, find.text('Vườn'));
    await tapVisible(tester, find.text('Xem sổ chi'));
    await tapVisible(tester, find.byTooltip('Thêm khoản chi'));
    expect(find.text('Đơn giá (đồng / kg)'), findsOneWidget);

    // Switch category: Phân bón -> Phun thuốc
    await tapVisible(tester, find.text('Phân bón'));
    await tapVisible(tester, find.text('Phun thuốc'));
    expect(find.text('Đơn giá (đồng / chai)'), findsOneWidget);
    expect(find.text('Số lượng thuốc'), findsOneWidget);

    // Switch category: Phun thuốc -> Đóng gói
    await tapVisible(tester, find.text('Phun thuốc'));
    await tapVisible(tester, find.text('Đóng gói'));
    expect(find.text('Đơn giá (đồng / bao)'), findsOneWidget);
    expect(find.text('Số bao / vật tư'), findsOneWidget);

    // Switch category: Đóng gói -> Tưới nước
    await tapVisible(tester, find.text('Đóng gói'));
    await tapVisible(tester, find.text('Tưới nước').last);
    expect(find.text('Đơn giá (đồng / kWh)'), findsOneWidget);

    // Switch category: Tưới nước -> Nhân công
    await tapVisible(tester, find.text('Tưới nước').first);
    await tapVisible(tester, find.text('Nhân công'));
    expect(find.text('Đơn giá (đồng / công)'), findsOneWidget);

    // Switch category: Nhân công -> Sửa chữa, then use lump-sum entry
    await tapVisible(tester, find.text('Nhân công'));
    await tapVisible(tester, find.text('Sửa chữa'));
    expect(find.text('Đơn giá (đồng / lần)'), findsOneWidget);

    await tapVisible(tester, find.text('Nhập thẳng tổng tiền'));
    expect(find.text('Tổng số tiền chi (đồng)'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '1500000');
    await tester.enterText(find.byType(TextField).at(1), 'Sửa máy bơm');
    await tester.pumpAndSettle();
    expect(find.text('1.500.000 đ'), findsOneWidget);

    await tapVisible(tester, find.text('Lưu khoản chi'));
    expect(find.text('Sổ chi phí'), findsOneWidget);
    expect(find.text('Chi trọn gói · Sửa máy bơm'), findsOneWidget);
  });

  testWidgets('farmer can jump to any growth stage, filter ledger by stage, and edit/delete harvests',
      (tester) async {
    await openApp(tester);

    // 1. Jump directly to another stage via "Đổi giai đoạn"
    await tapVisible(tester, find.text('Đổi giai đoạn'));
    expect(find.text('Chọn giai đoạn hiện tại của vườn'), findsOneWidget);
    await tapVisible(tester, find.text('Ra bông'));
    expect(find.text('Giai đoạn hiện tại · 2/9'), findsOneWidget);

    // 2. Tap a stage row in GardenScreen -> ExpenseLedgerScreen opens filtered by that stage
    await tapVisible(tester, find.text('Vườn'));
    await tapVisible(tester, find.text('Bón phân lần 1'));
    expect(find.text('Sổ chi phí'), findsOneWidget);
    expect(find.text('Giai đoạn: Bón phân lần 1'), findsOneWidget);

    // Clear the stage filter chip
    await tapVisible(tester, find.text('Giai đoạn: Bón phân lần 1'));
    expect(find.text('Giai đoạn: Bón phân lần 1'), findsNothing);

    // 3. Tap a harvest batch in HarvestHubScreen to edit/delete
    await tapVisible(tester, find.byTooltip('Quay lại'));
    await tapVisible(tester, find.byIcon(Icons.agriculture_outlined));
    await tapVisible(tester, find.textContaining('4.200 kg tươi'));
    expect(find.text('Sửa đợt thu hoạch'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '4500');
    await tester.pumpAndSettle();
    await tapVisible(tester, find.widgetWithText(PrimaryAction, 'Lưu thay đổi'));
    expect(find.textContaining('4.500 kg tươi'), findsOneWidget);

    // Re-open the same batch and delete it
    await tapVisible(tester, find.textContaining('4.500 kg tươi'));
    await tapVisible(tester, find.text('Xóa đợt thu hoạch này'));
    expect(find.text('Xóa đợt thu hoạch?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa đợt này'));
    await tester.pumpAndSettle();
    expect(find.textContaining('4.500 kg tươi'), findsNothing);
  });

  testWidgets(
      'mobile bottom bar has 5 tabs, settings shortcut works, and large text mode toggles cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = AppStore.seeded();
    await tester.pumpWidget(
      CapheApp(store: store, initialAuthenticated: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('Vườn'), findsOneWidget);
    expect(find.text('Thu hoạch'), findsWidgets);
    expect(find.text('Bán & chốt'), findsOneWidget);
    expect(find.text('Đại lý'), findsOneWidget);
    expect(find.text('Ghi nhanh'), findsOneWidget);

    await tapVisible(tester, find.text('Cài đặt'));
    expect(find.text('Chế độ chữ to'), findsOneWidget);
    expect(store.largeTextMode, isFalse);

    await tapVisible(tester, find.text('Chế độ chữ to'));
    expect(store.largeTextMode, isTrue);

    await tapVisible(tester, find.text('Trang chủ'));
    await tester.scrollUntilVisible(
      find.text('Tóm tắt Vụ 2025–2026'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Tóm tắt Vụ 2025–2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
