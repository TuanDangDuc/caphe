package com.caphe.service.impl;
import java.util.UUID;
import com.caphe.dto.KhoanUngTruocRequest;
import com.caphe.dto.KhoanUngTruocResponse;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.KhoanUngTruocRepository;
import com.caphe.service.KhoanUngTruocService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class KhoanUngTruocServiceImpl implements KhoanUngTruocService {
  private final KhoanUngTruocRepository repository;
  private final DaiLyKyGuiRepository daiLyRepository;

  public KhoanUngTruocResponse create(KhoanUngTruocRequest request) {
    KhoanUngTruoc entity =
        KhoanUngTruoc.builder()
            .loaiUng(request.loaiUng())
            .soTienGoc(request.soTienGoc())
            .laiSuatThoaThuan(request.laiSuatThoaThuan())
            .ngayUng(request.ngayUng())
            .duNoConLai(request.duNoConLai())
            .daTatToan(request.daTatToan())
            .daiLy(
                daiLyRepository
                    .findById(request.daiLyId())
                    .orElseThrow(
                        () ->
                            new ResourceNotFoundException(
                                "SoDaiLyKyGui", request.daiLyId())))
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
    return repository.findAll().stream().map(this::toResponse).toList();
  }

  private KhoanUngTruoc findEntity(UUID id) {
    return repository
        .findById(id)
        .orElseThrow(() -> new ResourceNotFoundException("KhoanUngTruoc", id));
  }

  private void apply(KhoanUngTruoc entity, KhoanUngTruocRequest request) {
    entity.setLoaiUng(request.loaiUng());
    entity.setSoTienGoc(request.soTienGoc());
    entity.setLaiSuatThoaThuan(request.laiSuatThoaThuan());
    entity.setNgayUng(request.ngayUng());
    entity.setDuNoConLai(request.duNoConLai());
    entity.setDaTatToan(request.daTatToan());
    entity.setDaiLy(
        daiLyRepository
            .findById(request.daiLyId())
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId())));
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
