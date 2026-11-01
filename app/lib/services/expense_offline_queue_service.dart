import 'local_storage_store.dart';

enum OfflineSyncStatus {
  pending,
  syncing,
  synced,
  failed,
}

class ExpenseRecordDraft {
  const ExpenseRecordDraft({
    required this.muaVuId,
    required this.giaiDoanSinhTruong,
    required this.hangMucChiPhi,
    required this.soTien,
    required this.ngayGhiNhan,
    this.ghiChu = '',
  });

  final String muaVuId;
  final String giaiDoanSinhTruong;
  final String hangMucChiPhi;
  final double soTien;
  final DateTime ngayGhiNhan;
  final String ghiChu;

  Map<String, dynamic> toRequestJson() => {
        'giaiDoanSinhTruong': giaiDoanSinhTruong,
        'hangMucChiPhi': hangMucChiPhi,
        'soTien': soTien,
        'ngayGhiNhan': _formatIsoDate(ngayGhiNhan),
        'ghiChu': ghiChu,
        'muaVuId': muaVuId,
      };

  static String _formatIsoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class QueuedExpenseItem {
  const QueuedExpenseItem({
    required this.localId,
    required this.draft,
    required this.status,
    required this.createdAt,
    this.syncedServerId,
    this.retryCount = 0,
    this.lastError,
  });

  final String localId;
  final ExpenseRecordDraft draft;
  final OfflineSyncStatus status;
  final DateTime createdAt;
  final String? syncedServerId;
  final int retryCount;
  final String? lastError;

  QueuedExpenseItem copyWith({
    ExpenseRecordDraft? draft,
    OfflineSyncStatus? status,
    String? syncedServerId,
    int? retryCount,
    String? lastError,
    bool clearError = false,
  }) =>
      QueuedExpenseItem(
        localId: localId,
        draft: draft ?? this.draft,
        status: status ?? this.status,
        createdAt: createdAt,
        syncedServerId: syncedServerId ?? this.syncedServerId,
        retryCount: retryCount ?? this.retryCount,
        lastError: clearError ? null : (lastError ?? this.lastError),
      );

  Map<String, dynamic> toJson() => {
        'localId': localId,
        'muaVuId': draft.muaVuId,
        'giaiDoanSinhTruong': draft.giaiDoanSinhTruong,
        'hangMucChiPhi': draft.hangMucChiPhi,
        'soTien': draft.soTien,
        'ngayGhiNhan': draft.ngayGhiNhan.toIso8601String(),
        'ghiChu': draft.ghiChu,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        if (syncedServerId != null) 'syncedServerId': syncedServerId,
        'retryCount': retryCount,
        if (lastError != null) 'lastError': lastError,
      };

  factory QueuedExpenseItem.fromJson(Map<String, dynamic> json) =>
      QueuedExpenseItem(
        localId: json['localId'] as String,
        draft: ExpenseRecordDraft(
          muaVuId: json['muaVuId'] as String,
          giaiDoanSinhTruong: json['giaiDoanSinhTruong'] as String,
          hangMucChiPhi: json['hangMucChiPhi'] as String,
          soTien: (json['soTien'] as num).toDouble(),
          ngayGhiNhan: DateTime.parse(json['ngayGhiNhan'] as String),
          ghiChu: (json['ghiChu'] as String?) ?? '',
        ),
        status: OfflineSyncStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => OfflineSyncStatus.pending,
        ),
        createdAt: DateTime.parse(json['createdAt'] as String),
        syncedServerId: json['syncedServerId']?.toString(),
        retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
        lastError: json['lastError'] as String?,
      );
}

class ExpenseSyncSummary {
  const ExpenseSyncSummary({
    required this.attemptedCount,
    required this.syncedCount,
    required this.failedCount,
    required this.remainingPendingCount,
  });

  final int attemptedCount;
  final int syncedCount;
  final int failedCount;
  final int remainingPendingCount;
}

class ExpenseOfflineQueueService {
  ExpenseOfflineQueueService({LocalStorageStore? store})
      : _store = store ?? MemoryLocalStore();

