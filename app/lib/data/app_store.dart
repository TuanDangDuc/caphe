import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../features/transaction/data/transaction_repository.dart';

const gardenName = 'Khu vườn của tôi';
const farmerName = 'Chủ nông hộ';
const seededGardenName = 'Vườn Minh Hòa';
const seededFarmerName = 'Hà Hoa';

final List<String> expenseCategories = <String>[
  'Phân bón',
  'Phun thuốc',
  'Tưới nước',
  'Nhân công',
  'Thuê đất',
  'Đóng gói',
  'Vận chuyển',
  'Sửa chữa',
  'Vật tư khác',
];

const growthStages = <String>[
  'Tưới nước',
  'Ra bông',
  'Bón phân lần 1',
  'Ra trái non',
  'Bón phân lần 2',
  'Nuôi trái già',
  'Bón phân lần cuối',
  'Thu hoạch',
  'Tỉa cành',
];

const harvestTypes = <String>['Hái chọn', 'Hái tuốt', 'Thu gom'];

class VuMua {
  const VuMua({
    required this.id,
    required this.ten,
    required this.nam,
    required this.batDau,
    required this.ketThuc,
    required this.khuVuon,
    required this.dienTichHa,
    required this.trangThai,
    this.mucTieuTuoiKg = 14000,
  });

  final String id;
  final String ten;
  final int nam;
  final DateTime batDau;
  final DateTime ketThuc;
  final String khuVuon;
  final double dienTichHa;
  final String trangThai;
  final double mucTieuTuoiKg;

  String get nhan => '$nam–${nam + 1}';
  bool get dangThuHoach => trangThai == 'Đang thu hoạch';
  bool get daKhep => trangThai == 'Đã khép';

  VuMua copyWith({
    String? khuVuon,
    String? trangThai,
    double? dienTichHa,
    double? mucTieuTuoiKg,
  }) =>
      VuMua(
        id: id,
        ten: ten,
        nam: nam,
        batDau: batDau,
        ketThuc: ketThuc,
        khuVuon: khuVuon ?? this.khuVuon,
        dienTichHa: dienTichHa ?? this.dienTichHa,
        trangThai: trangThai ?? this.trangThai,
        mucTieuTuoiKg: mucTieuTuoiKg ?? this.mucTieuTuoiKg,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'ten': ten,
        'nam': nam,
        'batDau': batDau.toIso8601String(),
        'ketThuc': ketThuc.toIso8601String(),
        'khuVuon': khuVuon,
        'dienTichHa': dienTichHa,
        'trangThai': trangThai,
        'mucTieuTuoiKg': mucTieuTuoiKg,
      };

  static VuMua fromJson(Map<String, dynamic> json) => VuMua(
        id: _toText(json['id'], 'vu-${json.hashCode}'),
        ten: _toText(json['ten'], 'Mùa vụ'),
        nam: _toInt(json['nam'], DateTime.now().year),
        batDau: _toDate(json['batDau']),
        ketThuc: _toDate(json['ketThuc']),
        khuVuon: _toText(json['khuVuon'], gardenName),
        dienTichHa: _toDouble(json['dienTichHa']),
        trangThai: _toText(json['trangThai'], 'Đang canh tác'),
        mucTieuTuoiKg: _toDouble(json['mucTieuTuoiKg']),
      );
}

class KhoanChi {
  const KhoanChi({
    required this.id,
    required this.vuId,
    required this.khuVuon,
    required this.loai,
    required this.giaiDoan,
    required this.ngay,
    required this.soLuong,
    required this.donGia,
    this.donVi = 'kg',
    this.ghiChu = '',
  });

  final String id;
  final String vuId;
  final String khuVuon;
  final String loai;
  final String giaiDoan;
  final DateTime ngay;
  final double soLuong;
  final double donGia;
  final String donVi;
  final String ghiChu;

  double get soTien => soLuong * donGia;

  KhoanChi copyWith({
    String? khuVuon,
    String? loai,
    String? giaiDoan,
    DateTime? ngay,
    double? soLuong,
    double? donGia,
    String? donVi,
    String? ghiChu,
  }) =>
      KhoanChi(
        id: id,
        vuId: vuId,
        khuVuon: khuVuon ?? this.khuVuon,
        loai: loai ?? this.loai,
        giaiDoan: giaiDoan ?? this.giaiDoan,
        ngay: ngay ?? this.ngay,
        soLuong: soLuong ?? this.soLuong,
        donGia: donGia ?? this.donGia,
        donVi: donVi ?? this.donVi,
        ghiChu: ghiChu ?? this.ghiChu,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'vuId': vuId,
        'khuVuon': khuVuon,
        'loai': loai,
        'giaiDoan': giaiDoan,
        'ngay': ngay.toIso8601String(),
        'soLuong': soLuong,
        'donGia': donGia,
        'donVi': donVi,
        'ghiChu': ghiChu,
      };

