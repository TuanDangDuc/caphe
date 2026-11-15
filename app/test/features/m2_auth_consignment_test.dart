import 'dart:convert';

import 'package:caphe_app/data/app_scope.dart';
import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/auth/auth_screen.dart';
import 'package:caphe_app/features/auth/auth_service.dart';
import 'package:caphe_app/features/partner/data/partner_api_service.dart';
import 'package:caphe_app/features/partner/models/advance_loan.dart';
import 'package:caphe_app/features/partner/models/dealer.dart';
import 'package:caphe_app/features/partner/presentation/consignment_ledger_screen.dart';
import 'package:caphe_app/features/transaction/data/transaction_api.dart';
import 'package:caphe_app/features/transaction/data/transaction_repository.dart';
import 'package:caphe_app/features/transaction/models/price_settlement.dart';
import 'package:caphe_app/features/transaction/models/season_settlement_snapshot.dart';
import 'package:caphe_app/features/transaction/models/weighing_ticket.dart';
import 'package:caphe_app/features/transaction/presentation/weighing_form.dart';
import 'package:caphe_app/services/local_storage_store.dart';
import 'package:caphe_app/services/pricing_simulation_service.dart';
import 'package:caphe_app/theme/app_theme.dart';
import 'package:caphe_app/ui/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// Helper to construct a mock JWT with given exp timestamp
String _buildTestJwt({required int expSeconds, Map<String, dynamic>? extra}) {
  final header = base64Url
      .encode(utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})))
      .replaceAll('=', '');
  final payload = <String, dynamic>{
    'sub': '0988776655',
    'exp': expSeconds,
    ...?extra,
  };
  final body = base64Url
      .encode(utf8.encode(jsonEncode(payload)))
      .replaceAll('=', '');
  return '$header.$body.mockSignatureToken';
}

class _MockRemoteApi implements TransactionRemoteApi {
  WeighingTicket? lastUpdatedTicket;
  final List<DealerRef> dealers = [
    const DealerRef(
      id: 'dealer-1111-2222',
      tenDaiLy: 'Đại lý Minh Phát',
    ),
  ];
  final List<String> seasons = ['season-2024-2025'];

  @override
  Future<List<DealerRef>> fetchDealers() async => dealers;

  @override
  Future<List<String>> fetchSeasonIds() async => seasons;

  @override
  Future<WeighingTicket> updateTicket(WeighingTicket ticket) async {
    lastUpdatedTicket = ticket;
    return ticket;
  }

  @override
  Future<WeighingTicket> createTicket(WeighingTicket ticket) async => ticket;

  @override
  Future<List<WeighingTicket>> fetchTickets(Map<String, String> dealerNames) async => [];

  @override
  Future<List<PriceSettlement>> fetchSettlements(Map<String, String> dealerNames) async => [];

  @override
  Future<List<SeasonSettlementSnapshot>> fetchSeasonSettlements() async => [];

  @override
  Future<PriceSettlement> createSettlement(PriceSettlement settlement) async => settlement;

  @override
  Future<SeasonSettlementSnapshot> createSeasonSettlement(SeasonSettlementSnapshot snapshot) async => snapshot;

  @override
  Future<void> deleteTicket(String id) async {}

  @override
  Future<void> deleteSettlement(String id) async {}

  @override
  Future<void> deleteSeasonSettlement(String id) async {}
}

