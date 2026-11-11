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
        'soKyTruChuanBao': soKyTruThucTe,
        'soKyTruThucTe': soKyTruThucTe,
        'coDuDiTruChuan': coDuDiTruChuan ? 1 : 0,
        'khoiLuongThucNhanKg': khoiLuongThucNhanKg,
        'donGiaGiaoDich': donGiaGiaoDich,
        'thanhTien': thanhTien,
        'loaiXuLy': loaiXuLy,
        'ngayCan':
            '${ngayCan.year.toString().padLeft(4, '0')}-${ngayCan.month.toString().padLeft(2, '0')}-${ngayCan.day.toString().padLeft(2, '0')}',
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'muaVuId': muaVuId,
        'daiLyId': daiLyId,
        'tenDaiLy': tenDaiLy,
        'tongSoCanKg': tongSoCanKg,
        'coTruBi': coTruBi,
        'soLuongBao': soLuongBao,
        'trongLuongVoBao': trongLuongVoBao,
        'doAmDoDuoc': doAmDoDuoc,
        'doTapDoDuoc': doTapDoDuoc,
        'khoiLuongTinhKg': khoiLuongTinhKg,
        'soKyTruThucTe': soKyTruThucTe,
        'coDuDiTruChuan': coDuDiTruChuan,
        'khoiLuongThucNhanKg': khoiLuongThucNhanKg,
        'donGiaGiaoDich': donGiaGiaoDich,
        'thanhTien': thanhTien,
        'loaiXuLy': loaiXuLy,
        'ngayCan': ngayCan.toIso8601String(),
      };

  factory WeighingTicket.fromJson(Map<String, dynamic> json) => WeighingTicket(
        id: json['id']?.toString() ?? '',
        muaVuId: json['muaVuId']?.toString() ?? '',
        daiLyId: json['daiLyId']?.toString() ?? '',
        tenDaiLy: json['tenDaiLy']?.toString() ?? '',
        tongSoCanKg: _asDouble(json['tongSoCanKg']),
        coTruBi: json['coTruBi'] == true || json['coTruBi'] == 1,
        soLuongBao: _asDouble(json['soLuongBao']),
        trongLuongVoBao: _asDouble(json['trongLuongVoBao']),
        doAmDoDuoc: _asDouble(json['doAmDoDuoc']),
        doTapDoDuoc: _asDouble(json['doTapDoDuoc']),
        khoiLuongTinhKg: _asDouble(json['khoiLuongTinhKg']),
        soKyTruThucTe: _asDouble(json['soKyTruThucTe']),
        coDuDiTruChuan:
            json['coDuDiTruChuan'] == true || json['coDuDiTruChuan'] == 1,
        khoiLuongThucNhanKg: _asDouble(json['khoiLuongThucNhanKg']),
        donGiaGiaoDich: _asDouble(json['donGiaGiaoDich']),
        thanhTien: _asDouble(json['thanhTien']),
        loaiXuLy: json['loaiXuLy']?.toString() ?? 'KY_GUI',
        ngayCan: DateTime.tryParse(json['ngayCan']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  WeighingTicket copyWith({
    String? id,
    String? muaVuId,
    String? daiLyId,
    String? tenDaiLy,
    double? tongSoCanKg,
    bool? coTruBi,
    double? soLuongBao,
    double? trongLuongVoBao,
    double? doAmDoDuoc,
    double? doTapDoDuoc,
    double? khoiLuongTinhKg,
    double? soKyTruThucTe,
    bool? coDuDiTruChuan,
    double? khoiLuongThucNhanKg,
    double? donGiaGiaoDich,
    double? thanhTien,
    String? loaiXuLy,
    DateTime? ngayCan,
  }) =>
      WeighingTicket(
        id: id ?? this.id,
        muaVuId: muaVuId ?? this.muaVuId,
        daiLyId: daiLyId ?? this.daiLyId,
        tenDaiLy: tenDaiLy ?? this.tenDaiLy,
        tongSoCanKg: tongSoCanKg ?? this.tongSoCanKg,
        coTruBi: coTruBi ?? this.coTruBi,
        soLuongBao: soLuongBao ?? this.soLuongBao,
        trongLuongVoBao: trongLuongVoBao ?? this.trongLuongVoBao,
        doAmDoDuoc: doAmDoDuoc ?? this.doAmDoDuoc,
        doTapDoDuoc: doTapDoDuoc ?? this.doTapDoDuoc,
        khoiLuongTinhKg: khoiLuongTinhKg ?? this.khoiLuongTinhKg,
        soKyTruThucTe: soKyTruThucTe ?? this.soKyTruThucTe,
        coDuDiTruChuan: coDuDiTruChuan ?? this.coDuDiTruChuan,
        khoiLuongThucNhanKg: khoiLuongThucNhanKg ?? this.khoiLuongThucNhanKg,
        donGiaGiaoDich: donGiaGiaoDich ?? this.donGiaGiaoDich,
        thanhTien: thanhTien ?? this.thanhTien,
        loaiXuLy: loaiXuLy ?? this.loaiXuLy,
        ngayCan: ngayCan ?? this.ngayCan,
      );
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

