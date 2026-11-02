class CropSeason {
  const CropSeason({
    required this.id,
    required this.tenMuaVu,
    required this.namCanhTac,
    this.tongCaTuoiKg,
    this.tongCaNhanKg,
    this.tyLeHaoHut,
    this.giaVonHoaVon,
    this.loiNhuanRong,
    this.trangThai = 'Đang canh tác',
  });

  final String id;
  final String tenMuaVu;
  final int namCanhTac;
  final double? tongCaTuoiKg;
  final double? tongCaNhanKg;
  final double? tyLeHaoHut;
  final double? giaVonHoaVon;
  final double? loiNhuanRong;
  final String trangThai;

  Map<String, dynamic> toRequestJson(String nongHoId) => {
        'tenMuaVu': tenMuaVu,
        'namCanhTac': namCanhTac,
        'tongCaTuoiKg': tongCaTuoiKg,
        'tongCaNhanKg': tongCaNhanKg,
        'tyLeHaoHut': tyLeHaoHut,
        'giaVonHoaVon': giaVonHoaVon,
        'loiNhuanRong': loiNhuanRong,
        'trangThai': trangThai,
        'nongHoId': nongHoId,
      };
}
