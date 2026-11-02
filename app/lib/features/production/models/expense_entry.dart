class ExpenseEntry {
  const ExpenseEntry({
    required this.id,
    required this.muaVuId,
    required this.giaiDoanSinhTruong,
    required this.hangMucChiPhi,
    required this.soTien,
    required this.ngayGhiNhan,
    this.ghiChu = '',
  });

  final String id;
  final String muaVuId;
  final String giaiDoanSinhTruong;
  final String hangMucChiPhi;
  final double soTien;
  final DateTime ngayGhiNhan;
  final String ghiChu;

  Map<String, dynamic> toRequestJson() => {
        'muaVuId': muaVuId,
        'giaiDoanSinhTruong': giaiDoanSinhTruong,
        'hangMucChiPhi': hangMucChiPhi,
        'soTien': soTien,
        'ngayGhiNhan':
            '${ngayGhiNhan.year.toString().padLeft(4, '0')}-${ngayGhiNhan.month.toString().padLeft(2, '0')}-${ngayGhiNhan.day.toString().padLeft(2, '0')}',
        'ghiChu': ghiChu,
      };
}
