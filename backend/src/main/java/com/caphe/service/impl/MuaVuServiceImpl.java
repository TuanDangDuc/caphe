package com.caphe.service.impl;

import com.caphe.dto.MuaVuRequest;
import com.caphe.dto.MuaVuResponse;
import com.caphe.entity.MuaVu;
import com.caphe.entity.NongHo;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.MuaVuService;
import com.caphe.util.SecurityUtils;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class MuaVuServiceImpl implements MuaVuService {
  private final MuaVuRepository repository;
  private final NongHoRepository nongHoRepository;

  public MuaVuResponse create(MuaVuRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    if (request.nongHoId() != null && !request.nongHoId().equals(currentNongHoId)) {
      throw new ResourceNotFoundException("NongHo", request.nongHoId());
    }
    NongHo nongHo =
        nongHoRepository
            .findById(currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("NongHo", currentNongHoId));
    MuaVu entity =
        MuaVu.builder()
            .tenMuaVu(request.tenMuaVu())
            .namCanhTac(request.namCanhTac())
            .tongCaTuoiKg(request.tongCaTuoiKg())
            .tongCaNhanKg(request.tongCaNhanKg())
            .tyLeHaoHut(request.tyLeHaoHut())
            .giaVonHoaVon(request.giaVonHoaVon())
            .loiNhuanRong(request.loiNhuanRong())
            .trangThai(request.trangThai())
            .nongHo(nongHo)
            .build();
    return toResponse(repository.save(entity));
  }

  public MuaVuResponse update(UUID id, MuaVuRequest request) {
    MuaVu entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public MuaVuResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<MuaVuResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private MuaVu findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("MuaVu", id));
  }

  private void apply(MuaVu entity, MuaVuRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    if (request.nongHoId() != null && !request.nongHoId().equals(currentNongHoId)) {
      throw new ResourceNotFoundException("NongHo", request.nongHoId());
    }
    NongHo nongHo =
        nongHoRepository
            .findById(currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("NongHo", currentNongHoId));
    entity.setTenMuaVu(request.tenMuaVu());
    entity.setNamCanhTac(request.namCanhTac());
    entity.setTongCaTuoiKg(request.tongCaTuoiKg());
    entity.setTongCaNhanKg(request.tongCaNhanKg());
    entity.setTyLeHaoHut(request.tyLeHaoHut());
    entity.setGiaVonHoaVon(request.giaVonHoaVon());
    entity.setLoiNhuanRong(request.loiNhuanRong());
    entity.setTrangThai(request.trangThai());
    entity.setNongHo(nongHo);
  }

  private MuaVuResponse toResponse(MuaVu entity) {
    return new MuaVuResponse(
        entity.getId(),
        entity.getTenMuaVu(),
        entity.getNamCanhTac(),
        entity.getTongCaTuoiKg(),
        entity.getTongCaNhanKg(),
        entity.getTyLeHaoHut(),
        entity.getGiaVonHoaVon(),
        entity.getLoiNhuanRong(),
        entity.getTrangThai(),
        entity.getNongHo() == null ? null : entity.getNongHo().getId());
  }
}
