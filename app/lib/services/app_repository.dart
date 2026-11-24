import 'dart:async';

import '../data/app_store.dart';
import '../features/auth/auth_service.dart';
import 'api/coffee_price_api.dart';
import 'api/farm_sync_api.dart';
import 'local_storage_store.dart';

/// Kho lưu trữ local + đồng bộ máy chủ cho toàn bộ sổ tay nông hộ.
///
/// Luồng khởi động:
/// 1. Đọc snapshot trong máy.
/// 2. Nếu máy chưa có dữ liệu, gọi API máy chủ ngay; máy chủ có thì ghi đè
///    xuống local.
/// 3. Gắn hàm lưu để mọi thay đổi được ghi local và sao lưu lên máy chủ.
class AppRepository {
  AppRepository({
    LocalStorageStore? storage,
    FarmSnapshotApi? snapshotApi,
    CoffeePriceApi? priceApi,
    this.farmId = defaultFarmId,
  })  : storage = storage ?? SecureStorageLocalStore(),
        snapshotApi = snapshotApi ?? defaultFarmSnapshotApi(),
        priceApi = priceApi ?? const BuonMaThuotCoffeePriceApi();

  static const String defaultFarmId = 'nong-ho-minh-hoa';
  static const String snapshotKey = 'caphe.farm.snapshot.v2';
  static const String _legacySnapshotKey = 'caphe.farm.snapshot.v1';

  final LocalStorageStore storage;
  final FarmSnapshotApi snapshotApi;
  final CoffeePriceApi priceApi;
  final String farmId;

  AppStore? _store;
  Timer? _debounce;
  bool _syncing = false;

  AppStore get store => _store!;

  Future<String?> _authenticatedFarmId() async {
    if (farmId != defaultFarmId) return farmId;
    try {
      final nongHoId = await AuthService.getNongHoId();
      if (nongHoId != null && nongHoId.isNotEmpty) return nongHoId;
    } catch (_) {}
    return null;
  }

  Future<String> _resolveFarmId() async =>
      (await _authenticatedFarmId()) ?? farmId;

  bool _isLegacyOrForeignSnapshot(
    Map<String, dynamic> raw,
    String? expectedFarmId,
  ) {
    final snapshotFarmer = raw['farmer']?.toString().trim();
    if (snapshotFarmer == seededFarmerName) return true;

    final expenses = raw['expenses'];
    if (expenses is List) {
      for (final item in expenses) {
        if (item is Map && item['id']?.toString() == 'cp-01') {
          return true;
        }
      }
    }

    final snapshotFarmId = raw['farmId']?.toString().trim();
    if (snapshotFarmId != null &&
        snapshotFarmId.isNotEmpty &&
        expectedFarmId != null &&
        expectedFarmId.isNotEmpty &&
        snapshotFarmId != expectedFarmId) {
      return true;
    }

    return false;
  }

