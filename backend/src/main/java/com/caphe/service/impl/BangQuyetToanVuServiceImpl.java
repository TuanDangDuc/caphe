package com.caphe.service.impl;

import com.caphe.dto.BangQuyetToanVuRequest;
import com.caphe.dto.BangQuyetToanVuResponse;
import com.caphe.entity.BangQuyetToanVu;
import com.caphe.entity.MuaVu;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.BangQuyetToanVuRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.service.BangQuyetToanVuService;
import com.caphe.util.SecurityUtils;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class BangQuyetToanVuServiceImpl implements BangQuyetToanVuService {
  private final BangQuyetToanVuRepository repository;
  private final MuaVuRepository muaVuRepository;

  @Override
  public BangQuyetToanVuResponse create(BangQuyetToanVuRequest request) {
    return toResponse(repository.save(fromRequest(request)));
  }

  @Override
  public BangQuyetToanVuResponse update(UUID id, BangQuyetToanVuRequest request) {
    BangQuyetToanVu entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  @Override
  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  @Override
  public BangQuyetToanVuResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  @Override
  public List<BangQuyetToanVuResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByMuaVuNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private BangQuyetToanVu findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndMuaVuNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("BangQuyetToanVu", id));
  }

  private BangQuyetToanVu fromRequest(BangQuyetToanVuRequest request) {
    BangQuyetToanVu entity = new BangQuyetToanVu();
    apply(entity, request);
    return entity;
  }

  private void apply(BangQuyetToanVu entity, BangQuyetToanVuRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));
    entity.setMuaVu(muaVu);
    entity.setTenVu(request.tenVu());
    entity.setCalculatedAt(request.calculatedAt());
    entity.setTotalProductionCost(request.totalProductionCost());
    entity.setTotalAccruedLoanInterest(request.totalAccruedLoanInterest());
    entity.setTotalAllInCost(request.totalAllInCost());
    entity.setTotalGreenBeanKg(request.totalGreenBeanKg());
    entity.setBreakEvenPricePerKg(request.breakEvenPricePerKg());
    entity.setRealizedRevenue(request.realizedRevenue());
    entity.setUnsoldInventoryKg(request.unsoldInventoryKg());
    entity.setLocalReferencePricePerKg(request.localReferencePricePerKg());
    entity.setUnsoldInventoryValuation(request.unsoldInventoryValuation());
    entity.setTotalSeasonValue(request.totalSeasonValue());
    entity.setRealizedNetProfit(request.realizedNetProfit());
    entity.setEstimatedTotalNetProfit(request.estimatedTotalNetProfit());
    entity.setRoiPercent(request.roiPercent());
  }

  private BangQuyetToanVuResponse toResponse(BangQuyetToanVu entity) {
    return new BangQuyetToanVuResponse(
        entity.getId(),
        entity.getMuaVu() == null ? null : entity.getMuaVu().getId(),
        entity.getTenVu(),
        entity.getCalculatedAt(),
        entity.getTotalProductionCost(),
        entity.getTotalAccruedLoanInterest(),
        entity.getTotalAllInCost(),
        entity.getTotalGreenBeanKg(),
        entity.getBreakEvenPricePerKg(),
        entity.getRealizedRevenue(),
        entity.getUnsoldInventoryKg(),
        entity.getLocalReferencePricePerKg(),
        entity.getUnsoldInventoryValuation(),
        entity.getTotalSeasonValue(),
        entity.getRealizedNetProfit(),
        entity.getEstimatedTotalNetProfit(),
        entity.getRoiPercent());
  }
}
