package com.caphe.service.impl;

import com.caphe.dto.MuaVuRequest;
import com.caphe.dto.MuaVuResponse;
import com.caphe.entity.MuaVu;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.MuaVuRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.MuaVuService;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class MuaVuServiceImpl implements MuaVuService {
  private final MuaVuRepository repository;
  private final NongHoRepository nongHoRepository;

  public MuaVuResponse create(MuaVuRequest request) {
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
            .nongHo(
                nongHoRepository
                    .findById(request.nongHoId())
                    .orElseThrow(
                        () -> new ResourceNotFoundException("NongHo", request.nongHoId())))
            .build();
    return toResponse(repository.save(entity));
  }

  public MuaVuResponse update(Long id, MuaVuRequest request) {
    MuaVu entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(Long id) {
    repository.delete(findEntity(id));
  }

  public MuaVuResponse getById(Long id) {
    return toResponse(findEntity(id));
  }

  public List<MuaVuResponse> getAll() {
    return repository.findAll().stream().map(this::toResponse).toList();
  }

  private MuaVu findEntity(Long id) {
    return repository.findById(id).orElseThrow(() -> new ResourceNotFoundException("MuaVu", id));
  }

  private void apply(MuaVu entity, MuaVuRequest request) {
    entity.setTenMuaVu(request.tenMuaVu());
    entity.setNamCanhTac(request.namCanhTac());
    entity.setTongCaTuoiKg(request.tongCaTuoiKg());
    entity.setTongCaNhanKg(request.tongCaNhanKg());
    entity.setTyLeHaoHut(request.tyLeHaoHut());
    entity.setGiaVonHoaVon(request.giaVonHoaVon());
    entity.setLoiNhuanRong(request.loiNhuanRong());
    entity.setTrangThai(request.trangThai());
    entity.setNongHo(
        nongHoRepository
            .findById(request.nongHoId())
            .orElseThrow(() -> new ResourceNotFoundException("NongHo", request.nongHoId())));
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
