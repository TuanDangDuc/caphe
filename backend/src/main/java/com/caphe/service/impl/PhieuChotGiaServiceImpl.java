package com.caphe.service.impl;
import java.util.UUID;
import com.caphe.dto.PhieuChotGiaRequest;
import com.caphe.dto.PhieuChotGiaResponse;
import com.caphe.entity.PhieuChotGia;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.PhieuChotGiaRepository;
import com.caphe.service.PhieuChotGiaService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class PhieuChotGiaServiceImpl implements PhieuChotGiaService {
  private final PhieuChotGiaRepository repository;
  private final DaiLyKyGuiRepository daiLyRepository;
  private final MuaVuRepository muaVuRepository;

  public PhieuChotGiaResponse create(PhieuChotGiaRequest request) {
    PhieuChotGia entity =
        PhieuChotGia.builder()
            .khoiLuongChotKg(request.khoiLuongChotKg())
            .donGiaDaiLyChot(request.donGiaDaiLyChot())
            .tongTienBan(request.tongTienBan())
            .tienGocCanTru(request.tienGocCanTru())
            .tienLaiPhatSinh(request.tienLaiPhatSinh())
            .tienThucLinh(request.tienThucLinh())
            .ngayChot(request.ngayChot())
            .daiLy(
                daiLyRepository
                    .findById(request.daiLyId())
                    .orElseThrow(
                        () ->
                            new ResourceNotFoundException(
                                "SoDaiLyKyGui", request.daiLyId())))
            .muaVu(
                muaVuRepository
                    .findById(request.muaVuId())
                    .orElseThrow(
                        () -> new ResourceNotFoundException("MuaVu", request.muaVuId())))
            .build();
    return toResponse(repository.save(entity));
  }

  public PhieuChotGiaResponse update(UUID id, PhieuChotGiaRequest request) {
    PhieuChotGia entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public PhieuChotGiaResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<PhieuChotGiaResponse> getAll() {
    return repository.findAll().stream().map(this::toResponse).toList();
  }

  private PhieuChotGia findEntity(UUID id) {
    return repository
        .findById(id)
        .orElseThrow(() -> new ResourceNotFoundException("PhieuChotGia", id));
  }

  private void apply(PhieuChotGia entity, PhieuChotGiaRequest request) {
    entity.setKhoiLuongChotKg(request.khoiLuongChotKg());
    entity.setDonGiaDaiLyChot(request.donGiaDaiLyChot());
    entity.setTongTienBan(request.tongTienBan());
    entity.setTienGocCanTru(request.tienGocCanTru());
    entity.setTienLaiPhatSinh(request.tienLaiPhatSinh());
    entity.setTienThucLinh(request.tienThucLinh());
    entity.setNgayChot(request.ngayChot());
    entity.setDaiLy(
        daiLyRepository
            .findById(request.daiLyId())
            .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", request.daiLyId())));
    entity.setMuaVu(
        muaVuRepository
            .findById(request.muaVuId())
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId())));
  }

  private PhieuChotGiaResponse toResponse(PhieuChotGia entity) {
    return new PhieuChotGiaResponse(
        entity.getId(),
        entity.getKhoiLuongChotKg(),
        entity.getDonGiaDaiLyChot(),
        entity.getTongTienBan(),
        entity.getTienGocCanTru(),
        entity.getTienLaiPhatSinh(),
        entity.getTienThucLinh(),
        entity.getNgayChot(),
        entity.getDaiLy() == null ? null : entity.getDaiLy().getId(),
        entity.getMuaVu() == null ? null : entity.getMuaVu().getId());
  }
}