class _FakePartnerApi extends PartnerApiService {
  _FakePartnerApi({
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
  Future<List<AdvanceLoan>> getLoans({List<Dealer>? dealers, String? daiLyId}) async => loans;

  @override
  Future<Map<String, dynamic>> updateConsignment(String id, Map<String, dynamic> request) async {
    lastUpdateId = id;
    lastUpdateRequest = request;
    final idx = consignments.indexWhere((c) => c['id'] == id);
    if (idx >= 0) {
      consignments[idx] = {...consignments[idx], ...request};
    }
    return {'id': id, ...request};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  // =========================================================================
  // Feature 4: Logout Button & Auth Storage Clearing (SettingsScreen & AuthService)
  // =========================================================================
  group('Feature 4: SettingsScreen Logout Button and Session Clearing', () {
    testWidgets('SettingsScreen renders Account section and Logout tile', (tester) async {
      tester.view.physicalSize = const Size(400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      FlutterSecureStorage.setMockInitialValues({
        'access_token': 'mock-access-token',
        'token_type': 'Bearer',
        'nong_ho_id': 'farmer-001',
      });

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

      expect(find.text('Tài khoản'), findsOneWidget);
      expect(find.text('Đăng xuất'), findsOneWidget);
      expect(find.byIcon(Icons.logout_rounded), findsOneWidget);
    });

    testWidgets('Tapping Logout opens confirmation dialog; cancel retains credentials', (tester) async {
      tester.view.physicalSize = const Size(400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const storage = FlutterSecureStorage();
      await storage.write(key: 'access_token', value: 'token-active-123');
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-001');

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

      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();

      expect(find.text('Bà con có chắc muốn đăng xuất khỏi ứng dụng?'), findsOneWidget);
      expect(find.text('Hủy'), findsOneWidget);

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();

      // Dialog closed, token unchanged
      expect(find.text('Bà con có chắc muốn đăng xuất khỏi ứng dụng?'), findsNothing);
      expect(await storage.read(key: 'access_token'), equals('token-active-123'));
    });

    testWidgets('Confirming Logout clears secure storage and navigates to AuthScreen', (tester) async {
      tester.view.physicalSize = const Size(400, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const storage = FlutterSecureStorage();
      await storage.write(key: 'access_token', value: 'token-to-delete');
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-001');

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

      await tester.tap(find.text('Đăng xuất'));
      await tester.pumpAndSettle();

      final confirmFinder = find.widgetWithText(FilledButton, 'Đăng xuất');
      expect(confirmFinder, findsOneWidget);
      await tester.tap(confirmFinder);
      await tester.pumpAndSettle();

      // Verify credentials wiped
      expect(await storage.read(key: 'access_token'), isNull);
      expect(await storage.read(key: 'token_type'), isNull);
      expect(await storage.read(key: 'nong_ho_id'), isNull);
      expect(find.byType(AuthScreen), findsOneWidget);
    });

    test('AuthService.logout() wipes all stored tokens directly', () async {
      const storage = FlutterSecureStorage();
      await storage.write(key: 'access_token', value: 'test-direct-token');
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-direct');

      await AuthService.logout();

      expect(await storage.read(key: 'access_token'), isNull);
      expect(await storage.read(key: 'token_type'), isNull);
      expect(await storage.read(key: 'nong_ho_id'), isNull);
      expect(await AuthService.isAuthenticated(), isFalse);
    });
  });

  // =========================================================================
  // Feature 5: JWT Token Expiration Checking in AuthService
  // =========================================================================
  group('Feature 5: JWT Token Expiration Enforcement in AuthService', () {
    const storage = FlutterSecureStorage();

    test('isTokenExpired returns false for future exp, true for past exp', () {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final futureToken = _buildTestJwt(expSeconds: nowSec + 3600);
      final pastToken = _buildTestJwt(expSeconds: nowSec - 60);

      expect(AuthService.isTokenExpired(futureToken), isFalse);
      expect(AuthService.isTokenExpired(pastToken), isTrue);
    });

    test('isTokenExpired handles non-JWT strings, missing exp, and malformed tokens gracefully', () {
      expect(AuthService.isTokenExpired('not-a-jwt'), isFalse);
      expect(AuthService.isTokenExpired(''), isFalse);
      expect(AuthService.isTokenExpired('part1.part2'), isFalse);
      expect(AuthService.isTokenExpired('part1.part2.part3.part4'), isFalse);

      final noExpPayload = base64Url.encode(utf8.encode(jsonEncode({'user': 'test'}))).replaceAll('=', '');
      final header = base64Url.encode(utf8.encode('{}')).replaceAll('=', '');
      expect(AuthService.isTokenExpired('$header.$noExpPayload.sig'), isFalse);
    });

    test('getAccessToken returns token if unexpired, and isAuthenticated is true', () async {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final activeToken = _buildTestJwt(expSeconds: nowSec + 1800);

      await storage.write(key: 'access_token', value: activeToken);
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-valid');

      final token = await AuthService.getAccessToken();
      expect(token, equals(activeToken));
      expect(await AuthService.isAuthenticated(), isTrue);

      final headers = await AuthService.getAuthHeaders();
      expect(headers['Authorization'], equals('Bearer $activeToken'));
    });

    test('getAccessToken auto-clears storage and returns null if token is expired', () async {
      final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final expiredToken = _buildTestJwt(expSeconds: nowSec - 120);

      await storage.write(key: 'access_token', value: expiredToken);
      await storage.write(key: 'token_type', value: 'Bearer');
      await storage.write(key: 'nong_ho_id', value: 'farmer-expired');

      final token = await AuthService.getAccessToken();
      expect(token, isNull);
      expect(await AuthService.isAuthenticated(), isFalse);

      // Verify storage was wiped clean
      expect(await storage.read(key: 'access_token'), isNull);
      expect(await storage.read(key: 'token_type'), isNull);
      expect(await storage.read(key: 'nong_ho_id'), isNull);
      expect(await AuthService.getAuthHeaders(), isEmpty);
    });
  });

  // =========================================================================
  // Feature 6: Dynamic Break-Even Warnings on ConsignmentLedgerScreen
  // =========================================================================
  group('Feature 6: Dynamic Break-Even Price Warnings on ConsignmentLedgerScreen', () {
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

    test('PricingSimulationService.calculateDynamicBreakEvenPrice formula verification', () {
      const pricing = PricingSimulationService();
      final now = DateTime.now();

      final loans = [
        AdvanceLoanRecord(
          id: 'loan-1',
          daiLyId: 'dealer-uuid-1',
          loaiUng: 'Tiền mặt',
          soTienGoc: 30000000,
          laiSuatThoaThuan: 1.5,
          ngayUng: now.subtract(const Duration(days: 60)),
          duNoConLai: 30000000,
        ),
      ];

      final report = pricing.calculateDynamicBreakEvenPrice(
        baseBreakEvenPricePerKg: 35000,
        consignedWeightKg: 1000,
        loans: loans,
        monthsAhead: 1,
        asOfDate: now,
      );

      // Break-even must be strictly greater than historical production cost due to interest
      expect(report.currentDynamicBreakEvenPricePerKg, greaterThan(35000));
      expect(report.projectedBreakEvenPricePerKg, greaterThan(report.currentDynamicBreakEvenPricePerKg));
      expect(report.accruedInterestToDate, greaterThan(0));
      expect(report.monthlyInterestBurnAmount, greaterThan(0));
    });

    testWidgets('ConsignmentLedgerScreen displays amber warning banner when price < break-even', (tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeApi = _FakePartnerApi(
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
            'donGiaGiaoDich': 35000.0, // Below break-even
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

      expect(find.text('PC-001'), findsOneWidget);
      expect(find.text('Đại lý Thắng Lợi'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.textContaining('thấp hơn giá hòa vốn'), findsOneWidget);
      expect(find.textContaining('Lãi vay làm tăng giá hòa vốn: +'), findsOneWidget);
    });

    testWidgets('ConsignmentLedgerScreen suppresses warning banner when price >= break-even', (tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeApi = _FakePartnerApi(
        dealers: [dummyDealer],
        seasons: [dummySeason],
        loans: [],
        consignments: [
          {
            'id': 'PC-002',
            'daiLyId': 'dealer-uuid-1',
            'muaVuId': 'season-uuid-1',
            'khoiLuongThucNhanKg': 1500.0,
            'donGiaGiaoDich': 95000.0, // High above break-even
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

      expect(find.text('PC-002'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
      expect(find.textContaining('thấp hơn giá hòa vốn'), findsNothing);
    });
  });

  // =========================================================================
  // Feature 7: Consignment Ticket Edit Workflow and PUT Invocation
  // =========================================================================
  group('Feature 7: Consignment Ticket Editing and PUT Endpoint Invocation', () {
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

    test('TransactionRepository.updateTicket links server IDs and calls remote.updateTicket', () async {
      final mockRemote = _MockRemoteApi();
      final repo = TransactionRepository(
        store: MemoryLocalStore(),
        remote: mockRemote,
      );

      final ticket = WeighingTicket(
        id: '11111111-1111-1111-1111-111111111111',
        ngayCan: DateTime.now(),
        tenDaiLy: 'Đại lý Minh Phát',
        tongSoCanKg: 2000,
        coTruBi: true,
        soLuongBao: 20,
        trongLuongVoBao: 0.5,
        khoiLuongTinhKg: 1990,
        doAmDoDuoc: 16.0,
        doTapDoDuoc: 0.5,
        coDuDiTruChuan: false,
        soKyTruThucTe: 0,
        khoiLuongThucNhanKg: 1950,
        donGiaGiaoDich: 85000,
        thanhTien: 1950 * 85000,
        loaiXuLy: 'KY_GUI',
        daiLyId: '',
        muaVuId: '',
      );

      await repo.updateTicket(ticket);

      expect(mockRemote.lastUpdatedTicket, isNotNull);
      expect(mockRemote.lastUpdatedTicket!.id, equals('11111111-1111-1111-1111-111111111111'));
      expect(mockRemote.lastUpdatedTicket!.daiLyId, equals('dealer-1111-2222'));
      expect(mockRemote.lastUpdatedTicket!.muaVuId, equals('season-2024-2025'));
      expect(mockRemote.lastUpdatedTicket!.tongSoCanKg, equals(2000));
    });

    testWidgets('Tapping Sửa phiếu opens edit dialog and updates ticket via PUT API', (tester) async {
      tester.view.physicalSize = const Size(500, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeApi = _FakePartnerApi(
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

      final editBtn = find.widgetWithText(OutlinedButton, 'Sửa phiếu');
      expect(editBtn, findsOneWidget);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.text('Sửa phiếu cân'), findsOneWidget);
      expect(find.text('Mã phiếu: PC-100'), findsOneWidget);

      final textFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      expect(textFields, findsNWidgets(3));

      await tester.enterText(textFields.at(0), '2200');
      await tester.enterText(textFields.at(1), '110000');
      await tester.enterText(textFields.at(2), 'Cà đặc sản');
      await tester.pumpAndSettle();

      final saveBtn = find.widgetWithText(FilledButton, 'Lưu thay đổi');
      expect(saveBtn, findsOneWidget);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Sửa phiếu cân'), findsNothing);

      // Verify fakeApi was updated
      expect(fakeApi.lastUpdateId, equals('PC-100'));
      expect(fakeApi.lastUpdateRequest, isNotNull);
      expect(fakeApi.lastUpdateRequest!['khoiLuongThucNhanKg'], equals(2200.0));
      expect(fakeApi.lastUpdateRequest!['donGiaGiaoDich'], equals(110000.0));
      expect(fakeApi.lastUpdateRequest!['loaiXuLy'], equals('Cà đặc sản'));

      // Verify UI updated
      expect(find.text('2.200 kg'), findsNWidgets(2));
      expect(find.text('110.000 đ/kg'), findsOneWidget);
      expect(find.text('Cà đặc sản'), findsOneWidget);
    });

    testWidgets('WeighingForm with existing ticket displays edit title and update button', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final existingTicket = WeighingTicket(
        id: 'ticket-edit-1',
        ngayCan: DateTime.now(),
        tenDaiLy: 'Đại lý Minh Phát',
        tongSoCanKg: 1500,
        coTruBi: true,
        soLuongBao: 15,
        trongLuongVoBao: 0.5,
        khoiLuongTinhKg: 1492.5,
        doAmDoDuoc: 15.0,
        doTapDoDuoc: 0.5,
        coDuDiTruChuan: false,
        soKyTruThucTe: 0,
        khoiLuongThucNhanKg: 1470,
        donGiaGiaoDich: 88000,
        thanhTien: 1470 * 88000,
        loaiXuLy: 'KY_GUI',
        daiLyId: 'dealer-1',
        muaVuId: 'season-1',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: WeighingForm(existing: existingTicket),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sửa phiếu cân'), findsOneWidget);
      expect(find.text('Cập nhật phiếu cân'), findsOneWidget);
      expect(find.text('Đại lý Minh Phát'), findsOneWidget);
    });
  });
}
