package com.caphe.service.impl;

import com.caphe.dto.PhieuCanTruDotapRequest;
import com.caphe.dto.PhieuCanTruDotapResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.exception.AuthException;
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
    UUID currentNongHoId = getCurrentNongHoIdOrNull();
    MuaVu muaVu =
        currentNongHoId != null
            ? muaVuRepository
                .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
                .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()))
            : muaVuRepository
                .findById(request.muaVuId())
                .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));

    SoDaiLyKyGui daiLy =
        currentNongHoId != null
            ? daiLyRepository
                .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
                .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()))
            : daiLyRepository
                .findById(request.daiLyId())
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
    BigDecimal netKg =
        savedEntity.getKhoiLuongThucNhanKg() != null
            ? savedEntity.getKhoiLuongThucNhanKg()
            : savedEntity.getTongSoCanKg();
    if (netKg != null && netKg.compareTo(BigDecimal.ZERO) > 0) {
      BigDecimal currentStock =
          daiLy.getTongTonKhoNguyenKg() != null
              ? daiLy.getTongTonKhoNguyenKg()
              : BigDecimal.ZERO;
      daiLy.setTongTonKhoNguyenKg(currentStock.add(netKg));
      daiLyRepository.save(daiLy);
    }
    return toResponse(savedEntity);
  }

  public PhieuCanTruDotapResponse update(UUID id, PhieuCanTruDotapRequest request) {
    PhieuCanTruDotap entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public PhieuCanTruDotapResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<PhieuCanTruDotapResponse> getAll() {
    UUID nongHoId = getCurrentNongHoIdOrNull();
    return nongHoId != null
        ? repository.findByMuaVuNongHoId(nongHoId).stream().map(this::toResponse).toList()
        : repository.findAll().stream().map(this::toResponse).toList();
  }

  private PhieuCanTruDotap findEntity(UUID id) {
    UUID nongHoId = getCurrentNongHoIdOrNull();
    return nongHoId != null
        ? repository
            .findByIdAndMuaVuNongHoId(id, nongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("PhieuCanTruDotap", id))
        : repository
            .findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("PhieuCanTruDotap", id));
  }

  private void apply(PhieuCanTruDotap entity, PhieuCanTruDotapRequest request) {
    UUID currentNongHoId = getCurrentNongHoIdOrNull();
    MuaVu muaVu =
        currentNongHoId != null
            ? muaVuRepository
                .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
                .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()))
            : muaVuRepository
                .findById(request.muaVuId())
                .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));

    SoDaiLyKyGui daiLy =
        currentNongHoId != null
            ? daiLyRepository
                .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
                .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()))
            : daiLyRepository
                .findById(request.daiLyId())
                .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));

    entity.setTongSoCanKg(request.tongSoCanKg());
    entity.setCoTruBi(request.coTruBi());
    entity.setSoLuongBao(request.soLuongBao());
    entity.setTrongLuongVoBao(request.trongLuongVoBao());
    entity.setKhoiLuongTinhKg(request.khoiLuongTinhKg());
    entity.setDoAmDoDuoc(request.doAmDoDuoc());
    entity.setDoTapDoDuoc(request.doTapDoDuoc());
    entity.setSoKyTruChuanBao(request.soKyTruChuanBao());
    entity.setCoDuDiTruChuan(request.coDuDiTruChuan());
    entity.setSoKyTruThucTe(request.soKyTruThucTe());
    entity.setKhoiLuongThucNhanKg(request.khoiLuongThucNhanKg());
    entity.setDonGiaGiaoDich(request.donGiaGiaoDich());
    entity.setThanhTien(request.thanhTien());
    entity.setLoaiXuLy(request.loaiXuLy());
    if (request.ngayCan() != null) {
      entity.setNgayCan(request.ngayCan());
    }
    entity.setMuaVu(muaVu);
    entity.setDaiLy(daiLy);
  }

  private UUID getCurrentNongHoIdOrNull() {
    try {
      return SecurityUtils.getCurrentNongHoId();
    } catch (AuthException e) {
      return null;
    }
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
