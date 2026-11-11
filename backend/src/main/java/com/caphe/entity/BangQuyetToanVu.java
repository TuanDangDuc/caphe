package com.caphe.entity;

import com.fasterxml.jackson.annotation.JsonBackReference;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "BANGQUYETTOANVU")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class BangQuyetToanVu {

  @Id
  @GeneratedValue(strategy = GenerationType.UUID)
  @Column(name = "QuyetToanID")
  private UUID id;

  @ManyToOne(fetch = FetchType.LAZY)
  @JsonBackReference
  private MuaVu muaVu;

  private String tenVu;
  private Instant calculatedAt;
  private BigDecimal totalProductionCost;
  private BigDecimal totalAccruedLoanInterest;
  private BigDecimal totalAllInCost;
  private BigDecimal totalGreenBeanKg;
  private BigDecimal breakEvenPricePerKg;
  private BigDecimal realizedRevenue;
  private BigDecimal unsoldInventoryKg;
  private BigDecimal localReferencePricePerKg;
  private BigDecimal unsoldInventoryValuation;
  private BigDecimal totalSeasonValue;
  private BigDecimal realizedNetProfit;
  private BigDecimal estimatedTotalNetProfit;
  private BigDecimal roiPercent;
}
