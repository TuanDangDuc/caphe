import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/auth_service.dart';
import '../../../services/api/api_config.dart';
import '../models/price_settlement.dart';
import '../models/season_settlement_snapshot.dart';
import '../models/weighing_ticket.dart';

class DealerRef {
  const DealerRef({required this.id, required this.tenDaiLy});
  final String id;
  final String tenDaiLy;
}

/// API phiếu cân / chốt giá trên Spring Boot.
abstract class TransactionRemoteApi {
  Future<List<DealerRef>> fetchDealers();
  Future<List<String>> fetchSeasonIds();
  Future<List<WeighingTicket>> fetchTickets(Map<String, String> dealerNames);
  Future<List<PriceSettlement>> fetchSettlements(Map<String, String> dealerNames);
  Future<List<SeasonSettlementSnapshot>> fetchSeasonSettlements();
  Future<WeighingTicket> createTicket(WeighingTicket ticket);
  Future<WeighingTicket> updateTicket(WeighingTicket ticket);
  Future<PriceSettlement> createSettlement(PriceSettlement settlement);
  Future<SeasonSettlementSnapshot> createSeasonSettlement(
    SeasonSettlementSnapshot snapshot,
  );
  Future<void> deleteTicket(String id);
  Future<void> deleteSettlement(String id);
  Future<void> deleteSeasonSettlement(String id);
}

class HttpTransactionApi implements TransactionRemoteApi {
  HttpTransactionApi({String? baseUrl}) : _base = baseUrl ?? ApiConfig.baseUrl;

  final String _base;

  String get _ticketsUrl => '$_base/api/phieu-can-tru-dotap';
  String get _settlementsUrl => '$_base/api/phieu-chot-gia';
  String get _seasonUrl => '$_base/api/bang-quyet-toan-vu';

  @override
  Future<List<DealerRef>> fetchDealers() async {
    final rows = await _getList('$_base/api/dai-ly-ky-gui');
    return [
      for (final row in rows)
        DealerRef(
          id: row['id']?.toString() ?? '',
          tenDaiLy: row['tenDaiLy']?.toString() ?? '',
        ),
    ]..removeWhere((d) => d.id.isEmpty);
  }

