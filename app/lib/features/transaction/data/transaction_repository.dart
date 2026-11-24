import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../services/local_storage_store.dart';
import '../models/closure_source.dart';
import '../models/price_settlement.dart';
import '../models/season_settlement_snapshot.dart';
import '../models/weighing_ticket.dart';
import 'transaction_api.dart';

final _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

bool _isUuid(String id) => _uuidPattern.hasMatch(id);

/// Kho phiếu cân / chốt giá / quyết toán trên máy.
/// Không seed dữ liệu mẫu. Màn hình đọc từ đây sau khi [load].
class TransactionRepository extends ChangeNotifier {
  TransactionRepository({
    LocalStorageStore? store,
    TransactionRemoteApi? remote,
  })  : _store = store ?? DurableLocalStore(),
        _remote = remote;

  static const storageKey = 'caphe.transaction.ledger.v1';

  final LocalStorageStore _store;
  final TransactionRemoteApi? _remote;
  final List<WeighingTicket> _tickets = [];
  final List<PriceSettlement> _settlements = [];
  final List<SeasonSettlementSnapshot> _seasonSettlements = [];
  final Set<String> _deletedTicketIds = {};
  final Set<String> _deletedSettlementIds = {};
  final Set<String> _deletedSeasonIds = {};
  final Map<String, double> _warehouseKg = {};
  bool _syncing = false;

  List<WeighingTicket> getTickets() => List.unmodifiable(_tickets);
  List<PriceSettlement> getSettlements() => List.unmodifiable(_settlements);
  List<SeasonSettlementSnapshot> getSeasonSettlements() =>
      List.unmodifiable(_seasonSettlements);

  SeasonSettlementSnapshot? getLatestSeasonSettlement() =>
      _seasonSettlements.isEmpty ? null : _seasonSettlements.first;

  double totalRealizedRevenue() =>
      _settlements.fold(0.0, (s, x) => s + x.tongTienBan) +
      totalDirectSaleRevenue();

  double totalDirectSaleRevenue() => _tickets
      .where((t) => t.loaiXuLy == 'BAN_NGAY')
      .fold(0.0, (s, t) => s + t.thanhTien);

  bool _matchesSeason(String itemSeasonId, String vuId, bool includeUntagged) {
    if (vuId.isEmpty) return true;
    if (itemSeasonId == vuId) return true;
    return includeUntagged && itemSeasonId.isEmpty;
  }

  double directSaleRevenueFor(String vuId, {bool includeUntagged = false}) =>
      _tickets
          .where(
            (t) =>
                t.loaiXuLy == 'BAN_NGAY' &&
                _matchesSeason(t.muaVuId, vuId, includeUntagged),
          )
          .fold(0.0, (s, t) => s + t.thanhTien);

  double settlementRevenueFor(String vuId, {bool includeUntagged = false}) =>
      _settlements
          .where((x) => _matchesSeason(x.muaVuId, vuId, includeUntagged))
          .fold(0.0, (s, x) => s + x.tongTienBan);

  double realizedRevenueFor(String vuId, {bool includeUntagged = false}) =>
      directSaleRevenueFor(vuId, includeUntagged: includeUntagged) +
      settlementRevenueFor(vuId, includeUntagged: includeUntagged);

  double soldGreenKgFor(String vuId, {bool includeUntagged = false}) {
    final directKg = _tickets
        .where(
          (t) =>
              t.loaiXuLy == 'BAN_NGAY' &&
              _matchesSeason(t.muaVuId, vuId, includeUntagged),
        )
        .fold(0.0, (s, t) => s + t.khoiLuongThucNhanKg);
    final closedKg = _settlements
        .where((x) => _matchesSeason(x.muaVuId, vuId, includeUntagged))
        .fold(0.0, (s, x) => s + x.khoiLuongChotKg);
    return directKg + closedKg;
  }

  double totalGreenBeanKgSold() => _tickets.fold(
        0.0,
        (s, t) => s + t.khoiLuongThucNhanKg,
      );

  double totalClosedKg() =>
      _settlements.fold(0.0, (s, x) => s + x.khoiLuongChotKg);

