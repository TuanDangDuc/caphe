import 'package:caphe_app/data/app_store.dart';
import 'package:caphe_app/services/api/coffee_price_api.dart';
import 'package:caphe_app/services/api/farm_sync_api.dart';
import 'package:caphe_app/services/app_repository.dart';
import 'package:caphe_app/services/local_storage_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _CountingSnapshotApi implements FarmSnapshotApi {
  int uploadCalls = 0;
  int downloadCalls = 0;
  Map<String, dynamic>? remoteData;

  @override
  Future<Map<String, dynamic>?> download(String farmId) async {
    downloadCalls++;
    return remoteData;
  }

  @override
  Future<void> upload(String farmId, Map<String, dynamic> snapshot) async {
    uploadCalls++;
    remoteData = Map<String, dynamic>.from(snapshot);
  }
}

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

    test('syncNow() marks store synced and skips duplicate uploads until new changes occur', () async {
      final api = _CountingSnapshotApi();
      final repo = AppRepository(
        storage: MemoryLocalStore(),
        snapshotApi: api,
      );
      final store = await repo.load();

      store.addExpense(
        KhoanChi(
          id: 'cp-test-1',
          vuId: store.seasonId,
          khuVuon: store.garden,
          loai: 'Phân bón',
          giaiDoan: store.currentStage,
          ngay: DateTime(2026, 1, 1),
          soLuong: 10,
          donGia: 50000,
        ),
      );
      expect(store.hasPendingSync, isTrue);
      expect(store.isSynced, isFalse);

      await repo.syncNow();
      expect(store.isSynced, isTrue);
      expect(store.hasPendingSync, isFalse);
      expect(api.uploadCalls, 1);

      // Calling syncNow() again with no changes skips redundant upload.
      await repo.syncNow();
      expect(api.uploadCalls, 1);

      // Adding another record marks pending sync again so upload runs.
      store.addExpense(
        KhoanChi(
          id: 'cp-test-2',
          vuId: store.seasonId,
          khuVuon: store.garden,
          loai: 'Phun thuốc',
          giaiDoan: store.currentStage,
          ngay: DateTime(2026, 1, 2),
          soLuong: 2,
          donGia: 120000,
          donVi: 'chai',
        ),
      );
      expect(store.hasPendingSync, isTrue);
      expect(store.isSynced, isFalse);

      await repo.syncNow();
      expect(api.uploadCalls, 2);
      expect(store.isSynced, isTrue);
    });
  });
}
