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
}