  static KhoanChi fromJson(Map<String, dynamic> json) => KhoanChi(
        id: _toText(json['id'], 'chi-${json.hashCode}'),
        vuId: _toText(json['vuId'], ''),
        khuVuon: _toText(json['khuVuon'], gardenName),
        loai: _toText(json['loai'], 'Vật tư khác'),
        giaiDoan: _toText(json['giaiDoan'], growthStages.first),
        ngay: _toDate(json['ngay']),
        soLuong: _toDouble(json['soLuong']),
        donGia: _toDouble(json['donGia']),
        donVi: _toText(json['donVi'], 'kg'),
        ghiChu: _toText(json['ghiChu'], ''),
      );
}

class DotThuHoach {
  const DotThuHoach({
    required this.id,
    required this.vuId,
    required this.khuVuon,
    required this.ngay,
    required this.khoiLuongTuoiKg,
    required this.donGia,
    required this.khoiLuongNhanKg,
    this.loai = 'Hái chọn',
    this.doAm = 24,
    this.ghiChu = '',
    this.daPhoi = false,
  });

  final String id;
  final String vuId;
  final String khuVuon;
  final DateTime ngay;
  final double khoiLuongTuoiKg;
  final double donGia;
  final double khoiLuongNhanKg;
  final String loai;
  final double doAm;
  final String ghiChu;
  final bool daPhoi;

  double get thanhTien => khoiLuongTuoiKg * donGia;

  DotThuHoach copyWith({bool? daPhoi}) => DotThuHoach(
        id: id,
        vuId: vuId,
        khuVuon: khuVuon,
        ngay: ngay,
        khoiLuongTuoiKg: khoiLuongTuoiKg,
        donGia: donGia,
        khoiLuongNhanKg: khoiLuongNhanKg,
        loai: loai,
        doAm: doAm,
        ghiChu: ghiChu,
        daPhoi: daPhoi ?? this.daPhoi,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'vuId': vuId,
        'khuVuon': khuVuon,
        'ngay': ngay.toIso8601String(),
        'khoiLuongTuoiKg': khoiLuongTuoiKg,
        'donGia': donGia,
        'khoiLuongNhanKg': khoiLuongNhanKg,
        'loai': loai,
        'doAm': doAm,
        'ghiChu': ghiChu,
        'daPhoi': daPhoi,
      };

  static DotThuHoach fromJson(Map<String, dynamic> json) => DotThuHoach(
        id: _toText(json['id'], 'th-${json.hashCode}'),
        vuId: _toText(json['vuId'], ''),
        khuVuon: _toText(json['khuVuon'], gardenName),
        ngay: _toDate(json['ngay']),
        khoiLuongTuoiKg: _toDouble(json['khoiLuongTuoiKg']),
        donGia: _toDouble(json['donGia']),
        khoiLuongNhanKg: _toDouble(json['khoiLuongNhanKg']),
        loai: _toText(json['loai'], harvestTypes.first),
        doAm: _toDouble(json['doAm'], 24),
        ghiChu: _toText(json['ghiChu'], ''),
        daPhoi: json['daPhoi'] == true,
      );
}

class BangGia {
  const BangGia({
    required this.ten,
    required this.gia,
    required this.thayDoi,
    required this.vung,
    required this.capNhat,
    this.muaVao,
    this.banRa,
    this.nhom = 'Cà nhân',
  });

  final String ten;
  final double gia;
  final double thayDoi;
  final String vung;
  final DateTime capNhat;
  final double? muaVao;
  final double? banRa;
  final String nhom;

  Map<String, dynamic> toJson() => {
        'ten': ten,
        'gia': gia,
        'thayDoi': thayDoi,
        'vung': vung,
        'capNhat': capNhat.toIso8601String(),
        'muaVao': muaVao,
        'banRa': banRa,
        'nhom': nhom,
      };

  static BangGia fromJson(Map<String, dynamic> json) => BangGia(
        ten: _toText(json['ten'], 'Cà phê nhân xô'),
        gia: _toDouble(json['gia']),
        thayDoi: _toDouble(json['thayDoi']),
        vung: _toText(json['vung'], 'Đắk Lắk'),
        capNhat: _toDate(json['capNhat']),
        muaVao: json['muaVao'] == null ? null : _toDouble(json['muaVao']),
        banRa: json['banRa'] == null ? null : _toDouble(json['banRa']),
        nhom: _toText(json['nhom'], 'Cà nhân'),
      );
}

