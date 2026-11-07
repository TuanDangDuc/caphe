import 'dart:math';
import '../models/price_settlement.dart';
import '../models/season_settlement_snapshot.dart';
import '../models/weighing_ticket.dart';

class TransactionMockRepository {
  static final List<WeighingTicket> _tickets = [
    WeighingTicket(
      id: 'pc-0248',
      muaVuId: 'mv-001',
      daiLyId: 'dl-001',
      tenDaiLy: 'Đại lý Minh Phát',
      tongSoCanKg: 1300,
      coTruBi: true,
      soLuongBao: 12,
      trongLuongVoBao: 0.5,
      doAmDoDuoc: 18.0,
      doTapDoDuoc: 0.5,
      khoiLuongTinhKg: 1294,
      soKyTruThucTe: 54,
      khoiLuongThucNhanKg: 1240,
      donGiaGiaoDich: 38000,
      thanhTien: 47120000,
      loaiXuLy: 'KY_GUI',
      ngayCan: DateTime(2025, 10, 31),
    ),
    WeighingTicket(
      id: 'pc-0247',
      muaVuId: 'mv-001',
      daiLyId: 'dl-002',
      tenDaiLy: 'Đại lý Cường Thịnh',
      tongSoCanKg: 2800,
      coTruBi: false,
      doAmDoDuoc: 17.5,
      doTapDoDuoc: 0.3,
      khoiLuongTinhKg: 2800,
      soKyTruThucTe: 82,
      khoiLuongThucNhanKg: 2680,
      donGiaGiaoDich: 37500,
      thanhTien: 100500000,
      loaiXuLy: 'BAN_NGAY',
      ngayCan: DateTime(2025, 10, 30),
    ),
  ];

  static final List<PriceSettlement> _settlements = [
    PriceSettlement(
      id: 'cg-0152',
      daiLyId: 'dl-001',
      muaVuId: 'mv-001',
      tenDaiLy: 'Đại lý Minh Phát',
      khoiLuongChotKg: 1100,
      donGiaDaiLyChot: 38500,
      tongTienBan: 42350000,
      tienGocCanTru: 12000000,
      tienLaiPhatSinh: 288000,
      tienThucLinh: 30062000,
      ngayChot: DateTime(2025, 10, 31),
    ),
    PriceSettlement(
      id: 'cg-0151',
      daiLyId: 'dl-002',
      muaVuId: 'mv-001',
      tenDaiLy: 'Đại lý Cường Thịnh',
      khoiLuongChotKg: 740,
      donGiaDaiLyChot: 39000,
      tongTienBan: 28860000,
      tienGocCanTru: 6500000,
      tienLaiPhatSinh: 195000,
      tienThucLinh: 22165000,
      ngayChot: DateTime(2025, 10, 30),
    ),
  ];

  static final List<SeasonSettlementSnapshot> _seasonSettlements = [];

  List<WeighingTicket> getTickets() => List.unmodifiable(_tickets);
  List<PriceSettlement> getSettlements() => List.unmodifiable(_settlements);
  List<SeasonSettlementSnapshot> getSeasonSettlements() =>
      List.unmodifiable(_seasonSettlements);

  SeasonSettlementSnapshot? getLatestSeasonSettlement() =>
      _seasonSettlements.isEmpty ? null : _seasonSettlements.first;

  double totalRealizedRevenue() =>
      _settlements.fold(0.0, (s, x) => s + x.tongTienBan);

  double totalGreenBeanKgSold() => _tickets.fold(
        0.0,
        (s, t) => s + t.khoiLuongThucNhanKg,
      );

  void addTicket(WeighingTicket ticket) => _tickets.insert(0, ticket);
  void addSettlement(PriceSettlement settlement) =>
      _settlements.insert(0, settlement);

  void saveSeasonSettlement(SeasonSettlementSnapshot snapshot) {
    _seasonSettlements.insert(0, snapshot);
  }

  void deleteTicket(String id) => _tickets.removeWhere((t) => t.id == id);
  void deleteSettlement(String id) => _settlements.removeWhere((s) => s.id == id);

  String generateId(String prefix) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(999)}';
}

final transactionRepo = TransactionMockRepository();

