class WeighingTicket {
  const WeighingTicket({
    required this.id,
    required this.muaVuId,
    required this.daiLyId,
    required this.tenDaiLy,
    required this.tongSoCanKg,
    this.coTruBi = false,
    this.soLuongBao = 0,
    this.trongLuongVoBao = 0,
    required this.doAmDoDuoc,
    this.doTapDoDuoc = 0,
    this.khoiLuongTinhKg = 0,
    this.soKyTruThucTe = 0,
    this.coDuDiTruChuan = false,
    required this.khoiLuongThucNhanKg,
    required this.donGiaGiaoDich,
    required this.thanhTien,
    this.loaiXuLy = 'KY_GUI',
    required this.ngayCan,
  });

  final String id;
  final String muaVuId;
  final String daiLyId;
  final String tenDaiLy;
  final double tongSoCanKg;
  final bool coTruBi;
  final double soLuongBao;
  final double trongLuongVoBao;
  final double doAmDoDuoc;
  final double doTapDoDuoc;
  final double khoiLuongTinhKg;
  final double soKyTruThucTe;
  final bool coDuDiTruChuan;
  final double khoiLuongThucNhanKg;
  final double donGiaGiaoDich;
  final double thanhTien;
  final String loaiXuLy;
  final DateTime ngayCan;

  Map<String, dynamic> toRequestJson() => {
        'muaVuId': muaVuId,
        'daiLyId': daiLyId,
        'tongSoCanKg': tongSoCanKg,
        'coTruBi': coTruBi ? 1.0 : 0.0,
        'soLuongBao': soLuongBao,
        'trongLuongVoBao': trongLuongVoBao,
        'doAmDoDuoc': doAmDoDuoc,
        'doTapDoDuoc': doTapDoDuoc,
        'khoiLuongTinhKg': khoiLuongTinhKg,
        'soKyTruThucTe': soKyTruThucTe,
        'coDuDiTruChuan': coDuDiTruChuan ? 1 : 0,
        'khoiLuongThucNhanKg': khoiLuongThucNhanKg,
        'donGiaGiaoDich': donGiaGiaoDich,
        'thanhTien': thanhTien,
        'loaiXuLy': loaiXuLy,
        'ngayCan':
            '${ngayCan.year.toString().padLeft(4, '0')}-${ngayCan.month.toString().padLeft(2, '0')}-${ngayCan.day.toString().padLeft(2, '0')}',
      };
}

