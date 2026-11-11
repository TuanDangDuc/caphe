/// Một dòng nguồn hàng khi chốt giá: phiếu cân hoặc kho đại lý.
class ClosureSourceLine {
  const ClosureSourceLine({
    required this.loai,
    required this.id,
    required this.ten,
    required this.kg,
  });

  static const phieuCan = 'PHIEU_CAN';
  static const khoDaiLy = 'KHO_DAI_LY';

  final String loai;
  final String id;
  final String ten;
  final double kg;

  bool get isTicket => loai == phieuCan;
  bool get isWarehouse => loai == khoDaiLy;

  Map<String, dynamic> toJson() => {
        'loai': loai,
        'id': id,
        'ten': ten,
        'kg': kg,
      };

  factory ClosureSourceLine.fromJson(Map<String, dynamic> json) =>
      ClosureSourceLine(
        loai: json['loai']?.toString() ?? phieuCan,
        id: json['id']?.toString() ?? '',
        ten: json['ten']?.toString() ?? '',
        kg: _asDouble(json['kg']),
      );
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
