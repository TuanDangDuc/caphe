import 'dart:math' as math;

class AdvanceLoanRecord {
  const AdvanceLoanRecord({
    required this.id,
    required this.daiLyId,
    required this.loaiUng,
    required this.soTienGoc,
    required this.laiSuatThoaThuan,
    required this.ngayUng,
    required this.duNoConLai,
    this.daTatToan = false,
  });

  final String id;
  final String daiLyId;
  final String loaiUng;
  final double soTienGoc;
  final double laiSuatThoaThuan;
  final DateTime ngayUng;
  final double duNoConLai;
  final bool daTatToan;
}

class PriceSimulationResult {
  const PriceSimulationResult({
    required this.khoiLuongTonTruocChotKg,
    required this.khoiLuongChotKg,
    required this.khoiLuongTonConLaiKg,
    required this.donGiaDaiLyChot,
    required this.tongTienBan,
    required this.tongDuNoGocHienTai,
    required this.tienGocCanTru,
    required this.tienLaiPhatSinh,
    required this.tongKhauTruCongNo,
    required this.tienThucLinh,
    required this.duNoGocConLaiSauChot,
    required this.ngayChot,
    required this.isSimulatedOnly,
  });

  final double khoiLuongTonTruocChotKg;
  final double khoiLuongChotKg;
  final double khoiLuongTonConLaiKg;
  final double donGiaDaiLyChot;
  final double tongTienBan;
  final double tongDuNoGocHienTai;
  final double tienGocCanTru;
  final double tienLaiPhatSinh;
  final double tongKhauTruCongNo;
  final double tienThucLinh;
  final double duNoGocConLaiSauChot;
  final DateTime ngayChot;
  final bool isSimulatedOnly;

  Map<String, dynamic> toPhieuChotGiaRequestJson({
    required String daiLyId,
    required String muaVuId,
  }) =>
      {
        'khoiLuongChotKg': khoiLuongChotKg,
        'donGiaDaiLyChot': donGiaDaiLyChot,
        'tongTienBan': tongTienBan,
        'tienGocCanTru': tienGocCanTru,
        'tienLaiPhatSinh': tienLaiPhatSinh,
        'tienThucLinh': tienThucLinh,
        'ngayChot': _formatIsoDate(ngayChot),
        'daiLyId': daiLyId,
        'muaVuId': muaVuId,
      };

  static String _formatIsoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class DynamicBreakEvenReport {
  const DynamicBreakEvenReport({
    required this.baseBreakEvenPricePerKg,
    required this.consignedWeightKg,
    required this.totalOutstandingPrincipal,
    required this.accruedInterestToDate,
    required this.monthlyInterestBurnAmount,
    required this.monthlyBreakEvenIncreasePerKg,
    required this.currentDynamicBreakEvenPricePerKg,
    required this.projectedBreakEvenPricePerKg,
    required this.monthsAhead,
    required this.isErosionWarning,
  });

  final double baseBreakEvenPricePerKg;
  final double consignedWeightKg;
  final double totalOutstandingPrincipal;
  final double accruedInterestToDate;
  final double monthlyInterestBurnAmount;
  final double monthlyBreakEvenIncreasePerKg;
  final double currentDynamicBreakEvenPricePerKg;
  final double projectedBreakEvenPricePerKg;
  final int monthsAhead;
  final bool isErosionWarning;
}

class PricingSimulationService {
  const PricingSimulationService();

  double calculateLoanInterest({
    required double principalAmount,
    required double monthlyInterestRatePercent,
    required DateTime advanceDate,
    DateTime? asOfDate,
  }) {
    if (principalAmount <= 0 || monthlyInterestRatePercent <= 0) return 0.0;
    final targetDate = asOfDate ?? DateTime.now();
    final start = DateTime(advanceDate.year, advanceDate.month, advanceDate.day);
    final end = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final days = end.difference(start).inDays;
    if (days <= 0) return 0.0;
    final months = days / 30.0;
    return principalAmount * (monthlyInterestRatePercent / 100.0) * months;
  }

  ({double totalPrincipal, double totalAccruedInterest}) summarizeLoans(
    List<AdvanceLoanRecord> loans, {
    DateTime? asOfDate,
  }) {
    var totalPrincipal = 0.0;
    var totalInterest = 0.0;
    for (final loan in loans) {
      if (loan.daTatToan || loan.duNoConLai <= 0) continue;
      totalPrincipal += loan.duNoConLai;
      totalInterest += calculateLoanInterest(
        principalAmount: loan.duNoConLai,
        monthlyInterestRatePercent: loan.laiSuatThoaThuan,
        advanceDate: loan.ngayUng,
        asOfDate: asOfDate,
      );
    }
    return (
      totalPrincipal: totalPrincipal,
      totalAccruedInterest: totalInterest,
    );
  }