  double remainingUnsoldKg() {
    final consignedKg = _tickets
        .where((t) => t.loaiXuLy != 'BAN_NGAY')
        .fold(0.0, (s, t) => s + t.khoiLuongThucNhanKg);
    final left = consignedKg - totalClosedKg();
    return left > 0 ? left : 0;
  }

  double totalAccruedInterestOnClosures() =>
      _settlements.fold(0.0, (s, x) => s + x.tienLaiPhatSinh);

  Future<void> clearLocal() async {
    _tickets.clear();
    _settlements.clear();
    _seasonSettlements.clear();
    _deletedTicketIds.clear();
    _deletedSettlementIds.clear();
    _deletedSeasonIds.clear();
    _warehouseKg.clear();
    try {
      await _store.remove(storageKey);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> load() async {
    _tickets.clear();
    _settlements.clear();
    _seasonSettlements.clear();
    _deletedTicketIds.clear();
    _deletedSettlementIds.clear();
    _deletedSeasonIds.clear();
    _warehouseKg.clear();
    try {
      final raw = await _store.readJsonMap(storageKey);
      if (raw == null || raw.isEmpty) {
        notifyListeners();
        return;
      }
      _tickets.addAll(_parseTickets(raw['tickets']));
      _settlements.addAll(_parseSettlements(raw['settlements']));
      _seasonSettlements.addAll(_parseSeasonSettlements(raw['seasonSettlements']));
      _deletedTicketIds.addAll(_parseIdSet(raw['deletedTicketIds']));
      _deletedSettlementIds.addAll(_parseIdSet(raw['deletedSettlementIds']));
      _deletedSeasonIds.addAll(_parseIdSet(raw['deletedSeasonIds']));
      _warehouseKg.addAll(_parseWarehouse(raw['warehouseKg']));
    } catch (_) {
      // File/key hỏng: giữ kho trống, lần lưu sau sẽ ghi đè.
    }
    notifyListeners();
  }

  Future<void> addTicket(WeighingTicket ticket) async {
    _tickets.insert(0, ticket);
    await _persist();
    notifyListeners();
    await syncNow();
  }

  Future<void> updateTicket(WeighingTicket ticket) async {
    final index = _tickets.indexWhere((t) => t.id == ticket.id);
    if (index >= 0) {
      _tickets[index] = ticket;
    } else {
      _tickets.insert(0, ticket);
    }
    await _persist();
    notifyListeners();
    final remote = _remote;
    if (remote != null && _isUuid(ticket.id)) {
      try {
        WeighingTicket linked = ticket;
        try {
          final dealers = await remote.fetchDealers();
          final seasons = await remote.fetchSeasonIds();
          if (dealers.isNotEmpty || seasons.isNotEmpty) {
            linked = _withServerLinks(ticket, dealers, seasons);
          }
        } catch (_) {}
        final saved = await remote.updateTicket(linked);
        final i = _tickets.indexWhere((t) => t.id == ticket.id);
        if (i >= 0) {
          _tickets[i] = saved.copyWith(
            tenDaiLy:
                saved.tenDaiLy.isEmpty ? ticket.tenDaiLy : saved.tenDaiLy,
          );
          await _persist();
          notifyListeners();
        }
        return;
      } catch (error) {
        debugPrint('Không cập nhật được phiếu cân trên server: $error');
      }
    }
    await syncNow();
  }

  void rememberWarehouseStock(String dealerId, double listedKg) {
    if (dealerId.isEmpty) return;
    _warehouseKg.putIfAbsent(dealerId, () => listedKg < 0 ? 0 : listedKg);
  }

  double warehouseRemainingKg(String dealerId) => _warehouseKg[dealerId] ?? 0;

  double ticketAllocatedKg(String ticketId) {
    var sum = 0.0;
    for (final settlement in _settlements) {
      var fromLines = 0.0;
      for (final line in settlement.nguonHang) {
        if (line.isTicket && line.id == ticketId) fromLines += line.kg;
      }
      if (fromLines > 0) {
        sum += fromLines;
        continue;
      }
      if (!settlement.nguonPhieuCanIds.contains(ticketId)) continue;
      final n = settlement.nguonPhieuCanIds.length;
      sum += n <= 1
          ? settlement.khoiLuongChotKg
          : settlement.khoiLuongChotKg / n;
    }
    return sum;
  }

  double ticketRemainingKg(WeighingTicket ticket) {
    if (ticket.loaiXuLy == 'BAN_NGAY') return 0;
    final left = ticket.khoiLuongThucNhanKg - ticketAllocatedKg(ticket.id);
    return left > 0 ? left : 0;
  }

  String? validateClosureSources(List<ClosureSourceLine> lines) {
    if (lines.isEmpty) return 'Chọn ít nhất một nguồn hàng.';
    final seen = <String>{};
    for (final line in lines) {
      final key = '${line.loai}:${line.id}';
      if (!seen.add(key)) return 'Nguồn ${line.ten} bị chọn trùng.';
      if (line.kg <= 0) return 'Kg chốt phải lớn hơn 0 (${line.ten}).';
      if (line.isTicket) {
        WeighingTicket? ticket;
        for (final item in _tickets) {
          if (item.id == line.id) ticket = item;
        }
        if (ticket == null) return 'Không tìm thấy phiếu ${line.ten}.';
        final left = ticketRemainingKg(ticket);
        if (line.kg > left + 0.05) {
          return 'Chốt quá tồn phiếu ${line.ten} (còn ${left.toStringAsFixed(1)} kg).';
        }
      }
      if (line.isWarehouse) {
        final left = warehouseRemainingKg(line.id);
        if (line.kg > left + 0.05) {
          return 'Chốt quá tồn kho ${line.ten} (còn ${left.toStringAsFixed(1)} kg).';
        }
      }
    }
    return null;
  }

  Future<void> addSettlement(PriceSettlement settlement) async {
    final error = validateClosureSources(settlement.nguonHang);
    if (error != null && settlement.nguonHang.isNotEmpty) {
      throw StateError(error);
    }
    _settlements.insert(0, settlement);
    _applyWarehouseDelta(settlement, -1);
    await _persist();
    notifyListeners();
    await syncNow();
  }

  Future<void> saveSeasonSettlement(SeasonSettlementSnapshot snapshot) async {
    _seasonSettlements.insert(0, snapshot);
    await _persist();
    notifyListeners();
    await syncNow();
  }

  Future<void> deleteTicket(String id) async {
    _tickets.removeWhere((t) => t.id == id);
    if (id.isNotEmpty) _deletedTicketIds.add(id);
    await _persist();
    notifyListeners();
    final remote = _remote;
    if (remote == null || id.isEmpty) return;
    try {
      await remote.deleteTicket(id);
    } catch (error) {
      debugPrint('Không xóa được phiếu cân trên server: $error');
    }
  }

  Future<void> deleteSettlement(String id) async {
    PriceSettlement? removed;
    for (final item in _settlements) {
      if (item.id == id) removed = item;
    }
    _settlements.removeWhere((s) => s.id == id);
    if (removed != null) _applyWarehouseDelta(removed, 1);
    if (id.isNotEmpty) _deletedSettlementIds.add(id);
    await _persist();
    notifyListeners();
    final remote = _remote;
    if (remote == null || id.isEmpty) return;
    try {
      await remote.deleteSettlement(id);
    } catch (error) {
      debugPrint('Không xóa được phiếu chốt giá trên server: $error');
    }
  }

  /// Kéo phiếu máy thiếu từ server, rồi đẩy phiếu mới trên máy lên server.
  Future<void> syncNow() async {
    final remote = _remote;
    if (remote == null || _syncing) return;
    _syncing = true;
    try {
      final dealers = await remote.fetchDealers();
      final seasons = await remote.fetchSeasonIds();
      final dealerNames = {
        for (final d in dealers) d.id: d.tenDaiLy,
      };

      final remoteTickets = await remote.fetchTickets(dealerNames);
      final remoteSettlements = await remote.fetchSettlements(dealerNames);
      final remoteSeasons = await remote.fetchSeasonSettlements();

      var changed = false;
      for (final ticket in remoteTickets) {
        if (_deletedTicketIds.contains(ticket.id)) continue;
        final existingIndex = _tickets.indexWhere((t) => t.id == ticket.id);
        if (existingIndex >= 0) {
          final current = _tickets[existingIndex];
          final merged = ticket.copyWith(
            tenDaiLy:
                ticket.tenDaiLy.isEmpty ? current.tenDaiLy : ticket.tenDaiLy,
          );
          if (current.khoiLuongThucNhanKg != merged.khoiLuongThucNhanKg ||
              current.donGiaGiaoDich != merged.donGiaGiaoDich ||
              current.thanhTien != merged.thanhTien ||
              current.loaiXuLy != merged.loaiXuLy) {
            _tickets[existingIndex] = merged;
            changed = true;
          }
          continue;
        }
        _tickets.add(ticket);
        changed = true;
      }
      for (final settlement in remoteSettlements) {
        if (_deletedSettlementIds.contains(settlement.id)) continue;
        if (_settlements.any((s) => s.id == settlement.id)) continue;
        _settlements.add(settlement);
        changed = true;
      }
      for (final season in remoteSeasons) {
        if (_deletedSeasonIds.contains(season.id)) continue;
        if (_seasonSettlements.any((s) => s.id == season.id)) continue;
        _seasonSettlements.add(season);
        changed = true;
      }

      if (seasons.isEmpty) {
        if (changed) {
          await _persist();
          notifyListeners();
        }
        return;
      }

      if (dealers.isNotEmpty) {
        final remoteTicketIds = {for (final t in remoteTickets) t.id};
        for (var i = 0; i < _tickets.length; i++) {
          final local = _tickets[i];
          if (remoteTicketIds.contains(local.id)) continue;
          try {
            final linked = _withServerLinks(local, dealers, seasons);
            final saved = await remote.createTicket(linked);
            _tickets[i] = saved.copyWith(
              tenDaiLy: saved.tenDaiLy.isEmpty ? local.tenDaiLy : saved.tenDaiLy,
            );
            remoteTicketIds.add(saved.id);
            changed = true;
          } catch (error) {
            debugPrint('Không đẩy được phiếu cân lên server: $error');
          }
        }

        final remoteSettlementIds = {for (final s in remoteSettlements) s.id};
        for (var i = 0; i < _settlements.length; i++) {
          final local = _settlements[i];
          if (remoteSettlementIds.contains(local.id)) continue;
          try {
            final linked = _withSettlementLinks(local, dealers, seasons);
            final saved = await remote.createSettlement(linked);
            _settlements[i] = saved.copyWith(
              tenDaiLy: saved.tenDaiLy.isEmpty ? local.tenDaiLy : saved.tenDaiLy,
            );
            remoteSettlementIds.add(saved.id);
            changed = true;
          } catch (error) {
            debugPrint('Không đẩy được phiếu chốt giá lên server: $error');
          }
        }
      }

      final remoteSeasonIds = {for (final s in remoteSeasons) s.id};
      for (var i = 0; i < _seasonSettlements.length; i++) {
        final local = _seasonSettlements[i];
        if (remoteSeasonIds.contains(local.id)) continue;
        try {
          final linked = _withSeasonLinks(local, seasons);
          final saved = await remote.createSeasonSettlement(linked);
          _seasonSettlements[i] = saved.copyWith(
            tenVu: saved.tenVu.isEmpty ? local.tenVu : saved.tenVu,
          );
          remoteSeasonIds.add(saved.id);
          changed = true;
        } catch (error) {
          debugPrint('Không đẩy được quyết toán lên server: $error');
        }
      }

      if (changed) {
        await _persist();
        notifyListeners();
      }
    } catch (error) {
      debugPrint('Đồng bộ phiếu thất bại: $error');
    } finally {
      _syncing = false;
    }
  }

  WeighingTicket _withServerLinks(
    WeighingTicket ticket,
    List<DealerRef> dealers,
    List<String> seasons,
  ) {
    final byName = dealers.where(
      (d) =>
          d.tenDaiLy.toLowerCase() == ticket.tenDaiLy.toLowerCase() &&
          ticket.tenDaiLy.trim().isNotEmpty,
    );
    final daiLyId = _isUuid(ticket.daiLyId)
        ? ticket.daiLyId
        : (byName.isNotEmpty ? byName.first.id : dealers.first.id);
    final muaVuId = _isUuid(ticket.muaVuId) ? ticket.muaVuId : seasons.first;
    return ticket.copyWith(daiLyId: daiLyId, muaVuId: muaVuId);
  }

  PriceSettlement _withSettlementLinks(
    PriceSettlement settlement,
    List<DealerRef> dealers,
    List<String> seasons,
  ) {
    final byName = dealers.where(
      (d) =>
          d.tenDaiLy.toLowerCase() == settlement.tenDaiLy.toLowerCase() &&
          settlement.tenDaiLy.trim().isNotEmpty,
    );
    final daiLyId = _isUuid(settlement.daiLyId)
        ? settlement.daiLyId
        : (byName.isNotEmpty ? byName.first.id : dealers.first.id);
    final muaVuId =
        _isUuid(settlement.muaVuId) ? settlement.muaVuId : seasons.first;
    return settlement.copyWith(daiLyId: daiLyId, muaVuId: muaVuId);
  }

  SeasonSettlementSnapshot _withSeasonLinks(
    SeasonSettlementSnapshot snapshot,
    List<String> seasons,
  ) {
    final muaVuId =
        _isUuid(snapshot.muaVuId) ? snapshot.muaVuId : seasons.first;
    return snapshot.copyWith(muaVuId: muaVuId);
  }

  String generateId(String prefix) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(999)}';

  Future<void> _persist() async {
    try {
      await _store.writeJson(storageKey, {
        'tickets': [for (final t in _tickets) t.toJson()],
        'settlements': [for (final s in _settlements) s.toJson()],
        'seasonSettlements': [for (final q in _seasonSettlements) q.toJson()],
        'deletedTicketIds': _deletedTicketIds.toList(),
        'deletedSettlementIds': _deletedSettlementIds.toList(),
        'deletedSeasonIds': _deletedSeasonIds.toList(),
        'warehouseKg': _warehouseKg,
      });
    } catch (error) {
      debugPrint('Không ghi được phiếu xuống máy: $error');
    }
  }

  List<WeighingTicket> _parseTickets(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => WeighingTicket.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<PriceSettlement> _parseSettlements(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => PriceSettlement.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Set<String> _parseIdSet(dynamic raw) {
    if (raw is! List) return {};
    return {
      for (final item in raw)
        if (item != null && item.toString().isNotEmpty) item.toString(),
    };
  }

  void _applyWarehouseDelta(PriceSettlement settlement, int sign) {
    for (final line in settlement.nguonHang) {
      if (!line.isWarehouse || line.id.isEmpty) continue;
      final current = _warehouseKg[line.id] ?? 0;
      final next = current + sign * line.kg;
      _warehouseKg[line.id] = next > 0 ? next : 0;
    }
    final dealerId = settlement.daiLyId;
    if (dealerId.isEmpty || !_warehouseKg.containsKey(dealerId)) return;
    final ticketKg = settlement.nguonHang
        .where((line) => line.isTicket)
        .fold<double>(0.0, (sum, line) => sum + line.kg);
    if (ticketKg > 0) {
      final current = _warehouseKg[dealerId] ?? 0;
      final next = current + sign * ticketKg;
      _warehouseKg[dealerId] = next > 0 ? next : 0;
    }
  }

  Map<String, double> _parseWarehouse(dynamic raw) {
    if (raw is! Map) return {};
    return {
      for (final entry in raw.entries)
        if (entry.key.toString().isNotEmpty)
          entry.key.toString(): (entry.value is num)
              ? (entry.value as num).toDouble()
              : double.tryParse(entry.value.toString()) ?? 0,
    };
  }

  List<SeasonSettlementSnapshot> _parseSeasonSettlements(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (item) =>
              SeasonSettlementSnapshot.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }
}

final transactionRepo = TransactionRepository(remote: HttpTransactionApi());
