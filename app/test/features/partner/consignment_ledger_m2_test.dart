import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/partner/data/partner_api_service.dart';
import 'package:caphe_app/features/partner/models/advance_loan.dart';
import 'package:caphe_app/features/partner/models/dealer.dart';
import 'package:caphe_app/features/partner/presentation/consignment_ledger_screen.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePartnerApiService extends PartnerApiService {
  FakePartnerApiService({
    required this.consignments,
    required this.dealers,
    required this.seasons,
    required this.loans,
  });

  List<Map<String, dynamic>> consignments;
  List<Dealer> dealers;
  List<Map<String, dynamic>> seasons;
  List<AdvanceLoan> loans;

  Map<String, dynamic>? lastUpdateRequest;
  String? lastUpdateId;

  @override
  Future<List<Dealer>> getDealers() async => dealers;

  @override
  Future<List<Map<String, dynamic>>> getSeasons() async => seasons;

  @override
  Future<List<Map<String, dynamic>>> getConsignments() async => consignments;

  @override
  Future<List<AdvanceLoan>> getLoans({
    List<Dealer>? dealers,
    String? daiLyId,
  }) async => loans;

  @override
  Future<Map<String, dynamic>> updateConsignment(
    String id,
    Map<String, dynamic> request,
  ) async {
    lastUpdateId = id;
    lastUpdateRequest = request;
    final idx = consignments.indexWhere((c) => c['id'] == id);
    if (idx >= 0) {
      consignments[idx] = {
        ...consignments[idx],
        ...request,
      };
    }
    return {'id': id, ...request};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final dummyDealer = const Dealer(
    id: 'dealer-uuid-1',
    tenDaiLy: 'Đại lý Thắng Lợi',
    soDienThoai: '0988123456',
  );

  final dummySeason = {
    'id': 'season-uuid-1',
    'namCanhTac': 2024,
    'ten': 'Vụ 2024-2025',
  };

  testWidgets(
      'R3.3: Consignment card renders amber warning banner when consignment price is below dynamic break-even',
      (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Consignment has price 35,000 đ/kg, while fallback base break-even is 40,000 đ/kg.
    // In addition, loan of 50M at 1.5%/month will add interest per kg.
    final fakeApi = FakePartnerApiService(
      dealers: [dummyDealer],
      seasons: [dummySeason],
      loans: [
        AdvanceLoan(
          id: 'loan-1',
          daiLyId: 'dealer-uuid-1',
          tenDaiLy: 'Đại lý Thắng Lợi',
          loaiUng: 'Tiền mặt',
          soTienGoc: 50000000,
          laiSuatThoaThuan: 1.5,
          ngayUng: DateTime.now().subtract(const Duration(days: 60)),
          duNoConLai: 50000000,
        ),
      ],
      consignments: [
        {
          'id': 'PC-001',
          'daiLyId': 'dealer-uuid-1',
          'muaVuId': 'season-uuid-1',
          'khoiLuongThucNhanKg': 2000.0,
          'donGiaGiaoDich': 35000.0,
          'thanhTien': 70000000.0,
          'loaiXuLy': 'Cà xô',
        },
      ],
    );

    await tester.pumpWidget(
      AppScope(
        store: AppStore.empty(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: ConsignmentLedgerScreen(
              isWide: false,
              api: fakeApi,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify card is rendered
    expect(find.text('PC-001'), findsOneWidget);
    expect(find.text('Đại lý Thắng Lợi'), findsOneWidget);

    // Verify amber warning banner is present with warning icon
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(
      find.textContaining('thấp hơn giá hòa vốn'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Lãi vay làm tăng giá hòa vốn: +'),
      findsOneWidget,
    );
  });

  testWidgets(
      'R3.4: Tapping "Sửa phiếu" opens dialog and updates ticket via PUT /api/phieu-can-tru-dotap/{id}',
      (tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeApi = FakePartnerApiService(
      dealers: [dummyDealer],
      seasons: [dummySeason],
      loans: [],
      consignments: [
        {
          'id': 'PC-100',
          'daiLyId': 'dealer-uuid-1',
          'muaVuId': 'season-uuid-1',
          'khoiLuongThucNhanKg': 1500.0,
          'donGiaGiaoDich': 95000.0,
          'thanhTien': 142500000.0,
          'loaiXuLy': 'Cà tươi',
        },
      ],
    );

    await tester.pumpWidget(
      AppScope(
        store: AppStore.empty(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: ConsignmentLedgerScreen(
              isWide: false,
              api: fakeApi,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Find and tap "Sửa phiếu"
    final editBtn = find.widgetWithText(OutlinedButton, 'Sửa phiếu');
    expect(editBtn, findsOneWidget);
    await tester.tap(editBtn);
    await tester.pumpAndSettle();

    // Verify edit dialog is open
    expect(find.text('Sửa phiếu cân'), findsOneWidget);
    expect(find.text('Mã phiếu: PC-100'), findsOneWidget);

    // Find text fields inside the dialog
    final textFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    expect(textFields, findsNWidgets(3));

    // Update weight to 2200, price to 110000, processing type to 'Cà đặc sản'
    await tester.enterText(textFields.at(0), '2200');
    await tester.enterText(textFields.at(1), '110000');
    await tester.enterText(textFields.at(2), 'Cà đặc sản');
    await tester.pumpAndSettle();

    // Tap "Lưu thay đổi"
    final saveBtn = find.widgetWithText(FilledButton, 'Lưu thay đổi');
    expect(saveBtn, findsOneWidget);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Dialog should be dismissed
    expect(find.text('Sửa phiếu cân'), findsNothing);

    // Verify API updateConsignment was invoked with correct payload
    expect(fakeApi.lastUpdateId, equals('PC-100'));
    expect(fakeApi.lastUpdateRequest, isNotNull);
    expect(fakeApi.lastUpdateRequest!['khoiLuongThucNhanKg'], equals(2200.0));
    expect(fakeApi.lastUpdateRequest!['donGiaGiaoDich'], equals(110000.0));
    expect(fakeApi.lastUpdateRequest!['thanhTien'], equals(242000000.0));
    expect(fakeApi.lastUpdateRequest!['loaiXuLy'], equals('Cà đặc sản'));
    expect(fakeApi.lastUpdateRequest!['daiLyId'], equals('dealer-uuid-1'));
    expect(fakeApi.lastUpdateRequest!['muaVuId'], equals('season-uuid-1'));

    // Verify updated values are reflected on screen (in summary card and ticket card)
    expect(find.text('2.200 kg'), findsNWidgets(2));
    expect(find.text('110.000 đ/kg'), findsOneWidget);
    expect(find.text('Cà đặc sản'), findsOneWidget);
  });

  testWidgets(
      'Mô phỏng chốt giá (Chốt giá thử) tính trừ ẩm Kett II, tạp chất, trừ nợ và đóng không lỗi',
      (tester) async {
    tester.view.physicalSize = const Size(500, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeApi = FakePartnerApiService(
      dealers: [dummyDealer],
      seasons: [dummySeason],
      loans: [
        AdvanceLoan(
          id: 'loan-sim-1',
          daiLyId: 'dealer-uuid-1',
          tenDaiLy: 'Đại lý Thắng Lợi',
          loaiUng: 'Tiền mặt',
          soTienGoc: 10000000,
          laiSuatThoaThuan: 0.0,
          ngayUng: DateTime.now().subtract(const Duration(days: 30)),
          duNoConLai: 10000000,
        ),
      ],
      consignments: [
        {
          'id': 'PC-SIM-1',
          'daiLyId': 'dealer-uuid-1',
          'muaVuId': 'season-uuid-1',
          'khoiLuongThucNhanKg': 1000.0,
          'donGiaGiaoDich': 100000.0,
          'thanhTien': 100000000.0,
          'loaiXuLy': 'KY_GUI',
        },
      ],
    );

    await tester.pumpWidget(
      AppScope(
        store: AppStore.empty(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: ConsignmentLedgerScreen(
              isWide: false,
              api: fakeApi,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chốt giá thử'));
    await tester.pumpAndSettle();

    expect(find.text('Mô phỏng chốt giá'), findsOneWidget);

    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    // Order inside dialog: 0=weight, 1=moisture, 2=impurity, 3=price
    expect(dialogFields, findsNWidgets(4));
    await tester.enterText(dialogFields.at(1), '18');
    await tester.enterText(dialogFields.at(2), '2');
    await tester.enterText(dialogFields.at(3), '100000');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tính thử'));
    await tester.pumpAndSettle();

    // 1000kg @ 18% moisture -> Kett II 3.67% = 36.7 kg; 2% impurity -> 1.0% = 10.0 kg
    // Net weight = 1000 - 46.7 = 953.3 kg -> 95.330.000 đ - 10.000.000 đ = 85.330.000 đ
    expect(find.textContaining('Trừ ẩm Kett II (3.67%)'), findsOneWidget);
    expect(find.text('−36.7 kg'), findsOneWidget);
    expect(find.textContaining('Trừ tạp chất (1.0%)'), findsOneWidget);
    expect(find.text('−10.0 kg'), findsOneWidget);
    expect(find.text('953.3 kg'), findsOneWidget);
    expect(find.text('95.330.000 đ'), findsOneWidget);
    expect(find.text('85.330.000 đ'), findsOneWidget);

    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.text('Mô phỏng chốt giá'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