  PriceSimulationResult simulatePriceClosure({
    required double khoiLuongTonHienTaiKg,
    required double khoiLuongChotKg,
    required double donGiaDaiLyChot,
    double? tienGocCanTru,
    double? tienLaiPhatSinh,
    List<AdvanceLoanRecord> loans = const [],
    DateTime? ngayChot,
    bool isSimulatedOnly = true,
  }) {
    final settlementDate = ngayChot ?? DateTime.now();
    final clampedWeight =
        khoiLuongChotKg.clamp(0.0, math.max(0.0, khoiLuongTonHienTaiKg)).toDouble();
    final validPrice = math.max(0.0, donGiaDaiLyChot);
    final tongTienBan = clampedWeight * validPrice;

    final loanSummary = summarizeLoans(loans, asOfDate: settlementDate);
    final totalPrincipalAvailable = loanSummary.totalPrincipal > 0
        ? loanSummary.totalPrincipal
        : math.max(0.0, tienGocCanTru ?? 0.0);

    final interestToDeduct = tienLaiPhatSinh != null
        ? math.max(0.0, tienLaiPhatSinh)
        : loanSummary.totalAccruedInterest;

    final maxPayablePrincipal = math.max(0.0, tongTienBan - interestToDeduct);
    final principalToDeduct = tienGocCanTru != null
        ? tienGocCanTru.clamp(0.0, totalPrincipalAvailable).toDouble()
        : math.min(totalPrincipalAvailable, maxPayablePrincipal);

    final tongKhauTru = principalToDeduct + interestToDeduct;
    final tienThucLinh = tongTienBan - tongKhauTru;

    return PriceSimulationResult(
      khoiLuongTonTruocChotKg: math.max(0.0, khoiLuongTonHienTaiKg),
      khoiLuongChotKg: clampedWeight,
      khoiLuongTonConLaiKg:
          math.max(0.0, khoiLuongTonHienTaiKg - clampedWeight),
      donGiaDaiLyChot: validPrice,
      tongTienBan: tongTienBan,
      tongDuNoGocHienTai: totalPrincipalAvailable,
      tienGocCanTru: principalToDeduct,
      tienLaiPhatSinh: interestToDeduct,
      tongKhauTruCongNo: tongKhauTru,
      tienThucLinh: tienThucLinh,
      duNoGocConLaiSauChot:
          math.max(0.0, totalPrincipalAvailable - principalToDeduct),
      ngayChot: settlementDate,
      isSimulatedOnly: isSimulatedOnly,
    );
  }

  List<PriceSimulationResult> simulateMultiplePrices({
    required double khoiLuongTonHienTaiKg,
    required double khoiLuongChotKg,
    required List<double> candidatePrices,
    double? tienGocCanTru,
    double? tienLaiPhatSinh,
    List<AdvanceLoanRecord> loans = const [],
    DateTime? ngayChot,
  }) {
    return [
      for (final price in candidatePrices)
        simulatePriceClosure(
          khoiLuongTonHienTaiKg: khoiLuongTonHienTaiKg,
          khoiLuongChotKg: khoiLuongChotKg,
          donGiaDaiLyChot: price,
          tienGocCanTru: tienGocCanTru,
          tienLaiPhatSinh: tienLaiPhatSinh,
          loans: loans,
          ngayChot: ngayChot,
        ),
    ];
  }

  DynamicBreakEvenReport calculateDynamicBreakEvenPrice({
    required double baseBreakEvenPricePerKg,
    required double consignedWeightKg,
    required List<AdvanceLoanRecord> loans,
    int monthsAhead = 1,
    DateTime? asOfDate,
    double warningThresholdRatio = 0.05,
  }) {
    final summary = summarizeLoans(loans, asOfDate: asOfDate);
    var monthlyInterestBurn = 0.0;
    for (final loan in loans) {
      if (loan.daTatToan || loan.duNoConLai <= 0 || loan.laiSuatThoaThuan <= 0) {
        continue;
      }
      monthlyInterestBurn += loan.duNoConLai * (loan.laiSuatThoaThuan / 100.0);
    }

    final safeWeight = math.max(0.0, consignedWeightKg);
    final accruedPerKg =
        safeWeight <= 0 ? 0.0 : summary.totalAccruedInterest / safeWeight;
    final monthlyIncreasePerKg =
        safeWeight <= 0 ? 0.0 : monthlyInterestBurn / safeWeight;

    final currentBreakEven = baseBreakEvenPricePerKg + accruedPerKg;
    final projectedBreakEven =
        currentBreakEven + monthlyIncreasePerKg * math.max(0, monthsAhead);

    final totalAddedPerKg = projectedBreakEven - baseBreakEvenPricePerKg;
    final isWarning = baseBreakEvenPricePerKg > 0 &&
        (totalAddedPerKg / baseBreakEvenPricePerKg) >= warningThresholdRatio;

    return DynamicBreakEvenReport(
      baseBreakEvenPricePerKg: baseBreakEvenPricePerKg,
      consignedWeightKg: safeWeight,
      totalOutstandingPrincipal: summary.totalPrincipal,
      accruedInterestToDate: summary.totalAccruedInterest,
      monthlyInterestBurnAmount: monthlyInterestBurn,
      monthlyBreakEvenIncreasePerKg: monthlyIncreasePerKg,
      currentDynamicBreakEvenPricePerKg: currentBreakEven,
      projectedBreakEvenPricePerKg: projectedBreakEven,
      monthsAhead: math.max(0, monthsAhead),
      isErosionWarning: isWarning,
    );
  }
}
