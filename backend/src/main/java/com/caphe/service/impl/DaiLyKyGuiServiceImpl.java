package com.caphe.service.impl;

import com.caphe.dto.DaiLyKyGuiRequest;
import com.caphe.dto.DaiLyKyGuiResponse;
import com.caphe.entity.NongHo;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.exception.ResourceNotFoundException;
import com.caphe.repository.DaiLyKyGuiRepository;
import com.caphe.repository.NongHoRepository;
import com.caphe.service.DaiLyKyGuiService;
import com.caphe.util.SecurityUtils;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class DaiLyKyGuiServiceImpl implements DaiLyKyGuiService {
  private final DaiLyKyGuiRepository repository;
  private final NongHoRepository nongHoRepository;

  public DaiLyKyGuiResponse create(DaiLyKyGuiRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    if (request.nongHoId() != null && !request.nongHoId().equals(currentNongHoId)) {
      throw new ResourceNotFoundException("NongHo", request.nongHoId());
    }
    NongHo nongHo =
        nongHoRepository
            .findById(currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("NongHo", currentNongHoId));
    SoDaiLyKyGui entity =
        SoDaiLyKyGui.builder()
            .tenDaiLy(request.tenDaiLy())
            .soDienThoai(request.soDienThoai())
            .tongTonKhoNguyenKg(request.tongTonKhoNguyenKg())
            .trangThaiSo(request.trangThaiSo())
            .nongHo(nongHo)
            .build();
    return toResponse(repository.save(entity));
  }

  public DaiLyKyGuiResponse update(UUID id, DaiLyKyGuiRequest request) {
    SoDaiLyKyGui entity = findEntity(id);
    apply(entity, request);
    return toResponse(repository.save(entity));
  }

  public void delete(UUID id) {
    repository.delete(findEntity(id));
  }

  public DaiLyKyGuiResponse getById(UUID id) {
    return toResponse(findEntity(id));
  }

  public List<DaiLyKyGuiResponse> getAll() {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository.findByNongHoId(nongHoId).stream().map(this::toResponse).toList();
  }

  private SoDaiLyKyGui findEntity(UUID id) {
    UUID nongHoId = SecurityUtils.getCurrentNongHoId();
    return repository
        .findByIdAndNongHoId(id, nongHoId)
        .orElseThrow(() -> new ResourceNotFoundException("SoDaiLyKyGui", id));
  }

  private void apply(SoDaiLyKyGui entity, DaiLyKyGuiRequest request) {
    UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
    if (request.nongHoId() != null && !request.nongHoId().equals(currentNongHoId)) {
      throw new ResourceNotFoundException("NongHo", request.nongHoId());
    }
    NongHo nongHo =
        nongHoRepository
            .findById(currentNongHoId)
            .orElseThrow(() -> new ResourceNotFoundException("NongHo", currentNongHoId));
    entity.setTenDaiLy(request.tenDaiLy());
    entity.setSoDienThoai(request.soDienThoai());
    entity.setTongTonKhoNguyenKg(request.tongTonKhoNguyenKg());
    entity.setTrangThaiSo(request.trangThaiSo());
    entity.setNongHo(nongHo);
  }

  private DaiLyKyGuiResponse toResponse(SoDaiLyKyGui entity) {
    return new DaiLyKyGuiResponse(
        entity.getId(),
        entity.getTenDaiLy(),
        entity.getSoDienThoai(),
        entity.getTongTonKhoNguyenKg(),
        entity.getTrangThaiSo(),
        entity.getNongHo() == null ? null : entity.getNongHo().getId());
  }
}