  @override
  Future<List<String>> fetchSeasonIds() async {
    final rows = await _getList('$_base/api/mua-vu');
    final ids = [
      for (final row in rows) row['id']?.toString() ?? '',
    ].where((id) => id.isNotEmpty).toList();
    if (ids.isNotEmpty) return ids;
    try {
      final nongHoId = await AuthService.getNongHoId();
      if (nongHoId != null && nongHoId.isNotEmpty) {
        final now = DateTime.now();
        final year = now.month >= 8 ? now.year : now.year - 1;
        final created = await _post('$_base/api/mua-vu', {
          'tenMuaVu': 'Vụ $year–${year + 1}',
          'namCanhTac': year,
          'trangThai': 'Đang canh tác',
          'nongHoId': nongHoId,
        });
        final createdId = created['id']?.toString() ?? '';
        if (createdId.isNotEmpty) return [createdId];
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<List<WeighingTicket>> fetchTickets(
    Map<String, String> dealerNames,
  ) async {
    final rows = await _getList(_ticketsUrl);
    return [for (final row in rows) _ticketFrom(row, dealerNames)];
  }

  @override
  Future<List<PriceSettlement>> fetchSettlements(
    Map<String, String> dealerNames,
  ) async {
    final rows = await _getList(_settlementsUrl);
    return [for (final row in rows) _settlementFrom(row, dealerNames)];
  }

  @override
  Future<List<SeasonSettlementSnapshot>> fetchSeasonSettlements() async {
    final rows = await _getList(_seasonUrl);
    return [for (final row in rows) _seasonFrom(row)];
  }

  @override
  Future<WeighingTicket> createTicket(WeighingTicket ticket) async {
    final created = await _post(_ticketsUrl, ticket.toRequestJson());
    return _ticketFrom(created, {ticket.daiLyId: ticket.tenDaiLy});
  }

  @override
  Future<WeighingTicket> updateTicket(WeighingTicket ticket) async {
    final updated =
        await _put('$_ticketsUrl/${ticket.id}', ticket.toRequestJson());
    return _ticketFrom(updated, {ticket.daiLyId: ticket.tenDaiLy});
  }

  @override
  Future<PriceSettlement> createSettlement(PriceSettlement settlement) async {
    final created = await _post(_settlementsUrl, settlement.toRequestJson());
    return _settlementFrom(created, {settlement.daiLyId: settlement.tenDaiLy});
  }

  @override
  Future<SeasonSettlementSnapshot> createSeasonSettlement(
    SeasonSettlementSnapshot snapshot,
  ) async {
    final created = await _post(_seasonUrl, snapshot.toRequestJson());
    return _seasonFrom(created);
  }

  @override
  Future<void> deleteTicket(String id) => _delete('$_ticketsUrl/$id');

  @override
  Future<void> deleteSettlement(String id) => _delete('$_settlementsUrl/$id');

  @override
  Future<void> deleteSeasonSettlement(String id) => _delete('$_seasonUrl/$id');

  Future<List<Map<String, dynamic>>> _getList(String url) async {
    final headers = await AuthService.getAuthHeaders();
    if (!headers.containsKey('Authorization')) return const [];
    final response = await http
        .get(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return const [];
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  Future<Map<String, dynamic>> _put(
    String url,
    Map<String, dynamic> body,
  ) =>
      _sendJson('PUT', url, body);

  Future<Map<String, dynamic>> _post(
    String url,
    Map<String, dynamic> body,
  ) =>
      _sendJson('POST', url, body);

  Future<Map<String, dynamic>> _sendJson(
    String method,
    String url,
    Map<String, dynamic> body,
  ) async {
    final headers = await AuthService.getAuthHeaders();
    if (!headers.containsKey('Authorization')) {
      throw Exception('Chưa đăng nhập.');
    }
    final uri = Uri.parse(url);
    final encoded = jsonEncode(body);
    final response = method == 'PUT'
        ? await http
            .put(uri, headers: headers, body: encoded)
            .timeout(const Duration(seconds: 20))
        : await http
            .post(uri, headers: headers, body: encoded)
            .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Máy chủ trả về ${response.statusCode}.');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    throw Exception('Phản hồi tạo phiếu không hợp lệ.');
  }

  Future<void> _delete(String url) async {
    final headers = await AuthService.getAuthHeaders();
    if (!headers.containsKey('Authorization')) return;
    final response = await http
        .delete(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Máy chủ trả về ${response.statusCode}.');
    }
  }

  WeighingTicket _ticketFrom(
    Map<String, dynamic> json,
    Map<String, String> dealerNames,
  ) {
    final daiLyId = json['daiLyId']?.toString() ?? '';
    return WeighingTicket.fromJson({
      ...json,
      'tenDaiLy': json['tenDaiLy'] ?? dealerNames[daiLyId] ?? '',
      'ngayCan': json['ngayCan'] ?? DateTime.now().toIso8601String(),
      'khoiLuongThucNhanKg': json['khoiLuongThucNhanKg'] ?? 0,
      'tongSoCanKg': json['tongSoCanKg'] ?? 0,
      'doAmDoDuoc': json['doAmDoDuoc'] ?? 0,
      'donGiaGiaoDich': json['donGiaGiaoDich'] ?? 0,
      'thanhTien': json['thanhTien'] ?? 0,
    });
  }

  PriceSettlement _settlementFrom(
    Map<String, dynamic> json,
    Map<String, String> dealerNames,
  ) {
    final daiLyId = json['daiLyId']?.toString() ?? '';
    return PriceSettlement.fromJson({
      ...json,
      'tenDaiLy': json['tenDaiLy'] ?? dealerNames[daiLyId] ?? '',
      'khoiLuongChotKg': json['khoiLuongChotKg'] ?? 0,
      'donGiaDaiLyChot': json['donGiaDaiLyChot'] ?? 0,
      'tongTienBan': json['tongTienBan'] ?? 0,
      'tienThucLinh': json['tienThucLinh'] ?? 0,
      'ngayChot': json['ngayChot'] ?? DateTime.now().toIso8601String(),
    });
  }

  SeasonSettlementSnapshot _seasonFrom(Map<String, dynamic> json) {
    return SeasonSettlementSnapshot.fromJson({
      ...json,
      'report': json['report'] ?? json,
      'calculatedAt': json['calculatedAt'] ?? DateTime.now().toIso8601String(),
      'tenVu': json['tenVu'] ?? '',
      'muaVuId': json['muaVuId'] ?? '',
    });
  }
}

class MemoryTransactionApi implements TransactionRemoteApi {
  MemoryTransactionApi({
    List<WeighingTicket>? tickets,
    List<PriceSettlement>? settlements,
    List<SeasonSettlementSnapshot>? seasonSettlements,
    List<DealerRef>? dealers,
    List<String>? seasonIds,
  })  : tickets = List.of(tickets ?? const []),
        settlements = List.of(settlements ?? const []),
        seasonSettlements = List.of(seasonSettlements ?? const []),
        dealers = List.of(dealers ?? const []),
        seasonIds = List.of(seasonIds ?? const []);

  final List<WeighingTicket> tickets;
  final List<PriceSettlement> settlements;
  final List<SeasonSettlementSnapshot> seasonSettlements;
  final List<DealerRef> dealers;
  final List<String> seasonIds;
  int _seq = 0;

  @override
  Future<List<DealerRef>> fetchDealers() async => List.of(dealers);

  @override
  Future<List<String>> fetchSeasonIds() async => List.of(seasonIds);

  @override
  Future<List<WeighingTicket>> fetchTickets(Map<String, String> dealerNames) async =>
      List.of(tickets);

  @override
  Future<List<PriceSettlement>> fetchSettlements(
    Map<String, String> dealerNames,
  ) async =>
      List.of(settlements);

  @override
  Future<WeighingTicket> createTicket(WeighingTicket ticket) async {
    final saved = ticket.copyWith(id: 'remote-ticket-${_seq++}');
    tickets.add(saved);
    return saved;
  }

  @override
  Future<WeighingTicket> updateTicket(WeighingTicket ticket) async {
    final index = tickets.indexWhere((t) => t.id == ticket.id);
    if (index >= 0) {
      tickets[index] = ticket;
      return ticket;
    }
    tickets.add(ticket);
    return ticket;
  }

  @override
  Future<List<SeasonSettlementSnapshot>> fetchSeasonSettlements() async =>
      List.of(seasonSettlements);

  @override
  Future<PriceSettlement> createSettlement(PriceSettlement settlement) async {
    final saved = settlement.copyWith(id: 'remote-chot-${_seq++}');
    settlements.add(saved);
    return saved;
  }

  @override
  Future<SeasonSettlementSnapshot> createSeasonSettlement(
    SeasonSettlementSnapshot snapshot,
  ) async {
    final saved = snapshot.copyWith(id: 'remote-qt-${_seq++}');
    seasonSettlements.add(saved);
    return saved;
  }

  @override
  Future<void> deleteTicket(String id) async {
    tickets.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> deleteSettlement(String id) async {
    settlements.removeWhere((s) => s.id == id);
  }

  @override
  Future<void> deleteSeasonSettlement(String id) async {
    seasonSettlements.removeWhere((s) => s.id == id);
  }
}
