import 'dart:math' as math;

import 'kett_barem_cache_service.dart';

class WeighingCalculationResult {
  const WeighingCalculationResult({
    required this.tongSoCanKg,
    required this.coTruBi,
    required this.soLuongBao,
    required this.trongLuongVoBao,
    required this.tongBiKg,
    required this.khoiLuongTinhKg,
    required this.doAmDoDuoc,
    required this.doTapDoDuoc,
    required this.tyLeTruAmChuanPhanTram,
    required this.tyLeTruTapChuanPhanTram,
    required this.soKyTruAmChuanKg,
    required this.soKyTruTapChuanKg,
    required this.soKyTruChuanBao,
    required this.coDuDiTruChuan,
    required this.soKyTruThucTe,
    required this.khoiLuongThucNhanKg,
    required this.soKyLoiThemNhoThanQuenKg,
    required this.donGiaGiaoDich,
    required this.thanhTien,
    required this.isMoistureInKettRange,
  });

  final double tongSoCanKg;
  final bool coTruBi;
  final double soLuongBao;
  final double trongLuongVoBao;
  final double tongBiKg;
  final double khoiLuongTinhKg;
  final double doAmDoDuoc;
  final double doTapDoDuoc;
  final double? tyLeTruAmChuanPhanTram;
  final double tyLeTruTapChuanPhanTram;
  final double soKyTruAmChuanKg;
  final double soKyTruTapChuanKg;
  final double soKyTruChuanBao;
  final bool coDuDiTruChuan;
  final double soKyTruThucTe;
  final double khoiLuongThucNhanKg;
  final double soKyLoiThemNhoThanQuenKg;
  final double donGiaGiaoDich;
  final double thanhTien;
  final bool isMoistureInKettRange;

  Map<String, dynamic> toPhieuCanRequestJson({
    required String muaVuId,
    required String daiLyId,
    String loaiXuLy = 'KY_GUI',
  }) =>
      {
        'tongSoCanKg': tongSoCanKg,
        'coTruBi': coTruBi ? 1 : 0,
        'soLuongBao': soLuongBao,
        'trongLuongVoBao': trongLuongVoBao,
        'khoiLuongTinhKg': khoiLuongTinhKg,
        'doAmDoDuoc': doAmDoDuoc,
        'doTapDoDuoc': doTapDoDuoc,
        'soKyTruChuanBao': soKyTruChuanBao,
        'coDuDiTruChuan': coDuDiTruChuan ? 1 : 0,
        'soKyTruThucTe': soKyTruThucTe,
        'khoiLuongThucNhanKg': khoiLuongThucNhanKg,
        'donGiaGiaoDich': donGiaGiaoDich,
        'thanhTien': thanhTien,
        'loaiXuLy': loaiXuLy,
        'muaVuId': muaVuId,
        'daiLyId': daiLyId,
      };
}

class DryingBlendOptimizationResult {
  const DryingBlendOptimizationResult({
    required this.lotAWeightKg,
    required this.lotAMoisture,
    required this.lotBWeightKg,
    required this.lotBMoisture,
    required this.blendedWeightKg,
    required this.blendedMoisture,
    required this.separateDeductionKg,
    required this.blendedDeductionKg,
    required this.savedWeightKg,
    this.recommendedDryWeightPer100KgWet,
  });

  final double lotAWeightKg;
  final double lotAMoisture;
  final double lotBWeightKg;
  final double lotBMoisture;
  final double blendedWeightKg;
  final double blendedMoisture;
  final double separateDeductionKg;
  final double blendedDeductionKg;
  final double savedWeightKg;
  final double? recommendedDryWeightPer100KgWet;
}

class WeighingCalculatorService {
  WeighingCalculatorService({KettBaremCacheService? kettCache})
      : _kettCache = kettCache ?? KettBaremCacheService();

  static const defaultImpurityThresholdPercent = 1.0;

  final KettBaremCacheService _kettCache;

  double calculateNetWeight({
    required double tongSoCanKg,
    bool coTruBi = false,
    double soLuongBao = 0,
    double trongLuongVoBao = 0,
    double? manualTotalTareKg,
  }) {
    if (tongSoCanKg <= 0) return 0;
    if (!coTruBi) return tongSoCanKg;
    final tare = manualTotalTareKg ?? (soLuongBao * trongLuongVoBao);
    return math.max(0.0, tongSoCanKg - math.max(0.0, tare));
  }

  double calculateImpurityDeductionPercent(
    double doTapDoDuoc, {
    double thresholdPercent = defaultImpurityThresholdPercent,
  }) {
    if (!doTapDoDuoc.isFinite || doTapDoDuoc <= thresholdPercent) return 0.0;
    return doTapDoDuoc - thresholdPercent;
  }

