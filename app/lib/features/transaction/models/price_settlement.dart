import 'closure_source.dart';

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
    this.nguonPhieuCanIds = const [],
    this.nguonHang = const [],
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
  /// Phiếu cân được chọn khi chốt (nhiều nguồn).
  final List<String> nguonPhieuCanIds;
  final List<ClosureSourceLine> nguonHang;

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

  Map<String, dynamic> toJson() => {
        'id': id,
        'daiLyId': daiLyId,
        'muaVuId': muaVuId,
        'tenDaiLy': tenDaiLy,
        'khoiLuongChotKg': khoiLuongChotKg,
        'donGiaDaiLyChot': donGiaDaiLyChot,
        'tongTienBan': tongTienBan,
        'tienGocCanTru': tienGocCanTru,
        'tienLaiPhatSinh': tienLaiPhatSinh,
        'tienThucLinh': tienThucLinh,
        'ngayChot': ngayChot.toIso8601String(),
        'nguonPhieuCanIds': nguonPhieuCanIds,
        'nguonHang': [for (final n in nguonHang) n.toJson()],
      };

  factory PriceSettlement.fromJson(Map<String, dynamic> json) => PriceSettlement(
        id: json['id']?.toString() ?? '',
        daiLyId: json['daiLyId']?.toString() ?? '',
        muaVuId: json['muaVuId']?.toString() ?? '',
        tenDaiLy: json['tenDaiLy']?.toString() ?? '',
        khoiLuongChotKg: _asDouble(json['khoiLuongChotKg']),
        donGiaDaiLyChot: _asDouble(json['donGiaDaiLyChot']),
        tongTienBan: _asDouble(json['tongTienBan']),
        tienGocCanTru: _asDouble(json['tienGocCanTru']),
        tienLaiPhatSinh: _asDouble(json['tienLaiPhatSinh']),
        tienThucLinh: _asDouble(json['tienThucLinh']),
        ngayChot: DateTime.tryParse(json['ngayChot']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        nguonPhieuCanIds: _asIdList(json['nguonPhieuCanIds']),
        nguonHang: _asSources(json['nguonHang'], json['nguonPhieuCanIds']),
      );

  PriceSettlement copyWith({
    String? id,
    String? daiLyId,
    String? muaVuId,
    String? tenDaiLy,
    List<String>? nguonPhieuCanIds,
    List<ClosureSourceLine>? nguonHang,
  }) =>
      PriceSettlement(
        id: id ?? this.id,
        daiLyId: daiLyId ?? this.daiLyId,
        muaVuId: muaVuId ?? this.muaVuId,
        tenDaiLy: tenDaiLy ?? this.tenDaiLy,
        khoiLuongChotKg: khoiLuongChotKg,
        donGiaDaiLyChot: donGiaDaiLyChot,
        tongTienBan: tongTienBan,
        tienGocCanTru: tienGocCanTru,
        tienLaiPhatSinh: tienLaiPhatSinh,
        tienThucLinh: tienThucLinh,
        ngayChot: ngayChot,
        nguonPhieuCanIds: nguonPhieuCanIds ?? this.nguonPhieuCanIds,
        nguonHang: nguonHang ?? this.nguonHang,
      );
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

List<String> _asIdList(dynamic raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item != null && item.toString().isNotEmpty) item.toString(),
  ];
}

List<ClosureSourceLine> _asSources(dynamic raw, dynamic legacyIds) {
  if (raw is List) {
    return [
      for (final item in raw)
        if (item is Map)
          ClosureSourceLine.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
  return [
    for (final id in _asIdList(legacyIds))
      ClosureSourceLine(
        loai: ClosureSourceLine.phieuCan,
        id: id,
        ten: id,
        kg: 0,
      ),
  ];
}

