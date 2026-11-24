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

  int get _daysElapsed {
    final now = DateTime.now();
    final start = DateTime(ngayUng.year, ngayUng.month, ngayUng.day);
    final end = DateTime(now.year, now.month, now.day);
    final diff = end.difference(start).inDays;
    return diff > 0 ? diff : 0;
  }

  /// Số tháng từ ngày vay đến hôm nay (30 ngày / tháng)
  int get thangDaVay => (_daysElapsed / 30).floor();

  /// Lãi lũy kế đến hôm nay (đồng nhất với PricingSimulationService: số ngày / 30)
  double get laiLuyKe =>
      _daysElapsed <= 0 || duNoConLai <= 0 || laiSuatThoaThuan <= 0
          ? 0.0
          : duNoConLai * (laiSuatThoaThuan / 100.0) * (_daysElapsed / 30.0);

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
