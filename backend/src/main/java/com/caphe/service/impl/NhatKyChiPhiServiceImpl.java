package com.caphe.service.impl;

import com.caphe.dto.NhatKyChiPhiRequest;
import com.caphe.dto.NhatKyChiPhiResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.NhatKyChiPhi;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NhatKyChiPhiRepository;
import com.caphe.service.NhatKyChiPhiService;
import com.caphe.util.SecurityUtils;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class NhatKyChiPhiServiceImpl implements NhatKyChiPhiService {
  private final NhatKyChiPhiRepository repository;
  private final MuaVuRepository muaVuRepository;

  public NhatKyChiPhiResponse create(NhatKyChiPhiRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));
    NhatKyChiPhi entity =
        NhatKyChiPhi.builder()
            .giaiDoanSinhTruong(request.giaiDoanSinhTruong())
            .hangMucChiPhi(request.hangMucChiPhi())
            .soTien(request.soTien())
            .ngayGhiNhan(request.ngayGhiNhan())
            .ghiChu(request.ghiChu())
            .muaVu(muaVu)
            .build();
    return toResponse(repository.save(entity));
  }

  public NhatKyChiPhiResponse update(UUID id, NhatKyChiPhiRequest request) {
    NhatKyChiPhi entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public NhatKyChiPhiResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<NhatKyChiPhiResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByMuaVuNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private NhatKyChiPhi findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndMuaVuNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("NhatKyChiPhi", id));
  }

  private void apply(NhatKyChiPhi entity, NhatKyChiPhiRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    MuaVu muaVu =
        muaVuRepository
            .findByIdAndNongHoId(request.muaVuId(), currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("MuaVu", request.muaVuId()));
    entity.setGiaiDoanSinhTruong(request.giaiDoanSinhTruong());
    entity.setHangMucChiPhi(request.hangMucChiPhi());
    entity.setSoTien(request.soTien());
    entity.setNgayGhiNhan(request.ngayGhiNhan());
    entity.setGhiChu(request.ghiChu());
    entity.setMuaVu(muaVu);
  }

  private NhatKyChiPhiResponse toResponse(NhatKyChiPhi entity) {
    return new NhatKyChiPhiResponse(
        entity.getId(),
        entity.getGiaiDoanSinhTruong(),
        entity.getHangMucChiPhi(),
        entity.getSoTien(),
        entity.getNgayGhiNhan(),
        entity.getGhiChu(),
        entity.getMuaVu() == null ? null : entity.getMuaVu().getId());
  }
}
