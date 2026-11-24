package com.caphe.service.impl;

import com.caphe.dto.KhoanUngTruocRequest;
import com.caphe.dto.KhoanUngTruocResponse;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.KhoanUngTruocRepository;
import com.caphe.service.KhoanUngTruocService;
import com.caphe.util.SecurityUtils;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class KhoanUngTruocServiceImpl implements KhoanUngTruocService {
  private final KhoanUngTruocRepository repository;
  private final DaiLyKyGuiRepository daiLyRepository;

  public KhoanUngTruocResponse create(KhoanUngTruocRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    SoDaiLyKyGui daiLy =
        daiLyRepository
            .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));
    KhoanUngTruoc entity =
        KhoanUngTruoc.builder()
            .loaiUng(request.loaiUng())
            .soTienGoc(request.soTienGoc())
            .laiSuatThoaThuan(request.laiSuatThoaThuan())
            .ngayUng(request.ngayUng())
            .duNoConLai(request.duNoConLai() != null ? request.duNoConLai() : request.soTienGoc())
            .daTatToan(Boolean.TRUE.equals(request.daTatToan()))
            .daiLy(daiLy)
            .build();
    return toResponse(repository.save(entity));
  }

  public KhoanUngTruocResponse update(UUID id, KhoanUngTruocRequest request) {
    KhoanUngTruoc entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public KhoanUngTruocResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<KhoanUngTruocResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByDaiLyNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private KhoanUngTruoc findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndDaiLyNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("KhoanUngTruoc", id));
  }

  private void apply(KhoanUngTruoc entity, KhoanUngTruocRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    SoDaiLyKyGui daiLy =
        daiLyRepository
            .findByIdAndNongHoId(request.daiLyId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId()));
    entity.setLoaiUng(request.loaiUng());
    entity.setSoTienGoc(request.soTienGoc());
    entity.setLaiSuatThoaThuan(request.laiSuatThoaThuan());
    entity.setNgayUng(request.ngayUng());
    entity.setDuNoConLai(request.duNoConLai());
    entity.setDaTatToan(request.daTatToan());
    entity.setDaiLy(daiLy);
  }

  private KhoanUngTruocResponse toResponse(KhoanUngTruoc entity) {
    return new KhoanUngTruocResponse(
        entity.getId(),
        entity.getLoaiUng(),
        entity.getSoTienGoc(),
        entity.getLaiSuatThoaThuan(),
        entity.getNgayUng(),
        entity.getDuNoConLai(),
        entity.getDaTatToan(),
        entity.getDaiLy() == null ? null : entity.getDaiLy().getId());
  }
}
