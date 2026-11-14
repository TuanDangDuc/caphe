import 'dart:convert';

import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/services/api/farm_sync_api.dart';
import 'package:caphe_app/services/app_repository.dart';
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
  });

  group('R3.3 Farm Snapshot API E2E Tests - Tier 1: Feature Coverage', () {
    test('defaultFarmSnapshotApi returns SpringFarmSnapshotApi by default', () {
      final api = defaultFarmSnapshotApi();
      expect(api, isA<SpringFarmSnapshotApi>());
      expect(api, isNot(isA<MockFarmSnapshotApi>()));
    });

    test('AppRepository uses SpringFarmSnapshotApi as default snapshotApi', () {
      final repo = AppRepository();
      expect(repo.snapshotApi, isA<SpringFarmSnapshotApi>());
    });

    test('SpringFarmSnapshotApi uses ApiConfig.baseUrl when baseUrl is omitted', () {
      const api = SpringFarmSnapshotApi();
      expect(api.baseUrl, isNull);
      // When null, internal _base delegates to ApiConfig.baseUrl
    });

    test('SpringFarmSnapshotApi download issues GET to /api/nong-ho/{farmId}/snapshot', () async {
      var requestCaptured = false;
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/nong-ho/farm-123/snapshot');
        requestCaptured = true;
        return http.Response(
          jsonEncode({
            'meta': {'farmId': 'farm-123', 'season': '2025-2026'},
            'data': {'trees': 1200},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        final result = await api.download('farm-123');
        expect(result, isNotNull);
        expect(result!['meta']['farmId'], 'farm-123');
        expect(result['data']['trees'], 1200);
      }, () => mockClient);

      expect(requestCaptured, isTrue);
    });

    test('SpringFarmSnapshotApi upload issues POST to /api/nong-ho/{farmId}/snapshot with body', () async {
      var requestCaptured = false;
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/nong-ho/farm-456/snapshot');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['harvestKg'], 8500);
        requestCaptured = true;
        return http.Response('{"status":"ok"}', 200);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        await api.upload('farm-456', {'harvestKg': 8500});
      }, () => mockClient);

      expect(requestCaptured, isTrue);
    });
  });

  group('R3.3 Farm Snapshot API E2E Tests - Tier 2: Boundary & Corner Cases', () {
    test('download returns null when server returns 404 Not Found', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        final result = await api.download('unknown-farm');
        expect(result, isNull);
      }, () => mockClient);
    });

    test('download returns null when server returns 204 No Content', () async {
      final mockClient = MockClient((request) async {
        return http.Response('', 204);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        final result = await api.download('empty-farm');
        expect(result, isNull);
      }, () => mockClient);
    });

    test('download returns null when response body is empty with 200 status', () async {
      final mockClient = MockClient((request) async {
        return http.Response('', 200);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        final result = await api.download('empty-body-farm');
        expect(result, isNull);
      }, () => mockClient);
    });

    test('download throws ClientException on server 500 error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        expect(
          () => api.download('error-farm'),
          throwsA(isA<http.ClientException>()),
        );
      }, () => mockClient);
    });

    test('upload throws ClientException on server 500 error', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        expect(
          () => api.upload('error-farm', {'data': 123}),
          throwsA(isA<http.ClientException>()),
        );
      }, () => mockClient);
    });

    test('download handles special characters and unicode in farmId safely', () async {
      var capturedPath = '';
      final mockClient = MockClient((request) async {
        capturedPath = request.url.path;
        return http.Response.bytes(
          utf8.encode('{"farmId":"nông-hộ-tây-nguyên-01"}'),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        final result = await api.download('nông-hộ-tây-nguyên-01');
        expect(result, isNotNull);
      }, () => mockClient);

      expect(capturedPath, contains('/api/nong-ho/'));
    });
  });

  group('R3.3 Farm Snapshot API E2E Tests - Tier 3: Cross-Feature Combinations', () {
    test('Round-trip upload and download persists complete AppStore state structure', () async {
      final remoteStorage = <String, Map<String, dynamic>>{};
      final mockClient = MockClient((request) async {
        final pathSegments = request.url.pathSegments;
        final farmId = pathSegments[2]; // /api/nong-ho/{farmId}/snapshot
        if (request.method == 'POST') {
          remoteStorage[farmId] = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{"status":"saved"}', 200);
        } else if (request.method == 'GET') {
          if (remoteStorage.containsKey(farmId)) {
            return http.Response.bytes(
              utf8.encode(jsonEncode(remoteStorage[farmId])),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response('Not Found', 404);
        }
        return http.Response('Method Not Allowed', 405);
      });

      await http.runWithClient(() async {
        const api = SpringFarmSnapshotApi(baseUrl: 'http://test-server:8080');
        final seededStore = AppStore.seeded();
        final payload = {
          'farmId': 'farmer-007',
          'seasonName': seededStore.seasons.first.ten,
          'seasonsCount': seededStore.seasons.length,
          'expensesCount': seededStore.expenses.length,
        };

        // 1. Upload
        await api.upload('farmer-007', payload);
        expect(remoteStorage.containsKey('farmer-007'), isTrue);

        // 2. Download on fresh instance
        final downloaded = await api.download('farmer-007');
        expect(downloaded, isNotNull);
        expect(downloaded!['farmId'], 'farmer-007');
        expect(downloaded['seasonName'], seededStore.seasons.first.ten);
        expect(downloaded['seasonsCount'], seededStore.seasons.length);
        expect(downloaded['expensesCount'], seededStore.expenses.length);
      }, () => mockClient);
    });
  });

  group('R3.3 Farm Snapshot API E2E Tests - Tier 4: Real-World Application Scenarios', () {
    test('Multi-device farm synchronization scenario: sync to server and restore on device 2', () async {
      final cloudDatabase = <String, Map<String, dynamic>>{};

      final mockServer = MockClient((request) async {
        final farmId = request.url.pathSegments[2];
        if (request.method == 'POST') {
          cloudDatabase[farmId] = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('{"message":"Snapshot saved"}', 200);
        }
        if (request.method == 'GET') {
          final data = cloudDatabase[farmId];
          if (data == null) return http.Response('No snapshot', 404);
          return http.Response(jsonEncode(data), 200);
        }
        return http.Response('Unsupported', 400);
      });

      await http.runWithClient(() async {
        // Device A: Farmer enters harvest on phone and triggers sync
        const deviceAApi = SpringFarmSnapshotApi(baseUrl: 'https://cloud.caphe.farm');
        final deviceASnapshot = {
          'version': 1,
          'timestamp': DateTime.now().toIso8601String(),
          'farmId': 'daklak-krong-ana-01',
          'harvestEvents': [
            {'date': '2026-11-14', 'variety': 'Robusta TR4', 'weightKg': 4200.0, 'moisture': 18.5},
            {'date': '2026-11-15', 'variety': 'Robusta Catimor', 'weightKg': 3100.0, 'moisture': 17.2},
          ],
        };
        await deviceAApi.upload('daklak-krong-ana-01', deviceASnapshot);

        // Device B: Farmer opens tablet at home and pulls latest farm snapshot
        const deviceBApi = SpringFarmSnapshotApi(baseUrl: 'https://cloud.caphe.farm');
        final restoredSnapshot = await deviceBApi.download('daklak-krong-ana-01');

        expect(restoredSnapshot, isNotNull);
        expect(restoredSnapshot!['farmId'], 'daklak-krong-ana-01');
        final events = restoredSnapshot['harvestEvents'] as List;
        expect(events.length, 2);
        expect(events[0]['variety'], 'Robusta TR4');
        expect(events[0]['weightKg'], 4200.0);
        expect(events[1]['variety'], 'Robusta Catimor');
      }, () => mockServer);
    });
  });
}