class AppStore extends ChangeNotifier {
  AppStore._({
    required this.seasons,
    required this.expenses,
    required this.harvests,
    required this.prices,
    required String seasonId,
    String? farmerNameInit,
    String? gardenNameInit,
  })  : _seasonId = seasonId,
        _farmerName = farmerNameInit ?? farmerName,
        _gardenName = gardenNameInit ?? gardenName;

  /// Sổ trống cho lần chạy đầu: chỉ có mùa hiện tại, mọi số liệu bằng 0.
  /// Dữ liệu sẽ được đồng bộ từ máy chủ nếu máy chủ đã có sẵn.
  factory AppStore.empty({
    String? farmerNameInit,
    String? gardenNameInit,
  }) {
    final now = DateTime.now();
    final year = now.month >= 8 ? now.year : now.year - 1;
    final cleanFarmer =
        (farmerNameInit != null && farmerNameInit.trim().isNotEmpty)
            ? farmerNameInit.trim()
            : farmerName;
    final cleanGarden =
        (gardenNameInit != null && gardenNameInit.trim().isNotEmpty)
            ? gardenNameInit.trim()
            : gardenName;
    final season = VuMua(
      id: 'mv-$year',
      ten: 'Vụ $year–${year + 1}',
      nam: year,
      batDau: DateTime(year, 7, 25),
      ketThuc: DateTime(year + 1, 7, 24),
      khuVuon: cleanGarden,
      dienTichHa: 1,
      trangThai: 'Đang canh tác',
      mucTieuTuoiKg: 0,
    );
    return AppStore._(
      seasons: <VuMua>[season],
      expenses: <KhoanChi>[],
      harvests: <DotThuHoach>[],
      prices: <BangGia>[],
      seasonId: season.id,
      farmerNameInit: cleanFarmer,
      gardenNameInit: cleanGarden,
    );
  }

