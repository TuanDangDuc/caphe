import '../data/kett_table.dart';
import 'local_storage_store.dart';

class KettBaremEntry {
  const KettBaremEntry({
    this.id,
    required this.doAmNguyen,
    required this.phanLeThapPhan,
    required this.tyLeTruPhanTram,
  });

  final String? id;
  final int doAmNguyen;
  final double phanLeThapPhan;
  final double tyLeTruPhanTram;

  double get moisture => doAmNguyen + phanLeThapPhan;

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'doAmNguyen': doAmNguyen,
        'phanLeThapPhan': phanLeThapPhan,
        'tyLeTruPhanTram': tyLeTruPhanTram,
      };

  factory KettBaremEntry.fromJson(Map<String, dynamic> json) => KettBaremEntry(
        id: json['id']?.toString(),
        doAmNguyen: (json['doAmNguyen'] as num).round(),
        phanLeThapPhan: (json['phanLeThapPhan'] as num).toDouble(),
        tyLeTruPhanTram: (json['tyLeTruPhanTram'] as num).toDouble(),
      );
}

class KettBaremCacheService {
  KettBaremCacheService({LocalStorageStore? store})
      : _store = store ?? MemoryLocalStore() {
    _loadDefaultTableIntoRam();
  }

  static const storageKey = 'cache_bang_barem_kett_v1';

  final LocalStorageStore _store;
  final Map<int, KettBaremEntry> _ramTable = {};

  bool _initialized = false;
  bool get isInitialized => _initialized;

  void _loadDefaultTableIntoRam() {
    _ramTable.clear();
    for (final row in kettIITable.entries) {
      final whole = row.key;
      final values = row.value;
      for (var tenth = 0; tenth < values.length; tenth++) {
        final deduction = values[tenth];
        if (deduction == null) continue;
        final key = whole * 10 + tenth;
        _ramTable[key] = KettBaremEntry(
          doAmNguyen: whole,
          phanLeThapPhan: tenth / 10.0,
          tyLeTruPhanTram: deduction,
        );
      }
    }
  }

  Future<void> initialize({
    Future<List<KettBaremEntry>> Function()? fetchRemote,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cachedList = await _store.readJsonList(storageKey);
      if (cachedList != null && cachedList.isNotEmpty) {
        _applyEntries(cachedList.map(KettBaremEntry.fromJson).toList());
        _initialized = true;
        return;
      }
    }

    if (fetchRemote != null) {
      try {
        final remoteEntries = await fetchRemote();
        if (remoteEntries.isNotEmpty) {
          _applyEntries(remoteEntries);
          await _persistRamToLocal();
          _initialized = true;
          return;
        }
      } catch (_) {}
    }

    await _persistRamToLocal();
    _initialized = true;
  }

  Future<void> saveEntriesToLocal(List<KettBaremEntry> entries) async {
    _applyEntries(entries);
    await _persistRamToLocal();
    _initialized = true;
  }

  void _applyEntries(List<KettBaremEntry> entries) {
    _ramTable.clear();
    for (final entry in entries) {
      final tenth = (entry.phanLeThapPhan * 10).round();
      final key = entry.doAmNguyen * 10 + tenth;
      _ramTable[key] = entry;
    }
  }

  Future<void> _persistRamToLocal() async {
    final payload = getAllEntries().map((e) => e.toJson()).toList();
    await _store.writeJson(storageKey, payload);
  }

  KettBaremEntry? lookupEntry(double moisture) {
    if (!moisture.isFinite || moisture < 15.0 || moisture > 25.0) return null;
    final tenths = (moisture * 10).round();
    return _ramTable[tenths];
  }

  double? lookupDeductionPercent(double moisture) =>
      lookupEntry(moisture)?.tyLeTruPhanTram;

  double? lookupByRowAndColumn(int doAmNguyen, num phanLe) {
    final tenth =
        phanLe < 1 && phanLe > 0 ? (phanLe * 10).round() : phanLe.round();
    if (tenth < 0 || tenth > 9) return null;
    return _ramTable[doAmNguyen * 10 + tenth]?.tyLeTruPhanTram;
  }

  List<KettBaremEntry> getAllEntries() {
    final keys = _ramTable.keys.toList()..sort();
    return [for (final key in keys) _ramTable[key]!];
  }
}
