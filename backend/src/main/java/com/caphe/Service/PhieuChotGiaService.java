package com.caphe.service;
import java.util.UUID;
import com.caphe.dto.PhieuChotGiaRequest;
import com.caphe.dto.PhieuChotGiaResponse;
import java.util.List;

public interface PhieuChotGiaService {
  PhieuChotGiaResponse create(PhieuChotGiaRequest request);

  PhieuChotGiaResponse update(UUID id, PhieuChotGiaRequest request);

  void delete(UUID id);

  PhieuChotGiaResponse getById(UUID id);

  List<PhieuChotGiaResponse> getAll();
}