  WeighingCalculationResult calculateWeighing({
    required double tongSoCanKg,
    bool coTruBi = false,
    double soLuongBao = 0,
    double trongLuongVoBao = 0,
    double? manualTotalTareKg,
    required double doAmDoDuoc,
    double doTapDoDuoc = 0.0,
    double? overrideMoisture,
    double? overrideImpurity,
    double? overrideActualDeductionKg,
    double donGiaGiaoDich = 0.0,
  }) {
    final tongBi = !coTruBi
        ? 0.0
        : math.max(0.0, manualTotalTareKg ?? (soLuongBao * trongLuongVoBao));
    final khoiLuongTinh = math.max(0.0, tongSoCanKg - tongBi);

    final kettPercent = _kettCache.lookupDeductionPercent(doAmDoDuoc);
    final isMoistureInRange = doAmDoDuoc < 15.0 || kettPercent != null;
    final effectiveKettPercent = doAmDoDuoc < 15.0 ? 0.0 : (kettPercent ?? 0.0);

    final tapPercent = calculateImpurityDeductionPercent(doTapDoDuoc);

    final soKyTruAmChuan = khoiLuongTinh * (effectiveKettPercent / 100.0);
    final soKyTruTapChuan = khoiLuongTinh * (tapPercent / 100.0);
    final soKyTruChuan = soKyTruAmChuan + soKyTruTapChuan;

    final hasOverride = overrideActualDeductionKg != null ||
        overrideMoisture != null ||
        overrideImpurity != null;

    double soKyTruThucTe = soKyTruChuan;
    if (overrideActualDeductionKg != null) {
      soKyTruThucTe = math.max(0.0, overrideActualDeductionKg);
    } else if (overrideMoisture != null || overrideImpurity != null) {
      final targetMoisture = overrideMoisture ?? doAmDoDuoc;
      final overrideKett = targetMoisture < 15.0
          ? 0.0
          : (_kettCache.lookupDeductionPercent(targetMoisture) ??
              effectiveKettPercent);
      final targetImpurity = overrideImpurity ?? doTapDoDuoc;
      final overrideTap = calculateImpurityDeductionPercent(targetImpurity);
      soKyTruThucTe = khoiLuongTinh * ((overrideKett + overrideTap) / 100.0);
    }

    soKyTruThucTe = soKyTruThucTe.clamp(0.0, khoiLuongTinh).toDouble();
    final khoiLuongThucNhan = math.max(0.0, khoiLuongTinh - soKyTruThucTe);
    final soKyLoiThem = soKyTruChuan - soKyTruThucTe;
    final thanhTien = khoiLuongThucNhan * math.max(0.0, donGiaGiaoDich);

    return WeighingCalculationResult(
      tongSoCanKg: tongSoCanKg,
      coTruBi: coTruBi,
      soLuongBao: soLuongBao,
      trongLuongVoBao: trongLuongVoBao,
      tongBiKg: tongBi,
      khoiLuongTinhKg: khoiLuongTinh,
      doAmDoDuoc: doAmDoDuoc,
      doTapDoDuoc: doTapDoDuoc,
      tyLeTruAmChuanPhanTram: doAmDoDuoc < 15.0 ? 0.0 : kettPercent,
      tyLeTruTapChuanPhanTram: tapPercent,
      soKyTruAmChuanKg: soKyTruAmChuan,
      soKyTruTapChuanKg: soKyTruTapChuan,
      soKyTruChuanBao: soKyTruChuan,
      coDuDiTruChuan: hasOverride,
      soKyTruThucTe: soKyTruThucTe,
      khoiLuongThucNhanKg: khoiLuongThucNhan,
      soKyLoiThemNhoThanQuenKg: soKyLoiThem,
      donGiaGiaoDich: donGiaGiaoDich,
      thanhTien: thanhTien,
      isMoistureInKettRange: isMoistureInRange,
    );
  }

  DryingBlendOptimizationResult optimizeDryingBlend({
    required double lotAWeightKg,
    required double lotAMoisture,
    required double lotBWeightKg,
    required double lotBMoisture,
    double targetMoisture = 16.0,
  }) {
    final weightA = math.max(0.0, lotAWeightKg);
    final weightB = math.max(0.0, lotBWeightKg);
    final totalWeight = weightA + weightB;

    final blendedMoisture = totalWeight <= 0
        ? 0.0
        : (weightA * lotAMoisture + weightB * lotBMoisture) / totalWeight;

    final resA = calculateWeighing(
      tongSoCanKg: weightA,
      doAmDoDuoc: lotAMoisture,
    );
    final resB = calculateWeighing(
      tongSoCanKg: weightB,
      doAmDoDuoc: lotBMoisture,
    );
    final resBlended = calculateWeighing(
      tongSoCanKg: totalWeight,
      doAmDoDuoc: blendedMoisture,
    );

    final separateDeduction = resA.soKyTruChuanBao + resB.soKyTruChuanBao;
    final blendedDeduction = resBlended.soKyTruChuanBao;
    final savedKg = separateDeduction - blendedDeduction;

    double? ratioPer100KgWet;
    final dryMoisture = math.min(lotAMoisture, lotBMoisture);
    final wetMoisture = math.max(lotAMoisture, lotBMoisture);
    if (dryMoisture < targetMoisture && wetMoisture > targetMoisture) {
      ratioPer100KgWet =
          100.0 * (wetMoisture - targetMoisture) / (targetMoisture - dryMoisture);
    }

    return DryingBlendOptimizationResult(
      lotAWeightKg: weightA,
      lotAMoisture: lotAMoisture,
      lotBWeightKg: weightB,
      lotBMoisture: lotBMoisture,
      blendedWeightKg: totalWeight,
      blendedMoisture: blendedMoisture,
      separateDeductionKg: separateDeduction,
      blendedDeductionKg: blendedDeduction,
      savedWeightKg: savedKg,
      recommendedDryWeightPer100KgWet: ratioPer100KgWet,
    );
  }
}
