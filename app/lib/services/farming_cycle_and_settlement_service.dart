import 'dart:math' as math;

enum FarmingStage {
  tuoiNuoc('Tưới nước'),
  raBong('Ra bông'),
  bonPhanDot1('Bón phân đợt 1'),
  traiNon('Trái non'),
  bonPhanDot2('Bón phân đợt 2'),
  traiGia('Trái già'),
  bonCuoi('Bón cuối'),
  thuHoachPhoiXayVo('Thu hoạch (Phơi, Xay vỏ)'),
  tiaCanh('Tỉa cành');

  const FarmingStage(this.label);
  final String label;

  FarmingStage? get nextStage {
    final nextIndex = index + 1;
    return nextIndex < FarmingStage.values.length
        ? FarmingStage.values[nextIndex]
        : null;
  }
}

class FertilizerWaterEstimate {
  const FertilizerWaterEstimate({
    required this.treeCount,
    required this.stage,
    required this.fertilizerKgPerTree,
    required this.totalFertilizerKg,
    required this.fertilizerBags50Kg,
    required this.waterLitersPerTree,
    required this.totalWaterLiters,
    required this.totalWaterCubicMeters,
  });

  final int treeCount;
  final FarmingStage stage;
  final double fertilizerKgPerTree;
  final double totalFertilizerKg;
  final double fertilizerBags50Kg;
  final double waterLitersPerTree;
  final double totalWaterLiters;
  final double totalWaterCubicMeters;
}

class PieceworkHarvestPayroll {
  const PieceworkHarvestPayroll({
    required this.bagCount,
    required this.averageKgPerBag,
    required this.totalFreshCherryKg,
    required this.wagePerKg,
    required this.totalWageAmount,
  });

  final double bagCount;
  final double averageKgPerBag;
  final double totalFreshCherryKg;
  final double wagePerKg;
  final double totalWageAmount;
}

class ShrinkageAnalysisReport {
  const ShrinkageAnalysisReport({
    required this.freshWeightKg,
    required this.greenBeanWeightKg,
    required this.conversionRatioK,
    required this.shrinkagePercent,
    this.previousYearK,
    this.deltaK,
    required this.beanQualityAssessment,
  });

  final double freshWeightKg;
  final double greenBeanWeightKg;
  final double conversionRatioK;
  final double shrinkagePercent;
  final double? previousYearK;
  final double? deltaK;
  final String beanQualityAssessment;
}

class SeasonSettlementReport {
  const SeasonSettlementReport({
    required this.totalProductionCost,
    required this.totalAccruedLoanInterest,
    required this.totalAllInCost,
    required this.totalGreenBeanKg,
    required this.breakEvenPricePerKg,
    required this.realizedRevenue,
    required this.unsoldInventoryKg,
    required this.localReferencePricePerKg,
    required this.unsoldInventoryValuation,
    required this.totalSeasonValue,
    required this.realizedNetProfit,
    required this.estimatedTotalNetProfit,
    required this.roiPercent,
  });

  final double totalProductionCost;
  final double totalAccruedLoanInterest;
  final double totalAllInCost;
  final double totalGreenBeanKg;
  final double breakEvenPricePerKg;
  final double realizedRevenue;
  final double unsoldInventoryKg;
  final double localReferencePricePerKg;
  final double unsoldInventoryValuation;
  final double totalSeasonValue;
  final double realizedNetProfit;
  final double estimatedTotalNetProfit;
  final double roiPercent;

  Map<String, dynamic> toJson() => {
        'totalProductionCost': totalProductionCost,
        'totalAccruedLoanInterest': totalAccruedLoanInterest,
        'totalAllInCost': totalAllInCost,
        'totalGreenBeanKg': totalGreenBeanKg,
        'breakEvenPricePerKg': breakEvenPricePerKg,
        'realizedRevenue': realizedRevenue,
        'unsoldInventoryKg': unsoldInventoryKg,
        'localReferencePricePerKg': localReferencePricePerKg,
        'unsoldInventoryValuation': unsoldInventoryValuation,
        'totalSeasonValue': totalSeasonValue,
        'realizedNetProfit': realizedNetProfit,
        'estimatedTotalNetProfit': estimatedTotalNetProfit,
        'roiPercent': roiPercent,
      };