  factory AppStore.seeded() {
    final seasons = <VuMua>[
      VuMua(
        id: 'mv-2526',
        ten: 'Vụ 2025–2026',
        nam: 2025,
        batDau: DateTime(2025, 7, 25),
        ketThuc: DateTime(2026, 7, 24),
        khuVuon: seededGardenName,
        dienTichHa: 2.5,
        trangThai: 'Đang thu hoạch',
      ),
      VuMua(
        id: 'mv-2425',
        ten: 'Vụ 2024–2025',
        nam: 2024,
        batDau: DateTime(2024, 7, 25),
        ketThuc: DateTime(2025, 7, 24),
        khuVuon: seededGardenName,
        dienTichHa: 2.5,
        trangThai: 'Đã khép',
        mucTieuTuoiKg: 13000,
      ),
      VuMua(
        id: 'mv-2324',
        ten: 'Vụ 2023–2024',
        nam: 2023,
        batDau: DateTime(2023, 7, 25),
        ketThuc: DateTime(2024, 7, 24),
        khuVuon: seededGardenName,
        dienTichHa: 2.2,
        trangThai: 'Đã khép',
        mucTieuTuoiKg: 11200,
      ),
    ];

    final expenses = <KhoanChi>[
      KhoanChi(
        id: 'cp-01',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Phân bón',
        giaiDoan: 'Nuôi trái già',
        ngay: DateTime(2025, 10, 18),
        soLuong: 800,
        donGia: 28000,
        ghiChu: 'NPK + vi lượng đợt 2',
      ),
      KhoanChi(
        id: 'cp-02',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Phân bón',
        giaiDoan: 'Ra bông',
        ngay: DateTime(2025, 6, 2),
        soLuong: 300,
        donGia: 32000,
        ghiChu: 'Phân kích rễ đầu mùa',
      ),
      KhoanChi(
        id: 'cp-03',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Phun thuốc',
        giaiDoan: 'Nuôi trái già',
        ngay: DateTime(2025, 9, 5),
        soLuong: 24,
        donGia: 420000,
        donVi: 'lít',
        ghiChu: 'Thuốc phòng nấm',
      ),
      KhoanChi(
        id: 'cp-04',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Phun thuốc',
        giaiDoan: 'Ra bông',
        ngay: DateTime(2025, 6, 21),
        soLuong: 18,
        donGia: 385000,
        donVi: 'lít',
        ghiChu: 'Thuốc trừ sâu',
      ),
      KhoanChi(
        id: 'cp-05',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Tưới nước',
        giaiDoan: 'Ra bông',
        ngay: DateTime(2025, 5, 12),
        soLuong: 12000,
        donGia: 1000,
        donVi: 'kWh',
        ghiChu: 'Điện bơm tưới',
      ),
      KhoanChi(
        id: 'cp-06',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Nhân công',
        giaiDoan: 'Thu hoạch',
        ngay: DateTime(2025, 11, 12),
        soLuong: 260,
        donGia: 220000,
        donVi: 'công',
        ghiChu: 'Công hái khoán',
      ),
      KhoanChi(
        id: 'cp-07',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Nhân công',
        giaiDoan: 'Tỉa cành',
        ngay: DateTime(2025, 8, 14),
        soLuong: 90,
        donGia: 250000,
        donVi: 'công',
        ghiChu: 'Tỉa cành, vệ sinh vườn',
      ),
      KhoanChi(
        id: 'cp-08',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Thuê đất',
        giaiDoan: 'Tưới nước',
        ngay: DateTime(2025, 7, 30),
        soLuong: 12,
        donGia: 3000000,
        donVi: 'tháng',
        ghiChu: 'Thuê đất canh tác',
      ),
      KhoanChi(
        id: 'cp-09',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Đóng gói',
        giaiDoan: 'Thu hoạch',
        ngay: DateTime(2025, 11, 20),
        soLuong: 480,
        donGia: 15000,
        donVi: 'bao',
        ghiChu: 'Bao bì, dây may',
      ),
      KhoanChi(
        id: 'cp-10',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Vận chuyển',
        giaiDoan: 'Thu hoạch',
        ngay: DateTime(2025, 11, 22),
        soLuong: 12,
        donGia: 900000,
        donVi: 'chuyến',
        ghiChu: 'Chở cà về kho',
      ),
      KhoanChi(
        id: 'cp-11',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Sửa chữa',
        giaiDoan: 'Tỉa cành',
        ngay: DateTime(2025, 7, 8),
        soLuong: 1,
        donGia: 4800000,
        donVi: 'lần',
        ghiChu: 'Sửa máy bơm, ống tưới',
      ),
      KhoanChi(
        id: 'cp-12',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        loai: 'Vật tư khác',
        giaiDoan: 'Tưới nước',
        ngay: DateTime(2025, 8, 2),
        soLuong: 1,
        donGia: 6400000,
        donVi: 'lần',
        ghiChu: 'Cọc chống, dây néo',
      ),
      KhoanChi(
        id: 'cp-20',
        vuId: 'mv-2425',
        khuVuon: seededGardenName,
        loai: 'Phân bón',
        giaiDoan: 'Nuôi trái già',
        ngay: DateTime(2024, 10, 10),
        soLuong: 1,
        donGia: 42000000,
        donVi: 'lần',
        ghiChu: 'Phân bón cả vụ',
      ),
      KhoanChi(
        id: 'cp-21',
        vuId: 'mv-2425',
        khuVuon: seededGardenName,
        loai: 'Nhân công',
        giaiDoan: 'Thu hoạch',
        ngay: DateTime(2024, 11, 15),
        soLuong: 1,
        donGia: 78000000,
        donVi: 'lần',
        ghiChu: 'Công hái và tỉa cành',
      ),
      KhoanChi(
        id: 'cp-22',
        vuId: 'mv-2425',
        khuVuon: seededGardenName,
        loai: 'Thuê đất',
        giaiDoan: 'Tưới nước',
        ngay: DateTime(2024, 7, 28),
        soLuong: 1,
        donGia: 36000000,
        donVi: 'năm',
        ghiChu: 'Thuê đất',
      ),
      KhoanChi(
        id: 'cp-23',
        vuId: 'mv-2425',
        khuVuon: seededGardenName,
        loai: 'Vật tư khác',
        giaiDoan: 'Tỉa cành',
        ngay: DateTime(2025, 3, 6),
        soLuong: 1,
        donGia: 22000000,
        donVi: 'lần',
        ghiChu: 'Vật tư, tưới tiêu',
      ),
      KhoanChi(
        id: 'cp-30',
        vuId: 'mv-2324',
        khuVuon: seededGardenName,
        loai: 'Phân bón',
        giaiDoan: 'Nuôi trái già',
        ngay: DateTime(2023, 10, 4),
        soLuong: 1,
        donGia: 38000000,
        donVi: 'lần',
        ghiChu: 'Phân bón cả vụ',
      ),
      KhoanChi(
        id: 'cp-31',
        vuId: 'mv-2324',
        khuVuon: seededGardenName,
        loai: 'Nhân công',
        giaiDoan: 'Thu hoạch',
        ngay: DateTime(2023, 11, 9),
        soLuong: 1,
        donGia: 72000000,
        donVi: 'lần',
        ghiChu: 'Công hái',
      ),
      KhoanChi(
        id: 'cp-32',
        vuId: 'mv-2324',
        khuVuon: seededGardenName,
        loai: 'Thuê đất',
        giaiDoan: 'Tưới nước',
        ngay: DateTime(2023, 7, 26),
        soLuong: 1,
        donGia: 36000000,
        donVi: 'năm',
        ghiChu: 'Thuê đất',
      ),
      KhoanChi(
        id: 'cp-33',
        vuId: 'mv-2324',
        khuVuon: seededGardenName,
        loai: 'Vận chuyển',
        giaiDoan: 'Thu hoạch',
        ngay: DateTime(2023, 12, 1),
        soLuong: 1,
        donGia: 19000000,
        donVi: 'lần',
        ghiChu: 'Vận chuyển và đóng gói',
      ),
    ];

    final harvests = <DotThuHoach>[
      DotThuHoach(
        id: 'th-01',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        ngay: DateTime(2025, 11, 12),
        khoiLuongTuoiKg: 4200,
        donGia: 22800,
        khoiLuongNhanKg: 890,
        ghiChu: 'Đợt 1 – hái chọn buổi sáng',
      ),
      DotThuHoach(
        id: 'th-02',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        ngay: DateTime(2025, 11, 28),
        khoiLuongTuoiKg: 3980,
        donGia: 22800,
        khoiLuongNhanKg: 845,
        daPhoi: true,
        ghiChu: 'Đợt 2 – phơi sấy 3 ngày',
      ),
      DotThuHoach(
        id: 'th-03',
        vuId: 'mv-2526',
        khuVuon: seededGardenName,
        ngay: DateTime(2025, 12, 15),
        khoiLuongTuoiKg: 4300,
        donGia: 22700,
        khoiLuongNhanKg: 905,
        ghiChu: 'Đợt 3 – hái tuốt',
      ),
      DotThuHoach(
        id: 'th-10',
        vuId: 'mv-2425',
        khuVuon: seededGardenName,
        ngay: DateTime(2024, 11, 20),
        khoiLuongTuoiKg: 6500,
        donGia: 19500,
        khoiLuongNhanKg: 1380,
        daPhoi: true,
      ),
      DotThuHoach(
        id: 'th-11',
        vuId: 'mv-2425',
        khuVuon: seededGardenName,
        ngay: DateTime(2024, 12, 8),
        khoiLuongTuoiKg: 6500,
        donGia: 19500,
        khoiLuongNhanKg: 1380,
        daPhoi: true,
      ),
      DotThuHoach(
        id: 'th-20',
        vuId: 'mv-2324',
        khuVuon: seededGardenName,
        ngay: DateTime(2023, 12, 2),
        khoiLuongTuoiKg: 11200,
        donGia: 18000,
        khoiLuongNhanKg: 2350,
        daPhoi: true,
      ),
    ];

    final now = DateTime(2025, 8, 16, 8, 30);
    final prices = <BangGia>[
      BangGia(
        ten: 'Cà phê nhân xô',
        gia: 112000,
        thayDoi: 1.8,
        vung: 'Đắk Lắk',
        capNhat: now,
        muaVao: 111800,
        banRa: 112200,
      ),
      BangGia(
        ten: 'Cà phê nhân xô',
        gia: 111500,
        thayDoi: 1.4,
        vung: 'Gia Lai',
        capNhat: now,
        muaVao: 111300,
        banRa: 111700,
      ),
      BangGia(
        ten: 'Cà phê nhân xô',
        gia: 111200,
        thayDoi: 1.1,
        vung: 'Đắk Nông',
        capNhat: now,
        muaVao: 111000,
        banRa: 111400,
      ),
      BangGia(
        ten: 'Cà phê quả khô',
        gia: 58000,
        thayDoi: 0.9,
        vung: 'Đắk Lắk',
        capNhat: now,
        nhom: 'Quả khô',
      ),
      BangGia(
        ten: 'Cà phê tươi chín',
        gia: 21500,
        thayDoi: -0.5,
        vung: 'Đắk Lắk',
        capNhat: now,
        nhom: 'Cà tươi',
      ),
    ];

    final store = AppStore._(
      seasons: seasons,
      expenses: expenses,
      harvests: harvests,
      prices: prices,
      seasonId: 'mv-2526',
      farmerNameInit: seededFarmerName,
      gardenNameInit: seededGardenName,
    );
    store._currentStage = 7;
    return store;
  }

