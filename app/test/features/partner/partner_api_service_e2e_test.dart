import 'dart:convert';

import 'package:caphe_app/features/partner/data/partner_api_service.dart';
import 'package:caphe_app/features/partner/models/dealer.dart';
import 'package:caphe_app/services/api/api_config.dart';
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
    secureStorageMap['access_token'] = 'test-jwt-token-xyz';
    secureStorageMap['token_type'] = 'Bearer';
    secureStorageMap['nong_ho_id'] = 'nong-ho-daklak-101';
  });

  group('R1.2 PartnerApiService Dynamic BaseUrl - Tier 1: Feature Coverage', () {
    test('PartnerApiService.baseUrl delegates directly to ApiConfig.baseUrl', () {
      expect(PartnerApiService.baseUrl, equals(ApiConfig.baseUrl));
    });

    test('getDealers issues GET to dynamic ApiConfig.baseUrl/api/dai-ly-ky-gui', () async {
      var requestedUrl = '';
      final mockClient = MockClient((request) async {
        requestedUrl = request.url.toString();
        expect(request.headers['Authorization'], 'Bearer test-jwt-token-xyz');
        return http.Response.bytes(
          utf8.encode(jsonEncode([
            {
              'id': 'dl-1',
              'tenDaiLy': 'Đại lý Tám Thắng',
              'soDienThoai': '0905123456',
              'tongTonKhoNguyenKg': 15000,
              'trangThaiSo': 'Đang hoạt động',
            }
          ])),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        final dealers = await service.getDealers();
        expect(dealers.length, 1);
        expect(dealers.first.tenDaiLy, 'Đại lý Tám Thắng');
      }, () => mockClient);

      expect(requestedUrl, startsWith(PartnerApiService.baseUrl));
      expect(requestedUrl, endsWith('/api/dai-ly-ky-gui'));
    });

    test('getLoans issues GET to dynamic ApiConfig.baseUrl/api/khoan-ung-truoc', () async {
      var requestedUrl = '';
      final mockClient = MockClient((request) async {
        requestedUrl = request.url.toString();
        return http.Response.bytes(
          utf8.encode(jsonEncode([
            {
              'id': 'loan-1',
              'daiLyId': 'dl-1',
              'loaiUng': 'Tiền mặt',
              'soTienGoc': 20000000,
              'laiSuatThoaThuan': 1.2,
              'ngayUng': '2026-09-01T00:00:00',
              'duNoConLai': 20000000,
              'daTatToan': false,
            }
          ])),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        final testDealers = [
          const Dealer(
            id: 'dl-1',
            tenDaiLy: 'Đại lý Tám Thắng',
            soDienThoai: '0905123456',
            diaChi: '',
            tongTonKhoNguyenKg: 15000,
            trangThaiSo: 'Đang hoạt động',
          )
        ];
        final loans = await service.getLoans(dealers: testDealers);
        expect(loans.length, 1);
        expect(loans.first.soTienGoc, 20000000);
      }, () => mockClient);

      expect(requestedUrl, startsWith(PartnerApiService.baseUrl));
      expect(requestedUrl, endsWith('/api/khoan-ung-truoc'));
    });

    test('getSeasons issues GET to dynamic ApiConfig.baseUrl/api/mua-vu', () async {
      var requestedUrl = '';
      final mockClient = MockClient((request) async {
        requestedUrl = request.url.toString();
        return http.Response.bytes(
          utf8.encode(jsonEncode([
            {'id': 'mv-2526', 'ten': 'Vụ 2025–2026'}
          ])),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        final seasons = await service.getSeasons();
        expect(seasons.length, 1);
        expect(seasons.first['ten'], 'Vụ 2025–2026');
      }, () => mockClient);

      expect(requestedUrl, startsWith(PartnerApiService.baseUrl));
      expect(requestedUrl, endsWith('/api/mua-vu'));
    });

    test('getConsignments issues GET to dynamic ApiConfig.baseUrl/api/phieu-can-tru-dotap', () async {
      var requestedUrl = '';
      final mockClient = MockClient((request) async {
        requestedUrl = request.url.toString();
        return http.Response.bytes(
          utf8.encode(jsonEncode([
            {'id': 'pc-01', 'soPhieu': 'PC-2026-001', 'khoiLuongThucNhan': 3850.5}
          ])),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        final consignments = await service.getConsignments();
        expect(consignments.length, 1);
        expect(consignments.first['soPhieu'], 'PC-2026-001');
      }, () => mockClient);

      expect(requestedUrl, startsWith(PartnerApiService.baseUrl));
      expect(requestedUrl, endsWith('/api/phieu-can-tru-dotap'));
    });
  });

  group('R1.2 PartnerApiService Dynamic BaseUrl - Tier 2: Boundary & Corner Cases', () {
    test('Throws exception when user is not authenticated (no token)', () async {
      secureStorageMap.remove('access_token');
      final service = PartnerApiService();

      expect(
        () => service.getDealers(),
        throwsA(predicate((e) => e.toString().contains('Bạn chưa đăng nhập'))),
      );
    });

    test('Throws exception on HTTP 401 Unauthorized from backend', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Unauthorized', 401);
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        expect(() => service.getDealers(), throwsException);
      }, () => mockClient);
    });

    test('Throws exception on HTTP 500 Internal Server Error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        expect(() => service.getConsignments(), throwsException);
      }, () => mockClient);
    });

    test('Handles empty list response cleanly without crashing', () async {
      final mockClient = MockClient((request) async {
        return http.Response('[]', 200, headers: {'content-type': 'application/json'});
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        final dealers = await service.getDealers();
        expect(dealers, isEmpty);
      }, () => mockClient);
    });

    test('Throws exception when response body is not a JSON list for getDealers', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{"error":"unexpected"}', 200);
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        expect(() => service.getDealers(), throwsException);
      }, () => mockClient);
    });
  });

  group('R1.2 PartnerApiService Dynamic BaseUrl - Tier 3: Cross-Feature Combinations', () {
    test('Create dealer then retrieve dealer list verifies end-to-end data flow', () async {
      final serverDealers = <Map<String, dynamic>>[];

      final mockClient = MockClient((request) async {
        if (request.method == 'POST' && request.url.path == '/api/dai-ly-ky-gui') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final created = {
            'id': 'dl-${serverDealers.length + 1}',
            ...body,
          };
          serverDealers.add(created);
          return http.Response.bytes(
            utf8.encode(jsonEncode(created)),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.method == 'GET' && request.url.path == '/api/dai-ly-ky-gui') {
          return http.Response.bytes(
            utf8.encode(jsonEncode(serverDealers)),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        const newDealer = Dealer(
          id: '',
          tenDaiLy: 'Đại lý Cà phê Cư M’gar',
          soDienThoai: '0912345678',
          diaChi: 'Huyện Cư M’gar, Đắk Lắk',
          tongTonKhoNguyenKg: 0,
          trangThaiSo: 'Đang hoạt động',
        );

        final created = await service.createDealer(newDealer);
        expect(created.id, 'dl-1');
        expect(created.tenDaiLy, 'Đại lý Cà phê Cư M’gar');

        final fetched = await service.getDealers();
        expect(fetched.length, 1);
        expect(fetched.first.tenDaiLy, 'Đại lý Cà phê Cư M’gar');
      }, () => mockClient);
    });

    test('Filter loans by daiLyId only returns matching dealer advance loans', () async {
      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode([
            {
              'id': 'loan-1',
              'daiLyId': 'dl-1',
              'loaiUng': 'Tiền mặt',
              'soTienGoc': 10000000,
              'laiSuatThoaThuan': 1.0,
              'ngayUng': '2026-09-01',
              'duNoConLai': 10000000,
              'daTatToan': false,
            },
            {
              'id': 'loan-2',
              'daiLyId': 'dl-2',
              'loaiUng': 'Phân bón',
              'soTienGoc': 15000000,
              'laiSuatThoaThuan': 0.0,
              'ngayUng': '2026-09-10',
              'duNoConLai': 15000000,
              'daTatToan': false,
            },
          ])),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();
        const dealers = [
          Dealer(id: 'dl-1', tenDaiLy: 'Đại lý 1', soDienThoai: '', diaChi: '', tongTonKhoNguyenKg: 0, trangThaiSo: ''),
          Dealer(id: 'dl-2', tenDaiLy: 'Đại lý 2', soDienThoai: '', diaChi: '', tongTonKhoNguyenKg: 0, trangThaiSo: ''),
        ];

        final dl1Loans = await service.getLoans(daiLyId: 'dl-1', dealers: dealers);
        expect(dl1Loans.length, 1);
        expect(dl1Loans.first.daiLyId, 'dl-1');
        expect(dl1Loans.first.tenDaiLy, 'Đại lý 1');

        final allLoans = await service.getLoans(dealers: dealers);
        expect(allLoans.length, 2);
      }, () => mockClient);
    });
  });

  group('R1.2 PartnerApiService Dynamic BaseUrl - Tier 4: Real-World Application Scenarios', () {
    test('Consignment delivery workflow: load dealers -> record consignment ticket -> verify history', () async {
      final consignments = <Map<String, dynamic>>[];

      final mockClient = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/dai-ly-ky-gui') {
          return http.Response.bytes(
            utf8.encode(jsonEncode([
              {
                'id': 'dl-hoa-thang',
                'tenDaiLy': 'Đại lý Hòa Thắng',
                'soDienThoai': '0987654321',
                'tongTonKhoNguyenKg': 50000,
                'trangThaiSo': 'Đang hoạt động',
              }
            ])),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'POST' && request.url.path == '/api/phieu-can-tru-dotap') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final savedTicket = {
            'id': 'pc-2026-11-01',
            ...body,
            'createdAt': DateTime.now().toIso8601String(),
          };
          consignments.add(savedTicket);
          return http.Response.bytes(
            utf8.encode(jsonEncode(savedTicket)),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'GET' && request.url.path == '/api/phieu-can-tru-dotap') {
          return http.Response.bytes(
            utf8.encode(jsonEncode(consignments)),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response('Not Found', 404);
      });

      await http.runWithClient(() async {
        final service = PartnerApiService();

        // 1. Farmer arrives at dealer with coffee truck and loads dealer list
        final dealers = await service.getDealers();
        expect(dealers.isNotEmpty, isTrue);
        final selectedDealer = dealers.first;
        expect(selectedDealer.id, 'dl-hoa-thang');

        // 2. Weigher issues slip: 5000 kg gross, tare 25kg, moisture 18.2%, net 4850 kg
        final ticketData = {
          'soPhieu': 'PC-8899',
          'daiLyId': selectedDealer.id,
          'ngayCan': '2026-11-14',
          'tongSoCanKg': 5000.0,
          'khoiLuongTinhKg': 4975.0,
          'doAmDoDuoc': 18.2,
          'doTapDoDuoc': 1.8,
          'khoiLuongThucNhanKg': 4725.5,
          'trangThaiChotGia': 'CHUA_CHOT',
        };

        final createdTicket = await service.createConsignment(ticketData);
        expect(createdTicket['id'], 'pc-2026-11-01');
        expect(createdTicket['soPhieu'], 'PC-8899');
        expect(createdTicket['ngayCan'], '2026-11-14');

        // 3. Farmer checks consignment history
        final history = await service.getConsignments();
        expect(history.length, 1);
        expect(history.first['khoiLuongThucNhanKg'], 4725.5);
      }, () => mockClient);
    });
  });
}
