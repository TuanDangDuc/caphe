import 'dart:math';
import '../models/crop_season.dart';
import '../models/expense_entry.dart';

class ProductionMockRepository {
  static final List<CropSeason> _seasons = [
    const CropSeason(
      id: 'mv-001',
      tenMuaVu: 'Mùa vụ 2025–2026',
      namCanhTac: 2025,
      tongCaTuoiKg: 12480,
      tongCaNhanKg: 2780,
      tyLeHaoHut: 4.5,
      giaVonHoaVon: 45000,
      loiNhuanRong: 15000000,
      trangThai: 'Đang thu hoạch',
    ),
    const CropSeason(
      id: 'mv-002',
      tenMuaVu: 'Mùa vụ 2024–2025',
      namCanhTac: 2024,
      tongCaTuoiKg: 9760,
      tongCaNhanKg: 2180,
      tyLeHaoHut: 4.48,
      giaVonHoaVon: 42000,
      loiNhuanRong: 10500000,
      trangThai: 'Đã kết thúc',
    ),
  ];

  static final List<ExpenseEntry> _expenses = [
    ExpenseEntry(
      id: 'cp-001',
      muaVuId: 'mv-001',
      giaiDoanSinhTruong: 'Nuôi trái',
      hangMucChiPhi: 'Phân bón',
      soTien: 8500000,
      ngayGhiNhan: DateTime(2025, 10, 18),
      ghiChu: 'Phân bón đợt 2 – NPK + vi lượng',
    ),
    ExpenseEntry(
      id: 'cp-002',
      muaVuId: 'mv-001',
      giaiDoanSinhTruong: 'Nuôi trái',
      hangMucChiPhi: 'Nhân công',
      soTien: 3200000,
      ngayGhiNhan: DateTime(2025, 10, 12),
      ghiChu: 'Tỉa cành, vệ sinh vườn',
    ),
    ExpenseEntry(
      id: 'cp-003',
      muaVuId: 'mv-001',
      giaiDoanSinhTruong: 'Thu hoạch',
      hangMucChiPhi: 'Thuốc BVTV',
      soTien: 1750000,
      ngayGhiNhan: DateTime(2025, 10, 6),
      ghiChu: 'Phun thuốc phòng nấm trước thu hoạch',
    ),
    ExpenseEntry(
      id: 'cp-004',
      muaVuId: 'mv-001',
      giaiDoanSinhTruong: 'Thu hoạch',
      hangMucChiPhi: 'Nhân công',
      soTien: 12000000,
      ngayGhiNhan: DateTime(2025, 11, 1),
      ghiChu: 'Tiền công hái khoán',
    ),
    ExpenseEntry(
      id: 'cp-005',
      muaVuId: 'mv-002',
      giaiDoanSinhTruong: 'Ra hoa',
      hangMucChiPhi: 'Tưới tiêu',
      soTien: 2400000,
      ngayGhiNhan: DateTime(2024, 2, 15),
      ghiChu: 'Chi phí điện bơm tưới kích thích ra hoa',
    ),
  ];

  List<CropSeason> getSeasons() => List.unmodifiable(_seasons);

  List<ExpenseEntry> getExpenses({String? muaVuId}) {
    if (muaVuId == null) return List.unmodifiable(_expenses);
    return _expenses.where((e) => e.muaVuId == muaVuId).toList();
  }

  void addSeason(CropSeason season) => _seasons.insert(0, season);
  void addExpense(ExpenseEntry entry) => _expenses.insert(0, entry);

  void deleteExpense(String id) => _expenses.removeWhere((e) => e.id == id);

  CropSeason? getSeasonById(String id) {
    for (final s in _seasons) {
      if (s.id == id) return s;
    }
    return null;
  }

  String generateId() => 'local-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(9999)}';
}

final productionRepo = ProductionMockRepository();