  static const storageKey = 'offline_queue_nhat_ky_chi_phi_v1';

  final LocalStorageStore _store;
  final List<QueuedExpenseItem> _items = [];
  bool _loaded = false;
  int _counter = 0;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final rawList = await _store.readJsonList(storageKey);
    _items.clear();
    if (rawList != null) {
      _items.addAll(rawList.map(QueuedExpenseItem.fromJson));
    }
    _loaded = true;
  }

  Future<void> _persist() async {
    await _store.writeJson(
      storageKey,
      _items.map((item) => item.toJson()).toList(),
    );
  }

  Future<QueuedExpenseItem> enqueue(
    ExpenseRecordDraft draft, {
    String? customLocalId,
  }) async {
    await _ensureLoaded();
    _counter++;
    final id = customLocalId ??
        'local-nkcp-${DateTime.now().microsecondsSinceEpoch}-$_counter';
    final item = QueuedExpenseItem(
      localId: id,
      draft: draft,
      status: OfflineSyncStatus.pending,
      createdAt: DateTime.now(),
    );
    _items.add(item);
    await _persist();
    return item;
  }

  Future<List<QueuedExpenseItem>> getAllItems() async {
    await _ensureLoaded();
    return List.unmodifiable(_items);
  }

  Future<List<QueuedExpenseItem>> getUnsyncedItems() async {
    await _ensureLoaded();
    return _items
        .where((item) =>
            item.status == OfflineSyncStatus.pending ||
            item.status == OfflineSyncStatus.failed)
        .toList(growable: false);
  }

  Future<QueuedExpenseItem?> updatePendingDraft(
    String localId,
    ExpenseRecordDraft updatedDraft,
  ) async {
    await _ensureLoaded();
    final index = _items.indexWhere((item) => item.localId == localId);
    if (index == -1 || _items[index].status == OfflineSyncStatus.synced) {
      return null;
    }
    final updated = _items[index].copyWith(
      draft: updatedDraft,
      status: OfflineSyncStatus.pending,
      clearError: true,
    );
    _items[index] = updated;
    await _persist();
    return updated;
  }

  Future<bool> removeByLocalId(String localId) async {
    await _ensureLoaded();
    final before = _items.length;
    _items.removeWhere((item) => item.localId == localId);
    final removed = _items.length < before;
    if (removed) await _persist();
    return removed;
  }

  Future<int> purgeSyncedItems() async {
    await _ensureLoaded();
    final before = _items.length;
    _items.removeWhere((item) => item.status == OfflineSyncStatus.synced);
    final purged = before - _items.length;
    if (purged > 0) await _persist();
    return purged;
  }

  Future<ExpenseSyncSummary> syncPending({
    required Future<String?> Function(Map<String, dynamic> requestPayload)
        uploader,
    bool removeAfterSync = false,
  }) async {
    await _ensureLoaded();
    var attempted = 0;
    var synced = 0;
    var failed = 0;

    for (var i = 0; i < _items.length; i++) {
      final current = _items[i];
      if (current.status == OfflineSyncStatus.synced) continue;

      attempted++;
      _items[i] = current.copyWith(
        status: OfflineSyncStatus.syncing,
        clearError: true,
      );

      try {
        final serverId = await uploader(current.draft.toRequestJson());
        synced++;
        _items[i] = current.copyWith(
          status: OfflineSyncStatus.synced,
          syncedServerId: serverId,
          clearError: true,
        );
      } catch (error) {
        failed++;
        _items[i] = current.copyWith(
          status: OfflineSyncStatus.failed,
          retryCount: current.retryCount + 1,
          lastError: error.toString(),
        );
      }
    }

    if (removeAfterSync && synced > 0) {
      _items.removeWhere((item) => item.status == OfflineSyncStatus.synced);
    }

    await _persist();

    final remaining = _items
        .where((item) => item.status != OfflineSyncStatus.synced)
        .length;

    return ExpenseSyncSummary(
      attemptedCount: attempted,
      syncedCount: synced,
      failedCount: failed,
      remainingPendingCount: remaining,
    );
  }
}