  final List<VuMua> seasons;
  final List<KhoanChi> expenses;
  final List<DotThuHoach> harvests;
  final List<BangGia> prices;

  String _seasonId;
  bool phoiSayConfirmed = false;
  bool largeTextMode = false;
  int _currentStage = 0;

  /// Trạng thái lưu trữ / sao lưu, hiển thị ở màn Cài đặt.
  String backupState = 'Lưu trên thiết bị';
  DateTime? lastBackupAt;
  bool isSyncing = false;
  bool hasPendingSync = false;
  DateTime _updatedAt = DateTime.now();

  /// Đã đồng bộ xong bản mới nhất lên máy chủ hay chưa.
  bool get isSynced => !isSyncing && !hasPendingSync && lastBackupAt != null;

  /// Gọi mỗi khi dữ liệu thay đổi (repository dùng để ghi local + máy chủ).
  VoidCallback? onChanged;
  Future<void> Function()? onSyncNow;

  /// Cập nhật UI trạng thái đồng bộ mà không kích hoạt lại lưu trữ/đồng bộ.
  void notifySyncStatusChanged() => super.notifyListeners();

  TransactionRepository? _transactions;

  void attachTransactions(TransactionRepository repo) {
    if (identical(_transactions, repo)) return;
    _transactions?.removeListener(_onTransactionsChanged);
    _transactions = repo;
    repo.addListener(_onTransactionsChanged);
  }

