class VirtualConsignment {
  const VirtualConsignment({
    required this.id,
    required this.dealer,
    required this.cropYear,
    required this.weightKg,
    required this.note,
    this.dealerId = '',
    this.muaVuId = '',
    this.donGia = 0,
    this.thanhTien = 0,
    this.tongSoCanKg = 0,
    this.coTruBi = false,
    this.soLuongBao = 0,
    this.trongLuongVoBao = 0,
    this.doAmDoDuoc = 0,
    this.doTapDoDuoc = 0,
    this.soKyTruThucTe = 0,
    this.coDuDiTruChuan = false,
  });

  final String id;
  final String dealer;
  final int cropYear;
  final double weightKg;
  final String note;

  final String dealerId;
  final String muaVuId;
  final double donGia;
  final double thanhTien;
  final double tongSoCanKg;
  final bool coTruBi;
  final double soLuongBao;
  final double trongLuongVoBao;
  final double doAmDoDuoc;
  final double doTapDoDuoc;
  final double soKyTruThucTe;
  final bool coDuDiTruChuan;
}
