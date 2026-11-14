import 'package:caphe_app/services/api/api_config.dart';
import 'package:caphe_app/services/api/farm_sync_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FarmSnapshotApi defaults', () {
    test('defaultFarmSnapshotApi returns SpringFarmSnapshotApi by default', () {
      final api = defaultFarmSnapshotApi();
      expect(api, isA<SpringFarmSnapshotApi>());
      final springApi = api as SpringFarmSnapshotApi;
      expect(springApi.baseUrl, ApiConfig.baseUrl);
    });
  });
}