  void _onTransactionsChanged() => super.notifyListeners();

  @override
  void dispose() {
    _transactions?.removeListener(_onTransactionsChanged);
    super.dispose();
  }

  DateTime get updatedAt => _updatedAt;

  bool get hasData => seasons.isNotEmpty;

  /// Đã có bản ghi thật (khoản chi hoặc đợt thu hoạch) hay chưa.
  bool get hasRecords => expenses.isNotEmpty || harvests.isNotEmpty;

  static final VuMua _emptySeason = VuMua(
    id: 'mv-trong',
    ten: 'Chưa có vụ',
    nam: DateTime.now().year,
    batDau: DateTime.now(),
    ketThuc: DateTime.now(),
    khuVuon: gardenName,
    dienTichHa: 0,
    trangThai: 'Chưa có dữ liệu',
    mucTieuTuoiKg: 0,
  );

  int get currentStageIndex => _currentStage.clamp(0, growthStages.length - 1);

  String get currentStage => growthStages[currentStageIndex];

  String? get nextStage => currentStageIndex + 1 < growthStages.length
      ? growthStages[currentStageIndex + 1]
      : null;

  void advanceStage() {
    if (nextStage == null) return;
    _currentStage = currentStageIndex + 1;
    notifyListeners();
  }

  void setStage(int index) {
    final clamped = index.clamp(0, growthStages.length - 1);
    if (_currentStage == clamped) return;
    _currentStage = clamped;
    notifyListeners();
  }

  // ── Farmer / garden identity ──────────────────────────────────────────────
  String _farmerName;
  String _gardenName;

  String get farmer => _farmerName;
  String get garden => _gardenName;

