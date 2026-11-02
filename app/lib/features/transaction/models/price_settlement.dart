class PriceSettlement {
  const PriceSettlement({
    required this.id,
    required this.daiLyId,
    required this.muaVuId,
    required this.tenDaiLy,
    required this.khoiLuongChotKg,
    required this.donGiaDaiLyChot,
    required this.tongTienBan,
    this.tienGocCanTru = 0,
    this.tienLaiPhatSinh = 0,
    required this.tienThucLinh,
    required this.ngayChot,
  });

  final String id;
  final String daiLyId;
  final String muaVuId;
  final String tenDaiLy;
  final double khoiLuongChotKg;
  final double donGiaDaiLyChot;
  final double tongTienBan;
  final double tienGocCanTru;
  final double tienLaiPhatSinh;
  final double tienThucLinh;
  final DateTime ngayChot;

  Map<String, dynamic> toRequestJson() => {
        'daiLyId': daiLyId,
        'muaVuId': muaVuId,
        'khoiLuongChotKg': khoiLuongChotKg,
        'donGiaDaiLyChot': donGiaDaiLyChot,
        'tongTienBan': tongTienBan,
        'tienGocCanTru': tienGocCanTru,
        'tienLaiPhatSinh': tienLaiPhatSinh,
        'tienThucLinh': tienThucLinh,
        'ngayChot':
            '${ngayChot.year.toString().padLeft(4, '0')}-${ngayChot.month.toString().padLeft(2, '0')}-${ngayChot.day.toString().padLeft(2, '0')}',
      };
}

