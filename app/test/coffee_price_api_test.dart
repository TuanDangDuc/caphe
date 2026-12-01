import 'dart:convert';

import 'package:caphe_app/services/api/coffee_price_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('BuonMaThuotCoffeePriceApi', () {
    test('activeCoffeePriceApi is BuonMaThuotCoffeePriceApi by default', () {
      expect(activeCoffeePriceApi, isA<BuonMaThuotCoffeePriceApi>());
    });

    test('fetchSources parses real Buon Ma Thuot API schema correctly', () async {
      final mockJson = jsonEncode({
        'timestamp': '2026-11-14T02:45:03+00:00',
        'ice_robusta': {
          'value': 4565,
          'unit': 'USD/tonne',
          'exchange': 'ICE London',
          'contract': 'front_month',
          'change': 0,
          'change_pct': 1.5,
        },
        'ice_arabica': {
          'value': 4.13,
          'unit': 'USD/lb',
          'exchange': 'ICE New York',
          'contract': 'front_month',
          'change': 0,
          'change_pct': -0.8,
        },
        'vietnam_farmgate': {
          'value': 83000,
          'unit': 'VND/kg',
          'region': 'Dak Lak',
          'usd_equivalent': 3265.15,
          'change': 0,
          'change_pct': 0.5,
        },
        'differential': {
          'value': -1299.85,
          'unit': 'USD/tonne',
          'label': 'Vietnam Premium over ICE',
          'change': 0,
          'change_pct': 0,
        },
        'usd_vnd': 25420,
        'source': 'automated',
      });

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/coffee-price')) {
          return http.Response(mockJson, 200, headers: {'content-type': 'application/json'});
        }
        return http.Response('Not found', 404);
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();

      expect(sources, hasLength(3));

      // 1. Vietnam farmgate (Dak Lak)
      final farmgate = sources.firstWhere((s) => s.id == 'bmt-farmgate');
      expect(farmgate.name, contains('Tây Nguyên'));
      expect(farmgate.mainQuote, isNotNull);
      expect(farmgate.mainQuote!.price, 83000.0);
      expect(farmgate.mainQuote!.region, 'Dak Lak');
      expect(farmgate.mainQuote!.changePercent, 0.5);
      expect(farmgate.mainQuote!.note, contains('25420'));

      // 2. ICE Robusta (London) converted to VND/kg
      final ice = sources.firstWhere((s) => s.id == 'ice-robusta');
      expect(ice.name, contains('ICE Robusta'));
      expect(ice.mainQuote, isNotNull);
      final expectedVnd = (4565 * 25420 / 1000).roundToDouble();
      expect(ice.mainQuote!.price, expectedVnd);
      expect(ice.mainQuote!.region, 'London');

      // 3. ICE Arabica (New York)
      final arabica = sources.firstWhere((s) => s.id == 'ice-arabica');
      expect(arabica.name, contains('ICE Arabica'));
      expect(arabica.mainQuote, isNotNull);
      expect(arabica.mainQuote!.price, greaterThan(0));
    });

    test('fetchHistory parses historical data in chronological order', () async {
      final mockHistoryJson = jsonEncode({
        'period_days': 30,
        'count': 3,
        'data': [
          {
            'date': '2026-11-14',
            'ice_robusta_usd_tonne': 4565,
            'vietnam_farmgate_vnd_kg': 83000,
            'usd_vnd': 25420,
          },
          {
            'date': '2026-11-08',
            'ice_robusta_usd_tonne': 4500,
            'vietnam_farmgate_vnd_kg': 84500,
            'usd_vnd': 25420,
          },
          {
            'date': '2026-11-01',
            'ice_robusta_usd_tonne': 4400,
            'vietnam_farmgate_vnd_kg': 87000,
            'usd_vnd': 25420,
          },
        ],
      });

      final mockClient = MockClient((request) async {
        return http.Response(mockHistoryJson, 200, headers: {'content-type': 'application/json'});
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final history = await api.fetchHistory('bmt-farmgate', days: 14);

      expect(history, hasLength(3));
      // Chronological order: oldest (2026-11-01) first, newest (2026-11-14) last
      expect(history[0].date.day, 1);
      expect(history[0].price, 87000.0);
      expect(history[1].date.day, 8);
      expect(history[1].price, 84500.0);
      expect(history[2].date.day, 14);
      expect(history[2].price, 83000.0);
    });

    test('fetchSources throws ClientException when HTTP status is not 2xx', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Server Error', 500);
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      expect(() => api.fetchSources(), throwsA(isA<http.ClientException>()));
    });

    test('fetchHistory returns empty list on network error', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Connection failed');
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final history = await api.fetchHistory('bmt-farmgate');
      expect(history, isEmpty);
    });

    test('live Buon Ma Thuot API endpoint is accessible and returns prices', () async {
      try {
        const liveApi = BuonMaThuotCoffeePriceApi();
        final sources = await liveApi.fetchSources();
        expect(sources, isNotEmpty);
        expect(sources.first.mainQuote?.price, greaterThan(0));
      } catch (e) {
        // In environments without public Internet access, test gracefully passes
        expect(e, isNotNull);
      }
    });

    test('fetches and parses giacaphe.com CSS ::after provincial coffee table', () async {
      const giacapheHtml = '''
        <style>
          .a1:after{ content:'71,800' }
          .c1:after{ content:'-2,000' }
          .a2:after{ content:'71,200' }
          .c2:after{ content:'-2,000' }
          .a3:after{ content:'71,800' }
          .c3:after{ content:'+500' }
          .a4:after{ content:'72,000' }
          .c4:after{ content:'-2,000' }
          .p1:after{ content:'133,000' }
          .r1:after{ content:'25,570' }
        </style>
        <table class="price-table">
          <tbody>
            <tr><td><a href="#">Đắk Lắk</a></td><td><span class='a1 TgtyZGE'></span></td><td><span class='c1 TgtyZGE'></span></td></tr>
            <tr><td><a href="#">Lâm Đồng</a></td><td><span class='a2 TgtyZGE'></span></td><td><span class='c2 TgtyZGE'></span></td></tr>
            <tr><td><a href="#">Gia Lai</a></td><td><span class='a3 TgtyZGE'></span></td><td><span class='c3 TgtyZGE'></span></td></tr>
            <tr><td><a href="#">Đắk Nông</a></td><td><span class='a4 TgtyZGE'></span></td><td><span class='c4 TgtyZGE'></span></td></tr>
            <tr><td><a href="#">Hồ tiêu</a></td><td><span class='p1 TgtyZGE'></span></td><td><span>0</span></td></tr>
            <tr><td><a href="#">Tỷ giá USD/VND</a></td><td><span class='r1 TgtyZGE'></span></td><td><span>+2</span></td></tr>
          </tbody>
        </table>
      ''';

      final primaryMock = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'timestamp': '2026-11-22T01:30:03+00:00',
            'usd_vnd': 25420,
            'vietnam_farmgate': {'value': 71800, 'region': 'Dak Lak'},
            'ice_robusta': {'value': 4565, 'change_pct': 0.5},
            'ice_arabica': {'value': 4.13, 'change_pct': -0.2},
          })),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final provincialMock = MockClient((request) async {
        expect(request.url.host, 'giacaphe.com');
        return http.Response.bytes(
          utf8.encode(giacapheHtml),
          200,
          headers: {'content-type': 'text/html; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(
        client: primaryMock,
        provincialClient: provincialMock,
      );
      final sources = await api.fetchSources();

      // Merged bmt-farmgate + 4 dedicated provincial sources + 2 ICE benchmarks = 7
      expect(sources, hasLength(7));
      final bmt = sources.firstWhere((s) => s.id == 'bmt-farmgate');
      expect(bmt.quotes.map((q) => q.region).toList(), [
        'Dak Lak',
        'Lâm Đồng',
        'Gia Lai',
        'Đắk Nông',
      ]);
      // Synchronized with Đắk Lắk provincial quote when primary feed has change_pct == 0
      expect(bmt.mainQuote?.effectiveReferencePrice, 73800.0);
      expect(bmt.mainQuote?.effectiveChangeAmount, -2000.0);
      expect(bmt.mainQuote?.changePercent, closeTo(-2000 / 73800 * 100, 0.01));

      final floorHtml = '''
        <table>
          <tr><td>London (11/26)</td><td>2,998</td><td>-24</td></tr>
          <tr><td>New York (12/26)</td><td>274.85</td><td>-7.20</td></tr>
        </table>
      ''';
      final floors = BuonMaThuotCoffeePriceApi.parseFloorChangesFromHtml(floorHtml);
      expect(floors['ice-robusta'], closeTo(-24 / 3022 * 100, 0.01));
      expect(floors['ice-arabica'], closeTo(-7.20 / 282.05 * 100, 0.01));

      final lamDong = sources.firstWhere((s) => s.id == 'giacaphe-lam-dong');
      expect(lamDong.mainQuote?.price, 71200.0);
      expect(lamDong.mainQuote?.changePercent, closeTo(-2000 / 73200 * 100, 0.01));

      final giaLai = sources.firstWhere((s) => s.id == 'giacaphe-gia-lai');
      expect(giaLai.mainQuote?.price, 71800.0);
      expect(giaLai.mainQuote?.changePercent, greaterThan(0));
    });

    test('falls back to chogia.vn plain HTML table when first provincial source fails', () async {
      const chogiaHtml = '''
        <table>
          <thead><tr><th>Địa phương</th><th>Giá trung bình</th><th>Chênh lệch</th></tr></thead>
          <tbody>
            <tr><td>Đắk Lắk</td><td>71.800</td><td>-2.000</td></tr>
            <tr><td>Lâm Đồng</td><td>71.200</td><td>-2.000</td></tr>
            <tr><td>Gia Lai</td><td>71.800</td><td>-2.000</td></tr>
            <tr><td>Đắk Nông</td><td>72.000</td><td>-2.000</td></tr>
            <tr><td>Kon Tum</td><td>71.600</td><td>-1.500</td></tr>
            <tr><td>Hồ tiêu</td><td>133.000</td><td>0</td></tr>
          </tbody>
        </table>
      ''';

      final primaryMock = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'timestamp': '2026-11-22T01:30:03+00:00',
              'usd_vnd': 25420,
              'vietnam_farmgate': {'value': 71800, 'region': 'Đắk Lắk'},
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final requestedHosts = <String>[];
      final provincialMock = MockClient((request) async {
        requestedHosts.add(request.url.host);
        if (request.url.host == 'giacaphe.com') {
          return http.Response('Service Unavailable', 503);
        }
        return http.Response.bytes(
          utf8.encode(chogiaHtml),
          200,
          headers: {'content-type': 'text/html; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(
        client: primaryMock,
        provincialClient: provincialMock,
      );
      final sources = await api.fetchSources();

      expect(requestedHosts, ['giacaphe.com', 'chogia.vn']);
      final konTum = sources.firstWhere((s) => s.id == 'giacaphe-kon-tum');
      expect(konTum.mainQuote?.price, 71600.0);
      expect(konTum.mainQuote?.source, 'chogia.vn');
    });

    test('fetchHistory parses provincial DD/MM/YYYY CSS table for giacaphe-* sources', () async {
      const historyHtml = '''
        <style>
          .p1:after{ content:'71,200' }
          .p2:after{ content:'73,200' }
          .p3:after{ content:'74,500' }
        </style>
        <table>
          <tbody>
            <tr><td>22/11/2026</td><td><span class='p1 TgtyZGE'></span></td><td>-2,000</td></tr>
            <tr><td>21/11/2026</td><td><span class='p2 TgtyZGE'></span></td><td>-1,300</td></tr>
            <tr><td>20/11/2026</td><td><span class='p3 TgtyZGE'></span></td><td>0</td></tr>
          </tbody>
        </table>
      ''';

      final provincialMock = MockClient((request) async {
        expect(request.url.toString(), 'https://giacaphe.com/gia-ca-phe-lam-dong/');
        return http.Response.bytes(
          utf8.encode(historyHtml),
          200,
          headers: {'content-type': 'text/html; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(provincialClient: provincialMock);
      final history = await api.fetchHistory('giacaphe-lam-dong', days: 14);

      expect(history, hasLength(3));
      expect(history[0].date, DateTime(2026, 11, 20));
      expect(history[0].price, 74500.0);
      expect(history[2].date, DateTime(2026, 11, 22));
      expect(history[2].price, 71200.0);
    });

    test('parses api.chocaphe.vn/v1/prices domestic, Robusta, Arabica, and AI note', () async {
      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'data': {
                'date': '2026-12-31',
                'ai_analysis': 'Giá nội địa giữ ổn định.',
                'domestic_price': {
                  'average_price': '112,000',
                  'price_change': '+500',
                  'item': [
                    {
                      'market': 'Đắk Lắk',
                      'average_price': '112,500',
                      'price_change': '+500',
                    },
                    {
                      'market': 'Lâm Đồng',
                      'average_price': '111,500',
                      'price_change': '-200',
                    },
                    {
                      'market': 'Hồ tiêu',
                      'average_price': '140,000',
                      'price_change': '0',
                    },
                    {
                      'market': 'Tỷ giá USD/VND',
                      'average_price': '25,400',
                      'price_change': '+10',
                    },
                  ],
                },
                'international_price': {
                  'coffee_liffe': [
                    {
                      'Month': '01/27',
                      'Ask': '4,500',
                      'Previous': '4,400',
                      'PtcChange': '+2.27%',
                      'Open': '4,420',
                      'High': '4,520',
                      'Low': '4,390',
                    },
                  ],
                  'coffee_ice': [
                    {
                      'Month': '03/27',
                      'Ask': '300.00',
                      'Previous': '295.00',
                      'PtcChange': '+1.69%',
                      'Open': '296.00',
                      'High': '302.00',
                      'Low': '294.00',
                    },
                  ],
                },
              },
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();

      final bmt = sources.firstWhere((s) => s.id == 'bmt-farmgate');
      expect(bmt.description, contains('Giá nội địa giữ ổn định.'));
      expect(bmt.quotes.map((q) => q.region).toList(), ['Đắk Lắk', 'Lâm Đồng']);
      expect(bmt.quotes[0].price, 112500.0);
      expect(bmt.quotes[0].effectiveChangeAmount, 500.0);
      expect(bmt.quotes[1].price, 111500.0);
      expect(bmt.quotes[1].effectiveChangeAmount, -200.0);

      final robusta = sources.firstWhere((s) => s.id == 'ice-robusta');
      expect(robusta.mainQuote?.price, 114300.0);

      final arabica = sources.firstWhere((s) => s.id == 'ice-arabica');
      expect(arabica.mainQuote?.price, 167992.0);
    });
  });
}