  Future<String?> _readDisplayFarmer() async {
    try {
      return await AuthService.getDisplayFarmerName();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _readDisplayGarden() async {
    try {
      return await AuthService.getDisplayGardenName();
    } catch (_) {
      return null;
    }
  }

  Future<AppStore> load() async {
    activeCoffeePriceApi = priceApi;

    try {
      await storage.remove(_legacySnapshotKey);
    } catch (_) {}

    final authFarmId = await _authenticatedFarmId();

    Map<String, dynamic>? local;
    try {
      local = await storage.readJsonMap(snapshotKey);
    } catch (_) {
      local = null;
    }

    if (local != null && _isLegacyOrForeignSnapshot(local, authFarmId)) {
      local = null;
      try {
        await storage.remove(snapshotKey);
      } catch (_) {}
    }

    AppStore? restored;
    if (local != null && local.isNotEmpty) {
      try {
        restored = AppStore.fromJson(local);
      } catch (_) {
        restored = null;
      }
    }

    final bool loadedFromLocal = restored != null && restored.hasRecords;
    bool loadedFromRemote = false;

    // Máy chưa có bản ghi nào → gọi máy chủ nếu đã đăng nhập; máy chủ có thì cập nhật
    // xuống local luôn.
    if (!loadedFromLocal && authFarmId != null) {
      final remote = await _downloadSafely();
      if (remote != null &&
          remote.isNotEmpty &&
          !_isLegacyOrForeignSnapshot(remote, authFarmId)) {
        try {
          final parsed = AppStore.fromJson(remote);
          if (parsed.hasRecords || parsed.farmer != farmerName) {
            restored = parsed;
            loadedFromRemote = true;
          }
        } catch (_) {
          // Snapshot hỏng: giữ nguyên dữ liệu đang có trên máy.
        }
      }
    }

    final displayFarmer = await _readDisplayFarmer();
    final displayGarden = await _readDisplayGarden();

    final store = restored ??
        AppStore.empty(
          farmerNameInit: displayFarmer,
          gardenNameInit: displayGarden,
        );
    if (restored != null) {
      store.updateFarmerInfo(
        farmerName: store.farmer == farmerName ? displayFarmer : null,
        gardenName: store.garden == gardenName ? displayGarden : null,
      );
    }

    _store = store;
    store.onChanged = () => _schedulePersist(store);
    store.onSyncNow = syncNow;

    if (loadedFromRemote) {
      await _writeLocal(store);
      store.hasPendingSync = false;
      store.backupState = 'Đã đồng bộ với máy chủ';
      store.lastBackupAt = DateTime.now();
    } else if (loadedFromLocal) {
      store.hasPendingSync = true;
      store.backupState = 'Đã tải dữ liệu trên máy';
    } else if (local == null) {
      await _writeLocal(store);
      if (authFarmId != null) {
        await _uploadSafely(store);
      }
    }
    return store;
  }

  /// Đồng bộ hai chiều thủ công: ưu tiên dữ liệu máy chủ khi local trống,
  /// ngược lại đẩy bản đang có lên máy chủ. Không gửi trùng khi đã đồng bộ.
  Future<void> syncNow() async {
    final active = _store;
    if (active == null || _syncing) return;
    _debounce?.cancel();
    if (active.isSynced && active.hasRecords) {
      active.notifySyncStatusChanged();
      return;
    }
    _syncing = true;
    active.isSyncing = true;
    active.backupState = 'Đang đồng bộ...';
    active.notifySyncStatusChanged();
    try {
      final resolvedFarmId = await _resolveFarmId();
      final authFarmId = await _authenticatedFarmId();
      if (!active.hasRecords) {
        final remote = await snapshotApi.download(resolvedFarmId);
        if (remote != null &&
            remote.isNotEmpty &&
            !_isLegacyOrForeignSnapshot(remote, authFarmId)) {
          final parsed = AppStore.fromJson(remote);
          active.replaceWith(parsed);
          _debounce?.cancel();
          await _writeLocal(active);
          active.hasPendingSync = false;
          active.backupState = 'Đã đồng bộ với máy chủ';
        } else {
          await snapshotApi.upload(resolvedFarmId, active.toJson());
          await _writeLocal(active);
          active.hasPendingSync = false;
          active.backupState = 'Đã đồng bộ với máy chủ';
        }
      } else {
        await snapshotApi.upload(resolvedFarmId, active.toJson());
        await _writeLocal(active);
        active.hasPendingSync = false;
        active.backupState = 'Đã đồng bộ với máy chủ';
      }
      active.lastBackupAt = DateTime.now();
    } catch (_) {
      active.hasPendingSync = true;
      active.backupState = 'Không kết nối được máy chủ';
    } finally {
      _syncing = false;
      active.isSyncing = false;
      active.notifySyncStatusChanged();
    }
  }

  Future<Map<String, dynamic>?> _downloadSafely() async {
    try {
      final resolvedFarmId = await _resolveFarmId();
      return await snapshotApi.download(resolvedFarmId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _uploadSafely(AppStore store) async {
    if (_syncing) return;
    _syncing = true;
    store.isSyncing = true;
    store.notifySyncStatusChanged();
    try {
      final resolvedFarmId = await _resolveFarmId();
      await snapshotApi.upload(resolvedFarmId, store.toJson());
      store.hasPendingSync = false;
      store.lastBackupAt = DateTime.now();
      store.backupState = 'Đã đồng bộ với máy chủ';
    } catch (_) {
      store.hasPendingSync = true;
      store.backupState = 'Lưu trên máy · chưa lên máy chủ';
    } finally {
      _syncing = false;
      store.isSyncing = false;
      store.notifySyncStatusChanged();
    }
  }

  void _schedulePersist(AppStore store) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      await _writeLocal(store);
      await _uploadSafely(store);
    });
  }

  Future<void> _writeLocal(AppStore store) async {
    try {
      final payload = Map<String, dynamic>.from(store.toJson());
      final authFarmId = await _authenticatedFarmId();
      if (authFarmId != null) {
        payload['farmId'] = authFarmId;
      }
      await storage.writeJson(snapshotKey, payload);
    } catch (_) {
      // Máy không cho ghi (ví dụ keychain khoá) — app vẫn chạy trong bộ nhớ.
    }
  }
}
