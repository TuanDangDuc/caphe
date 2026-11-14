import 'dart:async';


import '../data/app_store.dart';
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
    this.farmId = 'nong-ho-minh-hoa',
  })  : storage = storage ?? SecureStorageLocalStore(),
        snapshotApi = snapshotApi ?? defaultFarmSnapshotApi(),
        priceApi = priceApi ?? const BuonMaThuotCoffeePriceApi();

  static const String snapshotKey = 'caphe.farm.snapshot.v1';

  final LocalStorageStore storage;
  final FarmSnapshotApi snapshotApi;
  final CoffeePriceApi priceApi;
  final String farmId;

  AppStore? _store;
  Timer? _debounce;
  bool _syncing = false;

  AppStore get store => _store!;

  Future<AppStore> load() async {
    activeCoffeePriceApi = priceApi;

    Map<String, dynamic>? local;
    try {
      local = await storage.readJsonMap(snapshotKey);
    } catch (_) {
      local = null;
    }

    AppStore? restored;
    if (local != null && local.isNotEmpty) {
      try {
        restored = AppStore.fromJson(local);
      } catch (_) {
        restored = null;
      }
    }

    // Máy chưa có bản ghi nào → gọi máy chủ ngay; máy chủ có thì cập nhật
    // xuống local luôn.
    if (restored == null || !restored.hasRecords) {
      final remote = await _downloadSafely();
      if (remote != null && remote.isNotEmpty) {
        try {
          final parsed = AppStore.fromJson(remote);
          if (parsed.hasRecords) restored = parsed;
        } catch (_) {
          // Snapshot hỏng: giữ nguyên dữ liệu đang có trên máy.
        }
      }
    }

    final store = restored ?? AppStore.empty();
    _store = store;
    store.onChanged = () => _schedulePersist(store);
    store.onSyncNow = syncNow;

    if (restored != null) {
      store.backupState = 'Đã khôi phục từ máy chủ';
      store.lastBackupAt = DateTime.now();
    } else if (local == null) {
      // Lần chạy đầu: ghi ngay xuống local để lần sau không mất dữ liệu.
      await _writeLocal(store);
      await _uploadSafely(store);
    }
    return store;
  }

  /// Đồng bộ hai chiều thủ công: ưu tiên dữ liệu máy chủ khi local trống,
  /// ngược lại đẩy bản đang có lên máy chủ.
  Future<void> syncNow() async {
    final active = _store;
    if (active == null || _syncing) return;
    _syncing = true;
    active.backupState = 'Đang đồng bộ...';
    active.notifyListeners();
    try {
      if (!active.hasData) {
        final remote = await snapshotApi.download(farmId);
        if (remote != null && remote.isNotEmpty) {
          final parsed = AppStore.fromJson(remote);
          active.replaceWith(parsed);
          await _writeLocal(active);
          active.backupState = 'Đã tải dữ liệu từ máy chủ';
        } else {
          active.backupState = 'Máy chủ chưa có dữ liệu';
        }
      } else {
        await snapshotApi.upload(farmId, active.toJson());
        await _writeLocal(active);
        active.backupState = 'Đã sao lưu lên máy chủ';
      }
      active.lastBackupAt = DateTime.now();
    } catch (_) {
      active.backupState = 'Không kết nối được máy chủ';
    } finally {
      _syncing = false;
      active.notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> _downloadSafely() async {
    try {
      return await snapshotApi.download(farmId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _uploadSafely(AppStore store) async {
    try {
      await snapshotApi.upload(farmId, store.toJson());
      store.lastBackupAt = DateTime.now();
      store.backupState = 'Đã sao lưu lên máy chủ';
    } catch (_) {
      store.backupState = 'Lưu trên máy · chưa lên máy chủ';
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
      await storage.writeJson(snapshotKey, store.toJson());
    } catch (_) {
      // Máy không cho ghi (ví dụ keychain khoá) — app vẫn chạy trong bộ nhớ.
    }
  }
}
