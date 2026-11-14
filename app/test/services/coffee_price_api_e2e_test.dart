import 'dart:convert';

import 'package:caphe_app/services/api/coffee_price_api.dart';
import 'package:caphe_app/services/app_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('R3.1 BuonMaThuotCoffeePriceApi - Tier 1: Feature Coverage', () {
    test('activeCoffeePriceApi is configured to BuonMaThuotCoffeePriceApi by default', () {
      expect(activeCoffeePriceApi, isA<BuonMaThuotCoffeePriceApi>());
    });

    test('BuonMaThuotCoffeePriceApi default endpoint points to buonmathuotcoffee.com', () {
      const api = BuonMaThuotCoffeePriceApi();
      expect(api.endpoint, 'https://buonmathuotcoffee.com/api/v1/coffee-price');
    });

    test('AppRepository uses BuonMaThuotCoffeePriceApi by default', () {
      final repo = AppRepository();
      expect(repo.priceApi, isA<BuonMaThuotCoffeePriceApi>());
    });

    test('fetchSources parses vietnam_farmgate, ice_robusta, and ice_arabica correctly', () async {
      final sampleResponse = {
        'timestamp': '2026-11-14T02:45:03+00:00',
        'ice_robusta': {
          'value': 4565,
          'unit': 'USD/tonne',
          'exchange': 'ICE London',
          'contract': 'front_month',
          'change': 15,
          'change_pct': 0.33,
        },
        'ice_arabica': {
          'value': 4.13,
          'unit': 'USD/lb',
          'exchange': 'ICE New York',
          'contract': 'front_month',
          'change': 0.05,
          'change_pct': 1.22,
        },
        'vietnam_farmgate': {
          'value': 83000,
          'unit': 'VND/kg',
          'region': 'Đắk Lắk',
          'usd_equivalent': 3265.15,
          'change': 500,
          'change_pct': 0.61,
        },
        'usd_vnd': 25420,
        'source': 'automated',
      };

      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://buonmathuotcoffee.com/api/v1/coffee-price');
        return http.Response.bytes(
          utf8.encode(jsonEncode(sampleResponse)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();

      expect(sources.length, 3);

      // Source 1: BMT Farmgate
      final bmt = sources.firstWhere((s) => s.id == 'bmt-farmgate');
      expect(bmt.name, contains('Buôn Ma Thuột'));
      expect(bmt.mainQuote, isNotNull);
      expect(bmt.mainQuote!.price, 83000.0);
      expect(bmt.mainQuote!.region, 'Đắk Lắk');
      expect(bmt.mainQuote!.changePercent, 0.61);
      expect(bmt.mainQuote!.note, contains('25420'));

      // Source 2: ICE Robusta
      final ice = sources.firstWhere((s) => s.id == 'ice-robusta');
      expect(ice.name, contains('ICE Robusta'));
      expect(ice.mainQuote, isNotNull);
      // Converted VND: 4565 * 25420 / 1000 = 116042.3 -> 116042.0
      expect(ice.mainQuote!.price, 116042.0);
      expect(ice.mainQuote!.changePercent, 0.33);

      // Source 3: ICE Arabica
      final arabica = sources.firstWhere((s) => s.id == 'ice-arabica');
      expect(arabica.name, contains('ICE Arabica'));
      expect(arabica.mainQuote, isNotNull);
      // Converted VND: 4.13 * 2.20462 * 25420 = 231451.48 -> 231451.0
      expect(arabica.mainQuote!.price, closeTo(231451.0, 1.0));
    });

    test('fetchHistory parses history data points correctly', () async {
      final sampleHistory = {
        'period_days': 30,
        'count': 3,
        'data': [
          {
            'date': '2026-11-12',
            'ice_robusta_usd_tonne': 4500,
            'vietnam_farmgate_vnd_kg': 82000,
            'usd_vnd': 25400,
          },
          {
            'date': '2026-11-13',
            'ice_robusta_usd_tonne': 4550,
            'vietnam_farmgate_vnd_kg': 82500,
            'usd_vnd': 25410,
          },
          {
            'date': '2026-11-14',
            'ice_robusta_usd_tonne': 4565,
            'vietnam_farmgate_vnd_kg': 83000,
            'usd_vnd': 25420,
          },
        ]
      };

      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/coffee-price/history');
        return http.Response.bytes(
          utf8.encode(jsonEncode(sampleHistory)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final history = await api.fetchHistory('bmt-farmgate', days: 7);

      expect(history.length, 3);
      expect(history.last.price, 82000.0); // list reversed in parsing
      expect(history.first.price, 83000.0);
    });
  });

  group('R3.1 BuonMaThuotCoffeePriceApi - Tier 2: Boundary & Corner Cases', () {
    test('Throws ClientException when server responds with HTTP 500', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      expect(() => api.fetchSources(), throwsA(isA<http.ClientException>()));
    });

    test('Throws ClientException when server responds with HTTP 404', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      expect(() => api.fetchSources(), throwsA(isA<http.ClientException>()));
    });

    test('Returns empty list when JSON response is empty object or invalid type', () async {
      final mockClient = MockClient((request) async {
        return http.Response('[]', 200, headers: {'content-type': 'application/json'});
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();
      expect(sources, isEmpty);
    });

    test('Safely handles missing or zero price fields without throwing exceptions', () async {
      final partialResponse = {
        'timestamp': '2026-11-14T02:45:03+00:00',
        'vietnam_farmgate': {
          'value': 0, // zero price
          'region': 'Đắk Lắk',
        },
        'ice_robusta': null, // missing entirely
        'usd_vnd': null, // fallback rate should be used
      };

      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode(partialResponse)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();
      // Zero price is filtered out, missing ice_robusta excluded
      expect(sources, isEmpty);
    });

    test('fetchHistory handles network failure gracefully and returns empty list', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Network unreachable');
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final history = await api.fetchHistory('bmt-farmgate');
      expect(history, isEmpty);
    });

    test('fetchHistory limits returned points to requested days', () async {
      final manyDays = {
        'data': [
          for (int i = 1; i <= 20; i++)
            {
              'date': '2026-11-${i.toString().padLeft(2, '0')}',
              'vietnam_farmgate_vnd_kg': 80000 + i * 100,
            }
        ]
      };

      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode(manyDays), 200);
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final history = await api.fetchHistory('bmt-farmgate', days: 5);
      expect(history.length, 5);
    });
  });

  group('R3.1 BuonMaThuotCoffeePriceApi - Tier 3: Cross-Feature Combinations', () {
    test('Harvest batch valuation calculated with real-time farmgate quote', () async {
      final liveFeed = {
        'vietnam_farmgate': {'value': 85500, 'region': 'Đắk Lắk', 'change_pct': 1.5},
        'usd_vnd': 25420,
      };

      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode(liveFeed)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();
      final farmgateQuote = sources.first.mainQuote!;

      // Farmer has 3,250 kg net coffee
      const netWeightKg = 3250.0;
      final estimatedRevenue = netWeightKg * farmgateQuote.price;

      expect(farmgateQuote.price, 85500.0);
      expect(estimatedRevenue, 277875000.0); // 277.875.000 VND
    });

    test('Compares farmgate quote against ICE London converted parity', () async {
      final marketFeed = {
        'vietnam_farmgate': {'value': 83000, 'region': 'Đắk Lắk'},
        'ice_robusta': {'value': 4565, 'unit': 'USD/tonne'},
        'usd_vnd': 25420,
      };

      final mockClient = MockClient((request) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode(marketFeed)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);
      final sources = await api.fetchSources();

      final farmgate = sources.firstWhere((s) => s.id == 'bmt-farmgate').mainQuote!.price;
      final iceLondon = sources.firstWhere((s) => s.id == 'ice-robusta').mainQuote!.price;

      expect(iceLondon, greaterThan(farmgate));
      final discountToLondon = iceLondon - farmgate;
      // London: 116,042 vs Farmgate: 83,000 -> difference is 33,042 đ/kg (processing, logistics & export margin)
      expect(discountToLondon, closeTo(33042.0, 1.0));
    });
  });

  group('R3.1 BuonMaThuotCoffeePriceApi - Tier 4: Real-World Application Scenarios', () {
    test('Daily coffee trading morning decision workflow', () async {
      final morningPriceData = {
        'timestamp': '2026-11-14T07:15:00+07:00',
        'vietnam_farmgate': {
          'value': 84200,
          'region': 'Đắk Lắk',
          'usd_equivalent': 3312.35,
          'change': 1200,
          'change_pct': 1.45,
        },
        'ice_robusta': {
          'value': 4610,
          'change_pct': 0.85,
        },
        'usd_vnd': 25420,
      };

      final morningHistoryData = {
        'data': [
          {'date': '2026-11-11', 'vietnam_farmgate_vnd_kg': 81500},
          {'date': '2026-11-12', 'vietnam_farmgate_vnd_kg': 82000},
          {'date': '2026-11-13', 'vietnam_farmgate_vnd_kg': 83000},
          {'date': '2026-11-14', 'vietnam_farmgate_vnd_kg': 84200},
        ]
      };

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/history')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode(morningHistoryData)),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response.bytes(
          utf8.encode(jsonEncode(morningPriceData)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = BuonMaThuotCoffeePriceApi(client: mockClient);

      // Step 1: Farmer wakes up and fetches current market board
      final sources = await api.fetchSources();
      expect(sources.isNotEmpty, isTrue);
      final todayQuote = sources.first.mainQuote!;
      expect(todayQuote.price, 84200.0);
      expect(todayQuote.changePercent, 1.45);

      // Step 2: Farmer inspects past 4 days trend
      final trend = await api.fetchHistory('bmt-farmgate', days: 4);
      expect(trend.length, 4);

      // Verify upward momentum
      final oldestPrice = trend.last.price; // 81500
      final latestPrice = trend.first.price; // 84200
      expect(latestPrice, greaterThan(oldestPrice));

      // Step 3: Farmer determines whether target selling threshold (>= 84,000 đ/kg) is met
      const farmerTargetPrice = 84000.0;
      final shouldSellToday = todayQuote.price >= farmerTargetPrice;
      expect(shouldSellToday, isTrue);
    });
  });
}
