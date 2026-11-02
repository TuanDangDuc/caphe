class Dealer {
  const Dealer({
    required this.id,
    required this.tenDaiLy,
    required this.soDienThoai,
    this.diaChi = '',
    this.tongTonKhoNguyenKg = 0.0,
    this.trangThaiSo = 'Đang hoạt động',
  });

  final String id;
  final String tenDaiLy;
  final String soDienThoai;
  final String diaChi;
  final double tongTonKhoNguyenKg;
  final String trangThaiSo;

  Map<String, dynamic> toRequestJson(String nongHoId) => {
        'tenDaiLy': tenDaiLy,
        'soDienThoai': soDienThoai,
        'tongTonKhoNguyenKg': tongTonKhoNguyenKg,
        'trangThaiSo': trangThaiSo,
        'nongHoId': nongHoId,
      };
}