  /// Initials from farmerName, e.g. "Nguyễn Minh" → "NM"
  String get farmerInitials {
    final parts = _farmerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  void updateFarmerInfo({
    String? farmerName,
    String? gardenName,
    double? dienTichHa,
    double? mucTieuTuoiKg,
  }) {
    if (farmerName != null && farmerName.trim().isNotEmpty) {
      _farmerName = farmerName.trim();
    }
    if (gardenName != null && gardenName.trim().isNotEmpty) {
      final oldGarden = _gardenName;
      _gardenName = gardenName.trim();
      for (var i = 0; i < seasons.length; i++) {
        if (seasons[i].khuVuon == oldGarden ||
            seasons[i].khuVuon == seededGardenName ||
            seasons[i].khuVuon == 'Khu vườn của tôi') {
          seasons[i] = seasons[i].copyWith(khuVuon: _gardenName);
        }
      }
    }
    if ((dienTichHa != null && dienTichHa > 0) ||
        (mucTieuTuoiKg != null && mucTieuTuoiKg > 0)) {
      final idx = seasons.indexWhere((s) => s.id == _seasonId);
      if (idx != -1) {
        seasons[idx] = seasons[idx].copyWith(
          dienTichHa: dienTichHa != null && dienTichHa > 0 ? dienTichHa : null,
          mucTieuTuoiKg:
              mucTieuTuoiKg != null && mucTieuTuoiKg > 0 ? mucTieuTuoiKg : null,
        );
      }
    }
    notifyListeners();
  }

  // ── Season ─────────────────────────────────────────────────────────────────
  String get seasonId => _seasonId;

  VuMua get season => seasons.isEmpty
      ? _emptySeason
      : seasons.firstWhere((s) => s.id == _seasonId, orElse: () => seasons.first);

  void selectSeason(String id) {
    if (_seasonId == id) return;
    _seasonId = id;
    notifyListeners();
  }

  List<KhoanChi> expensesFor(String vuId) =>
      expenses.where((e) => e.vuId == vuId).toList()
        ..sort((a, b) => b.ngay.compareTo(a.ngay));

  List<DotThuHoach> harvestsFor(String vuId) =>
      harvests.where((h) => h.vuId == vuId).toList()
        ..sort((a, b) => b.ngay.compareTo(a.ngay));

  double expenseTotal([String? vuId]) =>
      expensesFor(vuId ?? _seasonId).fold(0, (sum, e) => sum + e.soTien);

  double transactionRevenue([String? vuId]) {
    final repo = _transactions;
    if (repo == null) return 0;
    final targetId = vuId ?? _seasonId;
    return repo.realizedRevenueFor(
      targetId,
      includeUntagged: targetId == _seasonId,
    );
  }

  double transactionSoldKg([String? vuId]) {
    final repo = _transactions;
    if (repo == null) return 0;
    final targetId = vuId ?? _seasonId;
    return repo.soldGreenKgFor(
      targetId,
      includeUntagged: targetId == _seasonId,
    );
  }

  double revenue([String? vuId]) {
    final id = vuId ?? _seasonId;
    final harvestRevenue =
        harvestsFor(id).fold(0.0, (sum, h) => sum + h.thanhTien);
    return harvestRevenue + transactionRevenue(id);
  }

  double freshWeight([String? vuId]) => harvestsFor(vuId ?? _seasonId)
      .fold(0, (sum, h) => sum + h.khoiLuongTuoiKg);

  double greenWeight([String? vuId]) {
    final id = vuId ?? _seasonId;
    final harvestGreen =
        harvestsFor(id).fold(0.0, (sum, h) => sum + h.khoiLuongNhanKg);
    return math.max(harvestGreen, transactionSoldKg(id));
  }

  double profit([String? vuId]) => revenue(vuId) - expenseTotal(vuId);

  double avgSellingPrice([String? vuId]) {
    final id = vuId ?? _seasonId;
    final harvestRevenue =
        harvestsFor(id).fold(0.0, (sum, h) => sum + h.thanhTien);
    final soldKg = transactionSoldKg(id);
    final weight = (soldKg > 0 && harvestRevenue <= 0) ? soldKg : greenWeight(id);
    if (weight <= 0) return 0;
    return revenue(id) / weight;
  }

  double costPerKg([String? vuId]) {
    final weight = greenWeight(vuId);
    if (weight <= 0) return 0;
    return expenseTotal(vuId) / weight;
  }

  double yieldPerHa([String? vuId]) {
    final id = vuId ?? _seasonId;
    final target = seasons.firstWhere((s) => s.id == id, orElse: () => season);
    if (target.dienTichHa <= 0) return 0;
    return freshWeight(id) / 1000 / target.dienTichHa;
  }

  Map<String, double> expenseByCategory([String? vuId]) {
    final totals = <String, double>{};
    for (final entry in expensesFor(vuId ?? _seasonId)) {
      totals.update(entry.loai, (value) => value + entry.soTien,
          ifAbsent: () => entry.soTien);
    }
    return totals;
  }

  Map<String, double> expenseByStage([String? vuId]) {
    final totals = <String, double>{};
    for (final entry in expensesFor(vuId ?? _seasonId)) {
      totals.update(entry.giaiDoan, (value) => value + entry.soTien,
          ifAbsent: () => entry.soTien);
    }
    return totals;
  }

  VuMua? get previousSeason {
    final index = seasons.indexWhere((s) => s.id == _seasonId);
    if (index < 0 || index + 1 >= seasons.length) return null;
    return seasons[index + 1];
  }

  void addExpense(KhoanChi entry) {
    expenses.insert(0, entry);
    notifyListeners();
  }

  void updateExpense(KhoanChi entry) {
    final index = expenses.indexWhere((e) => e.id == entry.id);
    if (index == -1) return;
    expenses[index] = entry;
    notifyListeners();
  }

  void removeExpense(String id) {
    expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void addHarvest(DotThuHoach batch) {
    harvests.insert(0, batch);
    notifyListeners();
  }

  void updateHarvest(DotThuHoach batch) {
    final index = harvests.indexWhere((h) => h.id == batch.id);
    if (index == -1) return;
    harvests[index] = batch;
    notifyListeners();
  }

  void removeHarvest(String id) {
    harvests.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void toggleDried(String id) {
    final index = harvests.indexWhere((h) => h.id == id);
    if (index == -1) return;
    harvests[index] = harvests[index].copyWith(daPhoi: !harvests[index].daPhoi);
    notifyListeners();
  }

  void togglePhoiSayConfirmed() {
    phoiSayConfirmed = !phoiSayConfirmed;
    notifyListeners();
  }

  void setLargeTextMode(bool value) {
    if (largeTextMode == value) return;
    largeTextMode = value;
    notifyListeners();
  }

  void addCategory(String name) {
    if (name.trim().isEmpty || expenseCategories.contains(name.trim())) return;
    expenseCategories.add(name.trim());
    notifyListeners();
  }

  void closeSeason({
    required String ten,
    required int nam,
    required DateTime batDau,
    required DateTime ketThuc,
    double dienTichHa = 2.5,
    double mucTieuTuoiKg = 14000,
  }) {
    final index = seasons.indexWhere((s) => s.id == _seasonId);
    if (index != -1) {
      seasons[index] = seasons[index].copyWith(trangThai: 'Đã khép');
    }
    final created = VuMua(
      id: 'mv-${DateTime.now().millisecondsSinceEpoch}',
      ten: ten,
      nam: nam,
      batDau: batDau,
      ketThuc: ketThuc,
      khuVuon: _gardenName,
      dienTichHa: dienTichHa,
      trangThai: 'Đang canh tác',
      mucTieuTuoiKg: mucTieuTuoiKg,
    );
    seasons.insert(0, created);
    _seasonId = created.id;
    _currentStage = 0;
    notifyListeners();
  }

  String generateId(String prefix) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch}';

  // ── Lưu trữ / khôi phục ────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'farmer': _farmerName,
        'garden': _gardenName,
        'seasonId': _seasonId,
        'currentStage': _currentStage,
        'phoiSayConfirmed': phoiSayConfirmed,
        'largeTextMode': largeTextMode,
        'updatedAt': _updatedAt.toIso8601String(),
        'seasons': [for (final season in seasons) season.toJson()],
        'expenses': [for (final entry in expenses) entry.toJson()],
        'harvests': [for (final batch in harvests) batch.toJson()],
        'prices': [for (final price in prices) price.toJson()],
      };

  factory AppStore.fromJson(Map<String, dynamic> json) {
    final seasons = (json['seasons'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => VuMua.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final expenses = (json['expenses'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => KhoanChi.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final harvests = (json['harvests'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => DotThuHoach.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final prices = (json['prices'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => BangGia.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    final seasonId = _toText(
      json['seasonId'],
      seasons.isEmpty ? '' : seasons.first.id,
    );
    final store = AppStore._(
      seasons: seasons,
      expenses: expenses,
      harvests: harvests,
      prices: prices,
      seasonId: seasonId,
      farmerNameInit: _toText(json['farmer'], farmerName),
      gardenNameInit: _toText(json['garden'], gardenName),
    );
    store._currentStage = _toInt(json['currentStage'], 0);
    store.phoiSayConfirmed = json['phoiSayConfirmed'] == true;
    store.largeTextMode = json['largeTextMode'] == true;
    store._updatedAt =
        DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
            DateTime.now();
    return store;
  }

  /// Thay toàn bộ dữ liệu bằng bản của máy chủ.
  void replaceWith(AppStore other) {
    seasons
      ..clear()
      ..addAll(other.seasons);
    expenses
      ..clear()
      ..addAll(other.expenses);
    harvests
      ..clear()
      ..addAll(other.harvests);
    prices
      ..clear()
      ..addAll(other.prices);
    _seasonId = other._seasonId;
    _currentStage = other._currentStage;
    phoiSayConfirmed = other.phoiSayConfirmed;
    if (other.largeTextMode) largeTextMode = true;
    _farmerName = other._farmerName;
    _gardenName = other._gardenName;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    _updatedAt = DateTime.now();
    hasPendingSync = true;
    super.notifyListeners();
    onChanged?.call();
  }
}

String _toText(dynamic value, String fallback) {
  final text = value?.toString() ?? '';
  return text.isEmpty ? fallback : text;
}

double _toDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

int _toInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

DateTime _toDate(dynamic value) =>
    DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
