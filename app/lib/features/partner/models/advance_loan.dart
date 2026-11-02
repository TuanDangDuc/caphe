class AdvanceLoan {
  const AdvanceLoan({
    required this.id,
    required this.daiLyId,
    required this.tenDaiLy,
    required this.loaiUng,
    required this.soTienGoc,
    required this.laiSuatThoaThuan,
    required this.ngayUng,
    required this.duNoConLai,
    this.daTatToan = false,
  });

  final String id;
  final String daiLyId;
  final String tenDaiLy;
  final String loaiUng;
  final double soTienGoc;
  final double laiSuatThoaThuan; // %/tháng
  final DateTime ngayUng;
  final double duNoConLai;
  final bool daTatToan;

  /// Số tháng từ ngày vay đến hôm nay
  int get thangDaVay {
    final now = DateTime.now();
    return (now.year - ngayUng.year) * 12 + (now.month - ngayUng.month);
  }

  /// Lãi lũy kế đến hôm nay (đơn giản)
  double get laiLuyKe => duNoConLai * (laiSuatThoaThuan / 100) * thangDaVay;

  /// Tổng phải trả
  double get tongPhaiTra => duNoConLai + laiLuyKe;

  Map<String, dynamic> toRequestJson() => {
        'daiLyId': daiLyId,
        'loaiUng': loaiUng,
        'soTienGoc': soTienGoc,
        'laiSuatThoaThuan': laiSuatThoaThuan,
        'ngayUng':
            '${ngayUng.year.toString().padLeft(4, '0')}-${ngayUng.month.toString().padLeft(2, '0')}-${ngayUng.day.toString().padLeft(2, '0')}',
        'duNoConLai': duNoConLai,
        'daTatToan': daTatToan,
      };
}
