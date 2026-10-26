import 'package:caphe_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mobile records expose edit and delete actions', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CapheApp());
    await tester.tap(find.text('Thêm').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Chi phí'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tùy chọn bản ghi').first);
    await tester.pumpAndSettle();
    expect(find.text('Sửa bản ghi'), findsOneWidget);
    await tester.tap(find.text('Xóa bản ghi'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa bản ghi?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tùy chọn bản ghi').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sửa bản ghi'));
    await tester.pumpAndSettle();
    expect(find.text('Sửa chi phí'), findsOneWidget);
  });

  testWidgets('edits, summarizes by year, and deletes records', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CapheApp());
    await tester.tap(find.text('Chi phí').first);
    await tester.pumpAndSettle();

    expect(find.text('Phân bón đợt 2'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sửa').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'Phân bón đã sửa');
    await tester.enterText(find.byType(TextField).at(3), '9000000 đ');
    await tester.enterText(find.byType(TextField).at(5), '2024');
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Phân bón đã sửa'), findsOneWidget);
    expect(find.text('9000000 đ'), findsOneWidget);

    await tester.tap(find.text('Tổng quan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(DropdownMenuItem<int>, 'Vụ mùa 2024–2025'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DropdownMenuItem<int>, 'Chi phí'));
    await tester.pumpAndSettle();
    expect(find.text('TỔNG KẾT NĂM 2024'), findsOneWidget);
    expect(find.text('9.0 tr đ', findRichText: true), findsOneWidget);
    expect(find.textContaining('vụ mùa 2024–2025 · Tổng 9.0 tr đ'),
        findsOneWidget);

    await tester.tap(find.text('Chi phí').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Xóa').first);
    await tester.pumpAndSettle();
    expect(find.text('Xóa bản ghi?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa bản ghi'));
    await tester.pumpAndSettle();
    expect(find.text('Phân bón đã sửa'), findsNothing);
  });

  testWidgets('adds an unrestricted crop year and switches monthly metric',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CapheApp());
    await tester.tap(find.byTooltip('Thêm năm vụ mùa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2042');
    await tester.tap(find.text('Chọn năm'));
    await tester.pumpAndSettle();

    expect(find.text('TỔNG KẾT NĂM 2042'), findsOneWidget);
    expect(find.textContaining('vụ mùa 2042–2043'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(DropdownMenuItem<int>, 'Chi phí'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Chi phí · vụ mùa 2042–2043'), findsOneWidget);
  });

  testWidgets('ledger opens a selected consignment in the pricing tool',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CapheApp());
    await tester.tap(find.text('Sổ ký gửi ảo').first);
    await tester.pumpAndSettle();
    expect(find.text('Chưa có phiếu ký gửi'), findsOneWidget);

    await tester.tap(find.text('Mở công cụ quy chuẩn'));
    await tester.pumpAndSettle();
    expect(find.text('Công cụ tính quy chuẩn'), findsOneWidget);
    Finder field(String label) => find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == label,
        );

    await tester.enterText(field('Tổng khối lượng cân (kg)'), '100');
    await tester.enterText(field('Độ ẩm đo được (%)'), '16');
    await tester.enterText(field('Đại lý nhận ký gửi'), 'Đại lý trên sổ');
    await tester.enterText(field('Năm bắt đầu vụ mùa'), '2030');
    expect(find.text('98.87 kg'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(
              OutlinedButton,
              'Ghi vào tồn kho ký gửi ảo',
            ),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Ghi vào tồn kho ký gửi ảo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đại lý trên sổ'), findsWidgets);

    await tester.tap(find.text('Sổ ký gửi ảo').first);
    await tester.pumpAndSettle();
    expect(find.text('TỔNG TỒN KÝ GỬI'), findsOneWidget);
    expect(find.text('98.87 kg'), findsWidgets);
    expect(find.text('Đại lý trên sổ'), findsOneWidget);
    await tester.tap(find.text('Tính giá / chốt phiếu này'));
    await tester.pumpAndSettle();
    expect(find.text('Công cụ tính quy chuẩn'), findsOneWidget);
    expect(
      find.text('Đại lý trên sổ · 98.87 kg'),
      findsWidgets,
    );
  });

  testWidgets('calculates, virtually consigns, simulates, and closes for real',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CapheApp());
    await tester.tap(find.text('Công cụ cân & chốt'));
    await tester.pumpAndSettle();

    Finder field(String label) => find.byWidgetPredicate(
          (widget) =>
              widget is TextField && widget.decoration?.labelText == label,
        );

    await tester.enterText(field('Tổng khối lượng cân (kg)'), '100');
    await tester.enterText(field('Độ ẩm đo được (%)'), '16.0');
    await tester.tap(find.text('Trừ bì trước khi tra Barem'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Tổng bì cần trừ (kg)'), '2');
    await tester.enterText(field('Đại lý nhận ký gửi'), 'Đại lý Minh Phát');
    await tester.enterText(field('Năm bắt đầu vụ mùa'), '2030');
    expect(find.text('96.89 kg'), findsWidgets);

    await tester.tap(find.text('Tra bảng Barem Kett II'));
    await tester.pumpAndSettle();
    expect(find.text('1.13'), findsOneWidget);
    await tester.tap(find.text('Ẩn bảng Barem Kett II'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ghi vào tồn kho ký gửi ảo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đại lý Minh Phát'), findsWidgets);

    await tester.enterText(field('Giá đại lý thỏa thuận (đ/kg)'), '50000');
    expect(find.text('12.0 tr đ'), findsWidgets);
    await tester.enterText(field('Khoản ứng khấu trừ (đ)'), '100000');
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Chốt giá ảo'),
          )
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.text('Chốt giá ảo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chốt giá ảo'));
    await tester.pumpAndSettle();
    expect(find.text('Kết quả chốt giá ảo'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.text('96.89 kg'), findsWidgets);

    await tester.ensureVisible(find.text('Chốt giá thật'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chốt giá thật'));
    await tester.pumpAndSettle();
    expect(find.text('Xác nhận chốt giá thật?'), findsOneWidget);
    await tester.tap(find.text('Xác nhận chốt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chốt giá').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Chốt thật ·'), findsOneWidget);
    await tester.tap(find.text('Khoản ứng').first);
    await tester.pumpAndSettle();
    expect(find.text('11.9 tr đ'), findsOneWidget);
  });
}
