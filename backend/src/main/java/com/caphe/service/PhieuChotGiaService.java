package com.caphe.service;

import com.caphe.dto.PhieuChotGiaRequest;
import com.caphe.dto.PhieuChotGiaResponse;
import java.util.List;

public interface PhieuChotGiaService {
  PhieuChotGiaResponse create(PhieuChotGiaRequest request);

  PhieuChotGiaResponse update(Long id, PhieuChotGiaRequest request);

  void delete(Long id);

  PhieuChotGiaResponse getById(Long id);

  List<PhieuChotGiaResponse> getAll();
}