  factory SeasonSettlementReport.fromJson(Map<String, dynamic> json) =>
      SeasonSettlementReport(
        totalProductionCost: _asDouble(json['totalProductionCost']),
        totalAccruedLoanInterest: _asDouble(json['totalAccruedLoanInterest']),
        totalAllInCost: _asDouble(json['totalAllInCost']),
        totalGreenBeanKg: _asDouble(json['totalGreenBeanKg']),
        breakEvenPricePerKg: _asDouble(json['breakEvenPricePerKg']),
        realizedRevenue: _asDouble(json['realizedRevenue']),
        unsoldInventoryKg: _asDouble(json['unsoldInventoryKg']),
        localReferencePricePerKg: _asDouble(json['localReferencePricePerKg']),
        unsoldInventoryValuation: _asDouble(json['unsoldInventoryValuation']),
        totalSeasonValue: _asDouble(json['totalSeasonValue']),
        realizedNetProfit: _asDouble(json['realizedNetProfit']),
        estimatedTotalNetProfit: _asDouble(json['estimatedTotalNetProfit']),
        roiPercent: _asDouble(json['roiPercent']),
      );
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

class MarketPriceAlertResult {
  const MarketPriceAlertResult({
    required this.regionName,
    required this.currentPricePerKg,
    required this.targetAlertPricePerKg,
    required this.londonRobustaUsdPerTon,
    required this.shouldTriggerAlert,
    required this.surplusPerKg,
  });

  final String regionName;
  final double currentPricePerKg;
  final double targetAlertPricePerKg;
  final double? londonRobustaUsdPerTon;
  final bool shouldTriggerAlert;
  final double surplusPerKg;
}

class FarmingCycleAndSettlementService {
  const FarmingCycleAndSettlementService();

  FertilizerWaterEstimate estimateFertilizerAndWater({
    required int treeCount,
    required FarmingStage stage,
    double? customFertilizerKgPerTree,
    double? customWaterLitersPerTree,
  }) {
    final safeTrees = math.max(0, treeCount);
    final defaultFertPerTree = switch (stage) {
      FarmingStage.bonPhanDot1 => 0.5,
      FarmingStage.bonPhanDot2 => 0.7,
      FarmingStage.bonCuoi => 0.6,
      _ => 0.0,
    };
    final defaultWaterPerTree = switch (stage) {
      FarmingStage.tuoiNuoc => 450.0,
      FarmingStage.raBong => 400.0,
      FarmingStage.bonPhanDot1 => 350.0,
      _ => 250.0,
    };

    final fertPerTree =
        math.max(0.0, customFertilizerKgPerTree ?? defaultFertPerTree);
    final waterPerTree =
        math.max(0.0, customWaterLitersPerTree ?? defaultWaterPerTree);

    final totalFertKg = safeTrees * fertPerTree;
    final totalWaterLiters = safeTrees * waterPerTree;

    return FertilizerWaterEstimate(
      treeCount: safeTrees,
      stage: stage,
      fertilizerKgPerTree: fertPerTree,
      totalFertilizerKg: totalFertKg,
      fertilizerBags50Kg: totalFertKg / 50.0,
      waterLitersPerTree: waterPerTree,
      totalWaterLiters: totalWaterLiters,
      totalWaterCubicMeters: totalWaterLiters / 1000.0,
    );
  }

  PieceworkHarvestPayroll calculatePieceworkHarvestWage({
    required double bagCount,
    required double averageKgPerBag,
    required double wagePerKgFresh,
  }) {
    final bags = math.max(0.0, bagCount);
    final kgPerBag = math.max(0.0, averageKgPerBag);
    final wage = math.max(0.0, wagePerKgFresh);
    final totalFreshKg = bags * kgPerBag;

    return PieceworkHarvestPayroll(
      bagCount: bags,
      averageKgPerBag: kgPerBag,
      totalFreshCherryKg: totalFreshKg,
      wagePerKg: wage,
      totalWageAmount: totalFreshKg * wage,
    );
  }

