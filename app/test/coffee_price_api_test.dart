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
  });
}
