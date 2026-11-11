package com.caphe.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public record BangQuyetToanVuResponse(
    UUID id,
    UUID muaVuId,
    String tenVu,
    Instant calculatedAt,
    BigDecimal totalProductionCost,
    BigDecimal totalAccruedLoanInterest,
    BigDecimal totalAllInCost,
    BigDecimal totalGreenBeanKg,
    BigDecimal breakEvenPricePerKg,
    BigDecimal realizedRevenue,
    BigDecimal unsoldInventoryKg,
    BigDecimal localReferencePricePerKg,
    BigDecimal unsoldInventoryValuation,
    BigDecimal totalSeasonValue,
    BigDecimal realizedNetProfit,
    BigDecimal estimatedTotalNetProfit,
    BigDecimal roiPercent) {}