  ShrinkageAnalysisReport analyzeShrinkage({
    required double freshWeightKg,
    required double greenBeanWeightKg,
    double? previousYearK,
  }) {
    final fresh = math.max(0.0, freshWeightKg);
    final green = math.max(0.0, greenBeanWeightKg);

    final ratioK = green <= 0 ? 0.0 : fresh / green;
    final shrinkagePct =
        fresh <= 0 ? 0.0 : ((1.0 - (green / fresh)).clamp(0.0, 1.0) * 100.0);
    final delta =
        (previousYearK != null && ratioK > 0) ? (ratioK - previousYearK) : null;

    String assessment;
    if (ratioK <= 0) {
      assessment = 'Chưa đủ dữ liệu';
    } else if (delta != null) {
      if (delta < -0.1) {
        assessment = 'Hạt chắc hơn vụ trước (tiết kiệm cà tươi)';
      } else if (delta > 0.1) {
        assessment = 'Hạt lép / hao hụt cao hơn vụ trước';
      } else {
        assessment = 'Chất lượng hạt tương đương vụ trước';
      }
    } else {
      if (ratioK <= 4.3) {
        assessment = 'Hạt rất chắc (tỷ lệ nhân cao)';
      } else if (ratioK <= 4.7) {
        assessment = 'Đạt chuẩn trung bình';
      } else {
        assessment = 'Hạt lép / hao hụt cao';
      }
    }

    return ShrinkageAnalysisReport(
      freshWeightKg: fresh,
      greenBeanWeightKg: green,
      conversionRatioK: ratioK,
      shrinkagePercent: shrinkagePct,
      previousYearK: previousYearK,
      deltaK: delta,
      beanQualityAssessment: assessment,
    );
  }

  SeasonSettlementReport calculateSeasonSettlement({
    required List<double> expenseAmounts,
    double accruedLoanInterest = 0.0,
    required double totalGreenBeanKg,
    required double realizedRevenue,
    required double unsoldInventoryKg,
    required double localReferencePricePerKg,
  }) {
    final prodCost = expenseAmounts.fold<double>(
      0.0,
      (sum, item) => sum + math.max(0.0, item),
    );
    final interest = math.max(0.0, accruedLoanInterest);
    final totalCost = prodCost + interest;

    final greenKg = math.max(0.0, totalGreenBeanKg);
    final breakEven = greenKg <= 0 ? 0.0 : totalCost / greenKg;

    final revenue = math.max(0.0, realizedRevenue);
    final unsoldKg = math.max(0.0, unsoldInventoryKg);
    final refPrice = math.max(0.0, localReferencePricePerKg);
    final unsoldValue = unsoldKg * refPrice;

    final totalValue = revenue + unsoldValue;
    final realizedNet = revenue - totalCost;
    final estimatedNet = totalValue - totalCost;
    final roi = totalCost <= 0 ? 0.0 : (estimatedNet / totalCost) * 100.0;

    return SeasonSettlementReport(
      totalProductionCost: prodCost,
      totalAccruedLoanInterest: interest,
      totalAllInCost: totalCost,
      totalGreenBeanKg: greenKg,
      breakEvenPricePerKg: breakEven,
      realizedRevenue: revenue,
      unsoldInventoryKg: unsoldKg,
      localReferencePricePerKg: refPrice,
      unsoldInventoryValuation: unsoldValue,
      totalSeasonValue: totalValue,
      realizedNetProfit: realizedNet,
      estimatedTotalNetProfit: estimatedNet,
      roiPercent: roi,
    );
  }

  MarketPriceAlertResult evaluatePriceAlert({
    required String regionName,
    required double currentPricePerKg,
    required double targetAlertPricePerKg,
    double? londonRobustaUsdPerTon,
  }) {
    final surplus = currentPricePerKg - targetAlertPricePerKg;
    return MarketPriceAlertResult(
      regionName: regionName,
      currentPricePerKg: currentPricePerKg,
      targetAlertPricePerKg: targetAlertPricePerKg,
      londonRobustaUsdPerTon: londonRobustaUsdPerTon,
      shouldTriggerAlert:
          targetAlertPricePerKg > 0 && currentPricePerKg >= targetAlertPricePerKg,
      surplusPerKg: surplus,
    );
  }
}
