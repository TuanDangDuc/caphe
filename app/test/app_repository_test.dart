import 'package:caphe_app/services/api/coffee_price_api.dart';
import 'package:caphe_app/services/api/farm_sync_api.dart';
import 'package:caphe_app/services/app_repository.dart';
import 'package:caphe_app/services/local_storage_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRepository default wiring', () {
    test('default repository uses BuonMaThuotCoffeePriceApi and SpringFarmSnapshotApi', () {
      final repo = AppRepository(storage: MemoryLocalStore());
      expect(repo.priceApi, isA<BuonMaThuotCoffeePriceApi>());
      expect(repo.snapshotApi, isA<SpringFarmSnapshotApi>());
    });

    test('load() wires priceApi to activeCoffeePriceApi', () async {
      final repo = AppRepository(storage: MemoryLocalStore());
      await repo.load();
      expect(activeCoffeePriceApi, isA<BuonMaThuotCoffeePriceApi>());
    });
  });
}
