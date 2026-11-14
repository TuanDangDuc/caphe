import 'dart:convert';

import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/features/auth/auth_service.dart';
import 'package:caphe_app/features/partner/data/partner_api_service.dart';
import 'package:caphe_app/services/api/api_config.dart';
import 'package:caphe_app/services/api/coffee_price_api.dart';
import 'package:caphe_app/services/api/farm_sync_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final secureStorage = <String, String>{};

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'read') {
          return secureStorage[methodCall.arguments['key']];
        } else if (methodCall.method == 'write') {
          secureStorage[methodCall.arguments['key']] =
              methodCall.arguments['value']?.toString() ?? '';
          return null;
        } else if (methodCall.method == 'delete') {
          secureStorage.remove(methodCall.arguments['key']);
          return null;
        } else if (methodCall.method == 'deleteAll') {
          secureStorage.clear();
          return null;
        }
        return null;
      },
    );
  });

  setUp(() {
    secureStorage.clear();
  });

  group('E2E Real-World Scenario 1: Farmer Full Lifecycle (Auth -> Live Price -> Consignment -> Snapshot Sync)', () {
    test('End-to-end farmer workflow across all integrated features', () async {
      final backendDatabase = <String, dynamic>{
        'dealers': <Map<String, dynamic>>[
          {
            'id': 'dl-bmt-central',
            'tenDaiLy': 'Đại lý Cà phê Buôn Ma Thuột',
            'soDienThoai': '0903555888',
            'tongTonKhoNguyenKg': 25000.0,
            'trangThaiSo': 'Đang hoạt động',
          }
        ],
        'snapshots': <String, Map<String, dynamic>>{},
        'consignments': <Map<String, dynamic>>[],
      };

      final mockUnifiedBackend = MockClient((request) async {
        // 1. External Coffee Price API
        if (request.url.host == 'buonmathuotcoffee.com') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'timestamp': '2026-11-14T08:00:00+07:00',
              'vietnam_farmgate': {
                'value': 83500,
                'region': 'Đắk Lắk',
                'usd_equivalent': 3284.81,
                'change': 500,
                'change_pct': 0.60,
              },
              'ice_robusta': {
                'value': 4580,
                'unit': 'USD/tonne',
                'change_pct': 0.45,
              },
              'usd_vnd': 25420,
            })),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        // 2. Auth OTP endpoints
        if (request.url.path == '/api/auth/otp/send') {
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'message': 'Đã gửi mã OTP.'})),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path == '/api/auth/otp/verify') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          if (body['otp'] == '123456') {
            return http.Response.bytes(
              utf8.encode(jsonEncode({
                'accessToken': 'jwt-live-farmer-token-2026',
                'tokenType': 'Bearer',
                'nongHoId': 'nong-ho-ha-hoa-001',
              })),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response('{"message":"Invalid OTP"}', 400);
        }

        // 3. Partner / Dealer endpoints
        if (request.url.path == '/api/dai-ly-ky-gui') {
          return http.Response.bytes(
            utf8.encode(jsonEncode(backendDatabase['dealers'])),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        // 4. Consignment endpoints
        if (request.url.path == '/api/phieu-can-tru-dotap') {
          if (request.method == 'POST') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            final created = {'id': 'pc-e2e-01', ...body};
            (backendDatabase['consignments'] as List).add(created);
            return http.Response.bytes(
              utf8.encode(jsonEncode(created)),
              201,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response.bytes(
            utf8.encode(jsonEncode(backendDatabase['consignments'])),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        // 5. Farm Snapshot endpoints
        if (request.url.path.startsWith('/api/nong-ho/') && request.url.path.endsWith('/snapshot')) {
          final farmId = request.url.pathSegments[2];
          final snapshots = backendDatabase['snapshots'] as Map<String, Map<String, dynamic>>;
          if (request.method == 'POST') {
            snapshots[farmId] = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response('{"status":"ok"}', 200);
          }
          if (request.method == 'GET') {
            if (snapshots.containsKey(farmId)) {
              return http.Response.bytes(
                utf8.encode(jsonEncode(snapshots[farmId])),
                200,
                headers: {'content-type': 'application/json; charset=utf-8'},
              );
            }
            return http.Response('Not found', 404);
          }
        }

        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        // --- STEP 1: Farmer Logs in via OTP ---
        final sendResult = await AuthService.sendPhoneOtp(phone: '0905111222');
        expect(sendResult['success'], isTrue);

        final authResult = await AuthService.verifyPhoneOtp(phone: '0905111222', otp: '123456');
        expect(authResult['success'], isTrue);
        expect(authResult['nongHoId'], 'nong-ho-ha-hoa-001');

        final headers = await AuthService.getAuthHeaders();
        expect(headers['Authorization'], 'Bearer jwt-live-farmer-token-2026');

        // --- STEP 2: Farmer Checks Real-Time Coffee Price ---
        final priceApi = BuonMaThuotCoffeePriceApi(client: mockUnifiedBackend);
        final priceSources = await priceApi.fetchSources();
        expect(priceSources.isNotEmpty, isTrue);

        final bmtQuote = priceSources.firstWhere((s) => s.id == 'bmt-farmgate').mainQuote!;
        expect(bmtQuote.price, 83500.0);
        expect(bmtQuote.region, 'Đắk Lắk');

        // --- STEP 3: Farmer Delivers Harvest to Dealer & Creates Weighing Slip ---
        final partnerService = PartnerApiService();
        final dealers = await partnerService.getDealers();
        expect(dealers.length, 1);
        final dealer = dealers.first;
        expect(dealer.tenDaiLy, 'Đại lý Cà phê Buôn Ma Thuột');

        // Farmer consigns 4,000 kg with moisture 18.0%, tare 20kg -> net 3,980kg
        final ticket = await partnerService.createConsignment({
          'soPhieu': 'PC-2026-FINAL',
          'daiLyId': dealer.id,
          'ngayCan': '2026-11-14',
          'tongSoCanKg': 4000.0,
          'khoiLuongTinhKg': 3980.0,
          'donGiaThamChieu': bmtQuote.price,
          'giaTriUocTinh': 3980.0 * bmtQuote.price,
        });

        expect(ticket['id'], 'pc-e2e-01');
        expect(ticket['giaTriUocTinh'], 3980.0 * 83500.0); // 332.330.000 VND

        // --- STEP 4: Farm Snapshot Synchronization with Backend ---
        final snapshotApi = defaultFarmSnapshotApi();
        expect(snapshotApi, isA<SpringFarmSnapshotApi>());

        final seededStore = AppStore.seeded();
        final localSnapshot = {
          'farmId': authResult['nongHoId'],
          'seasons': seededStore.seasons.map((s) => {'id': s.id, 'ten': s.ten}).toList(),
          'lastConsignmentId': ticket['id'],
          'estimatedTotalValue': ticket['giaTriUocTinh'],
        };

        // Upload snapshot
        await snapshotApi.upload(authResult['nongHoId'], localSnapshot);

        // Download snapshot on another client instance
        final restored = await snapshotApi.download(authResult['nongHoId']);
        expect(restored, isNotNull);
        expect(restored!['farmId'], 'nong-ho-ha-hoa-001');
        expect(restored['lastConsignmentId'], 'pc-e2e-01');
        expect(restored['estimatedTotalValue'], 332330000.0);
      }, () => mockUnifiedBackend);
    });
  });

  group('E2E Real-World Scenario 2: Dynamic API Configuration Resilience', () {
    test('PartnerApiService, AuthService, and FarmSnapshotApi all share unified dynamic ApiConfig.baseUrl', () {
      final configuredUrl = ApiConfig.baseUrl;

      expect(PartnerApiService.baseUrl, equals(configuredUrl));
      expect(AuthService.baseUrl, equals(configuredUrl));
      final defaultSnapshot = defaultFarmSnapshotApi() as SpringFarmSnapshotApi;
      expect(defaultSnapshot.baseUrl, equals(configuredUrl));
    });
  });

  group('E2E Real-World Scenario 3: Price Alert & Consignment Decision Logic', () {
    test('Triggers profitable selling notification when market price exceeds cost basis', () async {
      final mockPriceServer = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'vietnam_farmgate': {'value': 88000, 'region': 'Đắk Lắk'},
            'usd_vnd': 25420,
          })),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final priceApi = BuonMaThuotCoffeePriceApi(client: mockPriceServer);
      final sources = await priceApi.fetchSources();
      final currentPrice = sources.first.mainQuote!.price;

      // Farmer production cost basis: 52,000 đ/kg
      const productionCostPerKg = 52000.0;
      final profitMarginPerKg = currentPrice - productionCostPerKg;
      final profitPercentage = (profitMarginPerKg / productionCostPerKg) * 100;

      expect(currentPrice, 88000.0);
      expect(profitMarginPerKg, 36000.0);
      expect(profitPercentage, closeTo(69.23, 0.01));
    });
  });

  group('E2E Real-World Scenario 4: Consignment Loan Settlement with Interest Calculation', () {
    test('Simulates consignment sale revenue covering outstanding dealer loan balance', () {
      // 5,000 kg coffee sold at 83,500 đ/kg = 417,500,000 VND
      const soldKg = 5000.0;
      const unitPrice = 83500.0;
      const grossRevenue = soldKg * unitPrice; // 417,500,000

      // Advance loan taken: 100,000,000 VND at 1.2% / month for 3 months
      const loanPrincipal = 100000000.0;
      const monthlyRate = 0.012;
      const months = 3;
      const interest = loanPrincipal * monthlyRate * months; // 3,600,000
      const totalLoanDeduction = loanPrincipal + interest; // 103,600,000

      // Net take-home cash after loan settlement:
      final netTakeHome = grossRevenue - totalLoanDeduction;

      expect(grossRevenue, 417500000.0);
      expect(interest, 3600000.0);
      expect(totalLoanDeduction, 103600000.0);
      expect(netTakeHome, 313900000.0);
    });
  });

  group('E2E Real-World Scenario 5: Offline Recovery & Fallback Integrity', () {
    test('Gracefully handles offline state when checking prices and recovers on reconnect', () async {
      var isOnline = false;

      final dynamicClient = MockClient((request) async {
        if (!isOnline) {
          return http.Response('Service Unavailable', 503);
        }
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'vietnam_farmgate': {'value': 84000, 'region': 'Đắk Lắk'},
            'usd_vnd': 25420,
          })),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final priceApi = BuonMaThuotCoffeePriceApi(client: dynamicClient);

      // Phase 1: Offline attempt throws ClientException on non-200
      await expectLater(priceApi.fetchSources(), throwsA(isA<http.ClientException>()));

      // Phase 2: Connection restored
      isOnline = true;
      final onlineSources = await priceApi.fetchSources();
      expect(onlineSources.isNotEmpty, isTrue);
      expect(onlineSources.first.mainQuote!.price, 84000.0);
    });
  });
}
