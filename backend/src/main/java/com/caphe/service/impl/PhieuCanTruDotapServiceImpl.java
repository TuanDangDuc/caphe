package com.caphe.service.impl;

import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.PhieuCanTruDotapRepository;
import com.caphe.service.PhieuCanTruDotapService;
import com.caphe.util.SecurityUtils;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional
public class PhieuCanTruDotapServiceImpl implements PhieuCanTruDotapService {
  private final PhieuCanTruDotapRepository repository;
  private final MuaVuRepository muaVuRepository;
  private final DaiLyKyGuiRepository daiLyRepository;

  public PhieuCanTruDotapResponse create(PhieuCanTruDotapRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));

    SoDaiLyKyGui daiLy =
        daiLyRepository
            .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));

    PhieuCanTruDotap entity =
        PhieuCanTruDotap.builder()
            .tongSoCanKg(request.tongSoCanKg())
            .coTruBi(request.coTruBi())
            .soLuongBao(request.soLuongBao())
            .trongLuongVoBao(request.trongLuongVoBao())
            .khoiLuongTinhKg(request.khoiLuongTinhKg())
            .doAmDoDuoc(request.doAmDoDuoc())
            .doTapDoDuoc(request.doTapDoDuoc())
            .soKyTruChuanBao(request.soKyTruChuanBao())
            .coDuDiTruChuan(request.coDuDiTruChuan())
            .soKyTruThucTe(request.soKyTruThucTe())
            .khoiLuongThucNhanKg(request.khoiLuongThucNhanKg())
            .donGiaGiaoDich(request.donGiaGiaoDich())
            .thanhTien(request.thanhTien())
            .loaiXuLy(request.loaiXuLy())
            .ngayCan(request.ngayCan() != null ? request.ngayCan() : LocalDate.now())
            .muaVu(muaVu)
            .daiLy(daiLy)
            .build();
    PhieuCanTruDotap savedEntity = repository.save(entity);
    adjustDealerStock(daiLy, consignmentKg(savedEntity));
    return toResponse(savedEntity);
  }

  public PhieuCanTruDotapResponse update(UUID id, PhieuCanTruDotapRequest request) {
    PhieuCanTruDotap entity = findEntity(id);
    SoDaiLyKyGui oldDaiLy = entity.getDaiLy();
    BigDecimal oldKg = consignmentKg(entity);
    apply(entity, request);
    PhieuCanTruDotap saved = repository.save(entity);
    SoDaiLyKyGui newDaiLy = saved.getDaiLy();
    BigDecimal newKg = consignmentKg(saved);
    if (oldDaiLy != null && newDaiLy != null && oldDaiLy.getId().equals(newDaiLy.getId())) {
      adjustDealerStock(newDaiLy, newKg.subtract(oldKg));
    } else {
      adjustDealerStock(oldDaiLy, oldKg.negate());
      adjustDealerStock(newDaiLy, newKg);
    }
    return toResponse(saved);
  }

  public void delete(UUID id) {
    PhieuCanTruDotap entity = findEntity(id);
    adjustDealerStock(entity.getDaiLy(), consignmentKg(entity).negate());
    repository.delete(entity);
  }

  public PhieuCanTruDotapResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<PhieuCanTruDotapResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByMuaVuNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private PhieuCanTruDotap findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndMuaVuNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("PhieuCanTruDotap", id));
  }

  private void apply(PhieuCanTruDotap entity, PhieuCanTruDotapRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));

    SoDaiLyKyGui daiLy =
        daiLyRepository
            .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));

    if (request.tongSoCanKg() != null) entity.setTongSoCanKg(request.tongSoCanKg());
    if (request.coTruBi() != null) entity.setCoTruBi(request.coTruBi());
    if (request.soLuongBao() != null) entity.setSoLuongBao(request.soLuongBao());
    if (request.trongLuongVoBao() != null) entity.setTrongLuongVoBao(request.trongLuongVoBao());
    if (request.khoiLuongTinhKg() != null) entity.setKhoiLuongTinhKg(request.khoiLuongTinhKg());
    if (request.doAmDoDuoc() != null) entity.setDoAmDoDuoc(request.doAmDoDuoc());
    if (request.doTapDoDuoc() != null) entity.setDoTapDoDuoc(request.doTapDoDuoc());
    if (request.soKyTruChuanBao() != null) entity.setSoKyTruChuanBao(request.soKyTruChuanBao());
    if (request.coDuDiTruChuan() != null) entity.setCoDuDiTruChuan(request.coDuDiTruChuan());
    if (request.soKyTruThucTe() != null) entity.setSoKyTruThucTe(request.soKyTruThucTe());
    if (request.khoiLuongThucNhanKg() != null) {
      entity.setKhoiLuongThucNhanKg(request.khoiLuongThucNhanKg());
    }
    if (request.donGiaGiaoDich() != null) entity.setDonGiaGiaoDich(request.donGiaGiaoDich());
    if (request.thanhTien() != null) entity.setThanhTien(request.thanhTien());
    if (request.loaiXuLy() != null) entity.setLoaiXuLy(request.loaiXuLy());
    if (request.ngayCan() != null) {
      entity.setNgayCan(request.ngayCan());
    }
    entity.setMuaVu(muaVu);
    entity.setDaiLy(daiLy);
  }

  private boolean isConsignment(String loaiXuLy) {
    return loaiXuLy == null || !"BAN_NGAY".equalsIgnoreCase(loaiXuLy.trim());
  }

  private BigDecimal consignmentKg(PhieuCanTruDotap entity) {
    if (!isConsignment(entity.getLoaiXuLy())) return BigDecimal.ZERO;
    BigDecimal kg =
        entity.getKhoiLuongThucNhanKg() != null
            ? entity.getKhoiLuongThucNhanKg()
            : entity.getTongSoCanKg();
    return (kg != null && kg.compareTo(BigDecimal.ZERO) > 0) ? kg : BigDecimal.ZERO;
  }

  private void adjustDealerStock(SoDaiLyKyGui daiLy, BigDecimal delta) {
    if (daiLy == null || delta == null || delta.compareTo(BigDecimal.ZERO) == 0) return;
    BigDecimal current =
        daiLy.getTongTonKhoNguyenKg() != null ? daiLy.getTongTonKhoNguyenKg() : BigDecimal.ZERO;
    BigDecimal next = current.add(delta);
    daiLy.setTongTonKhoNguyenKg(next.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : next);
    daiLyRepository.save(daiLy);
  }

  private PhieuCanTruDotapResponse toResponse(PhieuCanTruDotap entity) {
    return new PhieuCanTruDotapResponse(
        entity.getId(),
        entity.getTongSoCanKg(),
        entity.getCoTruBi(),
        entity.getSoLuongBao(),
        entity.getTrongLuongVoBao(),
        entity.getKhoiLuongTinhKg(),
        entity.getDoAmDoDuoc(),
        entity.getDoTapDoDuoc(),
        entity.getSoKyTruChuanBao(),
        entity.getCoDuDiTruChuan(),
        entity.getSoKyTruThucTe(),
        entity.getKhoiLuongThucNhanKg(),
        entity.getDonGiaGiaoDich(),
        entity.getThanhTien(),
        entity.getLoaiXuLy(),
        entity.getNgayCan(),
        entity.getMuaVu() == null ? null : entity.getMuaVu().getId(),
        entity.getDaiLy() == null ? null : entity.getDaiLy().getId());
  }
}
