import 'dart:math';
import '../models/dealer.dart';
import '../models/advance_loan.dart';

class PartnerMockRepository {
  static final List<Dealer> _dealers = [
    const Dealer(
      id: 'dl-001',
      tenDaiLy: 'Đại lý Minh Phát',
      soDienThoai: '0903 456 789',
      diaChi: '128 Quốc lộ 14, Buôn Ma Thuột, Đắk Lắk',
      tongTonKhoNguyenKg: 3250,
      trangThaiSo: 'Đang hoạt động',
    ),
    const Dealer(
      id: 'dl-002',
      tenDaiLy: 'Đại lý Cường Thịnh',
      soDienThoai: '0912 345 678',
      diaChi: '45 Nguyễn Tất Thành, Pleiku, Gia Lai',
      tongTonKhoNguyenKg: 1820,
      trangThaiSo: 'Đang hoạt động',
    ),
    const Dealer(
      id: 'dl-003',
      tenDaiLy: 'Đại lý Hùng Cường',
      soDienThoai: '0987 654 321',
      diaChi: '67 Trần Phú, Bảo Lộc, Lâm Đồng',
      tongTonKhoNguyenKg: 0,
      trangThaiSo: 'Tạm ngưng',
    ),
  ];

  static final List<AdvanceLoan> _loans = [
    AdvanceLoan(
      id: 'ung-001',
      daiLyId: 'dl-001',
      tenDaiLy: 'Đại lý Minh Phát',
      loaiUng: 'Tiền mặt',
      soTienGoc: 12000000,
      laiSuatThoaThuan: 1.2,
      ngayUng: DateTime(2025, 9, 5),
      duNoConLai: 12000000,
    ),
    AdvanceLoan(
      id: 'ung-002',
      daiLyId: 'dl-002',
      tenDaiLy: 'Đại lý Cường Thịnh',
      loaiUng: 'Vật tư – Phân bón',
      soTienGoc: 6500000,
      laiSuatThoaThuan: 1.0,
      ngayUng: DateTime(2025, 8, 22),
      duNoConLai: 6500000,
    ),
    AdvanceLoan(
      id: 'ung-003',
      daiLyId: 'dl-001',
      tenDaiLy: 'Đại lý Minh Phát',
      loaiUng: 'Tiền mặt',
      soTienGoc: 5000000,
      laiSuatThoaThuan: 1.5,
      ngayUng: DateTime(2025, 6, 10),
      duNoConLai: 0,
      daTatToan: true,
    ),
  ];

  List<Dealer> getDealers() => List.unmodifiable(_dealers);
  List<AdvanceLoan> getLoans({String? daiLyId}) {
    if (daiLyId == null) return List.unmodifiable(_loans);
    return _loans.where((l) => l.daiLyId == daiLyId).toList();
  }

  double getTotalDebt(String daiLyId) => _loans
      .where((l) => l.daiLyId == daiLyId && !l.daTatToan)
      .fold(0.0, (sum, l) => sum + l.duNoConLai);

  void addDealer(Dealer dealer) => _dealers.insert(0, dealer);
  void addLoan(AdvanceLoan loan) => _loans.insert(0, loan);
  void deleteLoan(String id) => _loans.removeWhere((l) => l.id == id);

  String generateId() =>
      'local-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(9999)}';
}

final partnerRepo = PartnerMockRepository();
